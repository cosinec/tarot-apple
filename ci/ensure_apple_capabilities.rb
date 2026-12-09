#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Idempotently ensures the App Store Connect Bundle ID (`BUNDLE_ID`, default `io.cosine.tarot.ios`)
# and requested capabilities (`TAROT_APNS`, `TAROT_ICLOUD_KVS`, `TAROT_APP_GROUP_ENABLED`) exist
# before `ci/generate_project.rb` synthesizes `Apps/iOS/TarotApple.generated.entitlements`.
#
# Non-strict mode downgrades unsupported capabilities gracefully so TestFlight builds still ship;
# `STRICT_APNS=1`, `STRICT_ICLOUD_KVS=1`, or `STRICT_APP_GROUPS=1` turn failures into hard errors.

require 'json'
require 'net/http'
require 'time'
require 'uri'
require_relative 'asc_jwt'

class AppleCapabilityProvisioner
  ASC_ORIGIN = URI('https://api.appstoreconnect.apple.com').freeze
  RETRYABLE_CODES = [429, 500, 502, 503, 504].freeze

  class ProvisionError < StandardError
    attr_reader :code

    def initialize(message, code: nil)
      super(message)
      @code = code
    end
  end

  def initialize(jwt:, transport: nil, sleeper: ->(s) { sleep(s) }, logger: ->(msg) { puts(msg) })
    @jwt = jwt
    @transport = transport
    @sleeper = sleeper
    @logger = logger
  end

  def resolve_uri(path_or_url)
    uri = if path_or_url.start_with?('https://')
            URI(path_or_url)
          elsif path_or_url.start_with?('/')
            URI.join(ASC_ORIGIN.to_s, path_or_url)
          else
            raise ProvisionError, "Refusing non-HTTPS or relative URL: #{path_or_url}"
          end
    unless uri.scheme == 'https' && uri.host == ASC_ORIGIN.host
      raise ProvisionError, "Refusing off-origin ASC URL: #{uri}"
    end

    uri
  end

  def retry_delay(headers, attempt)
    raw = headers && (headers['retry-after'] || headers['Retry-After'])
    if raw && !raw.to_s.strip.empty?
      val = raw.to_s.strip
      return [val.to_i, 30].min if val.match?(/\A\d+\z/)

      begin
        parsed = Time.httpdate(val)
        diff = (parsed - Time.now).ceil
        return [[diff, 1].max, 30].min
      rescue ArgumentError
        # fall through to exponential backoff
      end
    end
    [2**attempt, 16].min
  end

  def request_json(method, path_or_url, body: nil, max_attempts: 4)
    uri = resolve_uri(path_or_url)
    attempt = 0

    loop do
      attempt += 1
      begin
        code, res_body, headers = perform_http(method, uri, body)
      rescue Timeout::Error, Errno::ECONNRESET, Errno::ETIMEDOUT, SocketError => e
        raise ProvisionError, "Network failure on #{method.upcase} #{uri.request_uri}: #{e.message}" if attempt >= max_attempts

        @sleeper.call([2**(attempt - 1), 8].min)
        next
      end

      if code.between?(200, 299)
        return res_body.to_s.strip.empty? ? {} : JSON.parse(res_body)
      end

      if RETRYABLE_CODES.include?(code) && attempt < max_attempts
        @sleeper.call(retry_delay(headers, attempt - 1))
        next
      end

      raise ProvisionError.new("ASC #{method.upcase} #{uri.request_uri} failed (#{code}): #{res_body.to_s[0, 350]}", code: code)
    end
  end

  def find_exact_bundle_id(identifier)
    next_url = "/v1/bundleIds?filter[identifier]=#{URI.encode_www_form_component(identifier)}&limit=200"
    pages = 0
    while next_url && pages < 20
      pages += 1
      payload = request_json(:get, next_url)
      hit = Array(payload['data']).find { |row| row.dig('attributes', 'identifier') == identifier }
      return hit if hit

      nxt = payload.dig('links', 'next')
      next_url = nxt.is_a?(String) && !nxt.empty? ? nxt : nil
    end
    nil
  end

  def ensure_bundle_id!(identifier, name: 'TarotApple', platform: 'IOS')
    existing = find_exact_bundle_id(identifier)
    return existing.fetch('id') if existing

    begin
      created = request_json(
        :post,
        '/v1/bundleIds',
        body: {
          data: {
            type: 'bundleIds',
            attributes: {
              identifier: identifier,
              name: name,
              platform: platform
            }
          }
        }
      )
      created.dig('data', 'id') || raise(ProvisionError, "Missing bundleId id in response for #{identifier}")
    rescue ProvisionError => e
      raise unless e.code == 409

      rechecked = find_exact_bundle_id(identifier)
      raise unless rechecked

      rechecked.fetch('id')
    end
  end

  def list_capabilities(bundle_resource_id)
    next_url = "/v1/bundleIds/#{URI.encode_www_form_component(bundle_resource_id)}/bundleIdCapabilities"
    caps = []
    pages = 0
    while next_url && pages < 20
      pages += 1
      payload = request_json(:get, next_url)
      Array(payload['data']).each do |row|
        ctype = row.dig('attributes', 'capabilityType').to_s
        caps << ctype unless ctype.empty?
      end
      nxt = payload.dig('links', 'next')
      next_url = nxt.is_a?(String) && !nxt.empty? ? nxt : nil
    end
    caps.uniq
  end

  def enable_capability!(bundle_resource_id, capability_type, settings: nil)
    caps = list_capabilities(bundle_resource_id)
    return :already_enabled if caps.include?(capability_type)

    attrs = { capabilityType: capability_type }
    attrs[:settings] = settings if settings
    begin
      request_json(
        :post,
        '/v1/bundleIdCapabilities',
        body: {
          data: {
            type: 'bundleIdCapabilities',
            attributes: attrs,
            relationships: {
              bundleId: {
                data: { type: 'bundleIds', id: bundle_resource_id }
              }
            }
          }
        }
      )
      :enabled
    rescue ProvisionError => e
      if e.code == 409 && list_capabilities(bundle_resource_id).include?(capability_type)
        return :already_enabled
      end

      raise
    end
  end

  def provision_all(env)
    bundle_id = (env['BUNDLE_ID'] || 'io.cosine.tarot.ios').strip
    want_apns = env['TAROT_APNS'] == 'YES'
    want_icloud = env['TAROT_ICLOUD_KVS'] == 'YES'
    want_apple_signin = env['TAROT_APPLE_SIGNIN'] == 'YES'
    want_app_group = env['TAROT_APP_GROUP_ENABLED'] == 'YES'

    strict_apns = env['STRICT_APNS'] == '1'
    strict_icloud = env['STRICT_ICLOUD_KVS'] == '1'
    strict_apple_signin = env['STRICT_APPLE_SIGNIN'] == '1'
    strict_app_groups = env['STRICT_APP_GROUPS'] == '1'

    resolved = {
      'TAROT_APNS' => want_apns ? 'YES' : 'NO',
      'TAROT_ICLOUD_KVS' => want_icloud ? 'YES' : 'NO',
      'TAROT_APPLE_SIGNIN' => want_apple_signin ? 'YES' : 'NO',
      'TAROT_APP_GROUP_ENABLED' => want_app_group ? 'YES' : ''
    }
    rows = []
    warnings = []

    bundle_res_id = ensure_bundle_id!(bundle_id, name: 'TarotApple', platform: 'IOS')

    if want_apns
      begin
        state = enable_capability!(bundle_res_id, 'PUSH_NOTIFICATIONS')
        rows << ['PUSH_NOTIFICATIONS', 'YES', 'YES', state.to_s]
      rescue ProvisionError => e
        raise if strict_apns

        resolved['TAROT_APNS'] = 'NO'
        warnings << "Downgraded TAROT_APNS to NO: #{e.message}"
        rows << ['PUSH_NOTIFICATIONS', 'YES', 'NO', 'downgraded']
      end
    else
      rows << ['PUSH_NOTIFICATIONS', 'NO', 'NO', 'not_requested']
    end

    if want_icloud
      icloud_settings = [{ key: 'ICLOUD_VERSION', options: [{ key: 'XCODE_6', enabled: true }] }]
      begin
        state = enable_capability!(bundle_res_id, 'ICLOUD', settings: icloud_settings)
        rows << ['ICLOUD', 'YES', 'YES', state.to_s]
      rescue ProvisionError => e
        raise if strict_icloud

        resolved['TAROT_ICLOUD_KVS'] = 'NO'
        warnings << "Downgraded TAROT_ICLOUD_KVS to NO: #{e.message}"
        rows << ['ICLOUD', 'YES', 'NO', 'downgraded']
      end
    else
      rows << ['ICLOUD', 'NO', 'NO', 'not_requested']
    end

    if want_apple_signin
      apple_signin_settings = [
        {
          key: 'APPLE_ID_AUTH_APP_CONSENT',
          options: [{ key: 'PRIMARY_APP_CONSENT', enabled: true }]
        }
      ]
      begin
        state = enable_capability!(bundle_res_id, 'APPLE_ID_AUTH', settings: apple_signin_settings)
        rows << ['APPLE_ID_AUTH', 'YES', 'YES', state.to_s]
      rescue ProvisionError => e
        raise if strict_apple_signin

        resolved['TAROT_APPLE_SIGNIN'] = 'NO'
        warnings << "Downgraded TAROT_APPLE_SIGNIN to NO: #{e.message}"
        rows << ['APPLE_ID_AUTH', 'YES', 'NO', 'downgraded']
      end
    else
      rows << ['APPLE_ID_AUTH', 'NO', 'NO', 'not_requested']
    end

    if want_app_group
      begin
        state = enable_capability!(bundle_res_id, 'APP_GROUPS')
        rows << ['APP_GROUPS', 'YES', 'YES', state.to_s]
      rescue ProvisionError => e
        raise if strict_app_groups

        resolved['TAROT_APP_GROUP_ENABLED'] = ''
        warnings << "Downgraded TAROT_APP_GROUP_ENABLED to disabled: #{e.message}"
        rows << ['APP_GROUPS', 'YES', 'NO', 'downgraded']
      end
    else
      rows << ['APP_GROUPS', 'NO', 'NO', 'not_requested']
    end

    { bundle_id: bundle_id, resolved: resolved, rows: rows, warnings: warnings }
  end

  def self.render_markdown_summary(result)
    lines = [
      "### Apple Capability Provisioning (`#{result[:bundle_id]}`)",
      '',
      '| Capability | Requested | Effective | Status |',
      '| --- | --- | --- | --- |'
    ]
    result[:rows].each do |cap, req, eff, status|
      lines << "| `#{cap}` | `#{req}` | `#{eff}` | `#{status}` |"
    end
    unless result[:warnings].empty?
      lines << ''
      result[:warnings].each { |w| lines << "> ⚠️ #{w}" }
    end
    lines.join("\n") + "\n"
  end

  private

  def perform_http(method, uri, body)
    return @transport.call(method, uri, body) if @transport

    klass = case method
            when :get then Net::HTTP::Get
            when :post then Net::HTTP::Post
            else raise ArgumentError, "Unsupported HTTP method: #{method}"
            end
    req = klass.new(uri)
    req['Authorization'] = "Bearer #{@jwt}"
    req['Accept'] = 'application/json'
    if body
      req['Content-Type'] = 'application/json'
      req.body = JSON.generate(body)
    end
    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) { |h| h.request(req) }
    headers = {}
    res.each_header { |k, v| headers[k] = v }
    [res.code.to_i, res.body.to_s, headers]
  end
end

def run_capability_self_test!
  sleeps = []

  # 1. Off-origin rejection
  prov = AppleCapabilityProvisioner.new(jwt: 'dummy', sleeper: ->(s) { sleeps << s })
  rejected = false
  begin
    prov.resolve_uri('https://evil.example.com/v1/bundleIds')
  rescue AppleCapabilityProvisioner::ProvisionError
    rejected = true
  end
  raise 'Expected off-origin URL to be rejected' unless rejected

  # 2. Retry on 429 + Retry-After, no retry on 403
  calls = 0
  prov_retry = AppleCapabilityProvisioner.new(
    jwt: 'dummy',
    sleeper: ->(s) { sleeps << s },
    transport: lambda do |_m, _u, _b|
      calls += 1
      calls == 1 ? [429, '{"errors":[]}', { 'Retry-After' => '2' }] : [200, '{"data":[]}', {}]
    end
  )
  prov_retry.request_json(:get, '/v1/bundleIds')
  raise 'Expected retry on 429' unless calls == 2 && sleeps == [2]

  calls_403 = 0
  prov_403 = AppleCapabilityProvisioner.new(
    jwt: 'dummy',
    sleeper: ->(_s) {},
    transport: lambda do |_m, _u, _b|
      calls_403 += 1
      [403, '{"errors":[{"detail":"forbidden"}]}', {}]
    end
  )
  got_403 = false
  begin
    prov_403.request_json(:get, '/v1/bundleIds')
  rescue AppleCapabilityProvisioner::ProvisionError => e
    got_403 = (e.code == 403)
  end
  raise 'Expected immediate 403 failure without retries' unless got_403 && calls_403 == 1

  # 3. Pagination + idempotent enable + 409 conflict recheck + non-strict downgrade + strict raise
  cap_list_calls = 0
  prov_flow = AppleCapabilityProvisioner.new(
    jwt: 'dummy',
    sleeper: ->(_s) {},
    transport: lambda do |method, uri, body|
      if method == :get && uri.path == '/v1/bundleIds'
        if uri.query.to_s.include?('page=2')
          [200, JSON.generate({
            data: [{ id: 'BID123', attributes: { identifier: 'io.cosine.tarot.ios' } }],
            links: {}
          }), {}]
        else
          [200, JSON.generate({
            data: [{ id: 'OTHER', attributes: { identifier: 'io.cosine.tarot.ios.tests' } }],
            links: { next: 'https://api.appstoreconnect.apple.com/v1/bundleIds?page=2' }
          }), {}]
        end
      elsif method == :get && uri.path == '/v1/bundleIds/BID123/bundleIdCapabilities'
        cap_list_calls += 1
        caps = cap_list_calls >= 3 ? [{ attributes: { capabilityType: 'ICLOUD' } }] : []
        [200, JSON.generate({ data: caps }), {}]
      elsif method == :post && uri.path == '/v1/bundleIdCapabilities'
        ctype = body.dig(:data, :attributes, :capabilityType)
        case ctype
        when 'PUSH_NOTIFICATIONS'
          [201, JSON.generate({ data: { id: 'CAP_PUSH' } }), {}]
        when 'ICLOUD'
          [409, '{"errors":[{"code":"CONFLICT"}]}', {}]
        when 'APPLE_ID_AUTH'
          settings = body.dig(:data, :attributes, :settings)
          expected = [{ key: 'APPLE_ID_AUTH_APP_CONSENT', options: [{ key: 'PRIMARY_APP_CONSENT', enabled: true }] }]
          raise "Missing PRIMARY_APP_CONSENT settings on APPLE_ID_AUTH: #{settings.inspect}" unless settings == expected
          [201, JSON.generate({ data: { id: 'CAP_SIWA' } }), {}]
        when 'APP_GROUPS'
          [403, '{"errors":[{"detail":"team lacks capability"}]}', {}]
        else
          [500, '{}', {}]
        end
      else
        raise "Unexpected request: #{method} #{uri}"
      end
    end
  )

  res = prov_flow.provision_all({
    'BUNDLE_ID' => 'io.cosine.tarot.ios',
    'TAROT_APNS' => 'YES',
    'TAROT_ICLOUD_KVS' => 'YES',
    'TAROT_APPLE_SIGNIN' => 'YES',
    'TAROT_APP_GROUP_ENABLED' => 'YES'
  })
  raise "Unexpected resolved flags: #{res[:resolved]}" unless res[:resolved] == {
    'TAROT_APNS' => 'YES',
    'TAROT_ICLOUD_KVS' => 'YES',
    'TAROT_APPLE_SIGNIN' => 'YES',
    'TAROT_APP_GROUP_ENABLED' => ''
  }

  strict_failed = false
  begin
    prov_flow.provision_all({
      'BUNDLE_ID' => 'io.cosine.tarot.ios',
      'TAROT_APP_GROUP_ENABLED' => 'YES',
      'STRICT_APP_GROUPS' => '1'
    })
  rescue AppleCapabilityProvisioner::ProvisionError
    strict_failed = true
  end
  raise 'Expected STRICT_APP_GROUPS=1 to raise on 403' unless strict_failed

  puts 'ci/ensure_apple_capabilities.rb self-test passed.'
end

if $PROGRAM_NAME == __FILE__
  if ARGV.include?('--self-test')
    run_capability_self_test!
    exit 0
  end

  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )
  provisioner = AppleCapabilityProvisioner.new(jwt: jwt)
  result = provisioner.provision_all(ENV)
  summary = AppleCapabilityProvisioner.render_markdown_summary(result)
  puts summary

  if ARGV.include?('--github-env') && ENV['GITHUB_ENV'] && !ENV['GITHUB_ENV'].empty?
    File.open(ENV['GITHUB_ENV'], 'a') do |f|
      result[:resolved].each { |k, v| f.puts "#{k}=#{v}" }
    end
  end

  if ENV['GITHUB_STEP_SUMMARY'] && !ENV['GITHUB_STEP_SUMMARY'].empty?
    File.open(ENV['GITHUB_STEP_SUMMARY'], 'a') { |f| f.puts(summary) }
  end
end
