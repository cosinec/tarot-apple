#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Best-effort post-upload helper that attaches an uploaded TestFlight build
# to configured internal (`TESTFLIGHT_GROUPS`) and external (`TESTFLIGHT_EXTERNAL_GROUPS`)
# beta groups and submits external beta review when external groups are attached.

require 'json'
require 'net/http'
require 'uri'
require_relative 'asc_jwt'

ASC_HOST = 'api.appstoreconnect.apple.com'

def asc_request(method, path, jwt, body: nil)
  uri = URI("https://#{ASC_HOST}#{path}")
  klass = case method
          when :get then Net::HTTP::Get
          when :post then Net::HTTP::Post
          when :patch then Net::HTTP::Patch
          else raise ArgumentError, "Unsupported method: #{method}"
          end
  req = klass.new(uri)
  req['Authorization'] = "Bearer #{jwt}"
  req['Accept'] = 'application/json'
  if body
    req['Content-Type'] = 'application/json'
    req.body = JSON.generate(body)
  end
  Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) do |http|
    http.request(req)
  end
end

def parse_csv_names(raw)
  raw.to_s.split(',').map(&:strip).reject(&:empty?).uniq
end

def ensure_internal_group_and_testers(app_id, group_name, existing_group, jwt)
  group = existing_group
  unless group
    create_res = asc_request(
      :post,
      '/v1/betaGroups',
      jwt,
      body: {
        data: {
          type: 'betaGroups',
          attributes: {
            name: group_name,
            isInternalGroup: true,
            hasAccessToAllBuilds: true
          },
          relationships: {
            app: { data: { type: 'apps', id: app_id } }
          }
        }
      }
    )
    if create_res.code.to_i.between?(200, 299)
      group = JSON.parse(create_res.body)['data']
      puts "Created internal TestFlight group '#{group_name}' (#{group && group['id']})."
    else
      warn "Could not auto-create internal beta group '#{group_name}' (#{create_res.code}): #{create_res.body.to_s[0, 300]}"
      return nil
    end
  end

  gid = group && group['id']
  return group unless gid

  begin
    testers_res = asc_request(:get, '/v1/betaTesters?limit=50', jwt)
    if testers_res.is_a?(Net::HTTPSuccess)
      tester_ids = Array(JSON.parse(testers_res.body)['data']).map { |t| t['id'] }.compact.uniq
      unless tester_ids.empty?
        add_res = asc_request(
          :post,
          "/v1/betaGroups/#{URI.encode_www_form_component(gid)}/relationships/betaTesters",
          jwt,
          body: { data: tester_ids.map { |tid| { type: 'betaTesters', id: tid } } }
        )
        puts "Synced #{tester_ids.size} team internal tester(s) to '#{group_name}' (HTTP #{add_res.code})."
      end
    end
  rescue StandardError => e
    warn "Non-fatal error syncing internal testers to '#{group_name}': #{e.message}"
  end

  group
end

if $PROGRAM_NAME == __FILE__
  internal_names = parse_csv_names(ENV['TESTFLIGHT_GROUPS'])
  external_names = parse_csv_names(ENV['TESTFLIGHT_EXTERNAL_GROUPS'])
  if internal_names.empty? && external_names.empty?
    puts 'No TESTFLIGHT_GROUPS or TESTFLIGHT_EXTERNAL_GROUPS configured; skipping group attachment.'
    exit 0
  end

  bundle_id = ENV.fetch('BUNDLE_ID', 'io.cosine.tarot.ios')
  build_number = ENV.fetch('BUILD_NUMBER')
  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )

  apps_res = asc_request(:get, "/v1/apps?filter[bundleId]=#{URI.encode_www_form_component(bundle_id)}&limit=5", jwt)
  abort "ASC app lookup failed (#{apps_res.code})" unless apps_res.is_a?(Net::HTTPSuccess)
  app = Array(JSON.parse(apps_res.body)['data']).find { |a| a.dig('attributes', 'bundleId') == bundle_id }
  abort "App #{bundle_id} not found in ASC" unless app
  app_id = app.fetch('id')

  build_id = nil
  12.times do |attempt|
    builds_res = asc_request(
      :get,
      "/v1/builds?filter[app]=#{URI.encode_www_form_component(app_id)}&filter[version]=#{URI.encode_www_form_component(build_number)}&limit=5",
      jwt
    )
    if builds_res.is_a?(Net::HTTPSuccess)
      row = Array(JSON.parse(builds_res.body)['data']).first
      if row
        build_id = row.fetch('id')
        break
      end
    end
    puts "Waiting for ASC build #{build_number} to index (attempt #{attempt + 1}/12)..."
    sleep 15
  end

  unless build_id
    warn "Build #{build_number} not yet indexed in ASC; skipping beta group attachment."
    exit 0
  end

  groups_res = asc_request(:get, "/v1/apps/#{URI.encode_www_form_component(app_id)}/betaGroups?limit=200", jwt)
  abort "ASC betaGroups lookup failed (#{groups_res.code})" unless groups_res.is_a?(Net::HTTPSuccess)
  groups_by_name = {}
  Array(JSON.parse(groups_res.body)['data']).each do |g|
    name = g.dig('attributes', 'name').to_s.strip
    groups_by_name[name] = g unless name.empty?
  end

  attached_external = false
  (internal_names + external_names).uniq.each do |group_name|
    group = groups_by_name[group_name]
    if internal_names.include?(group_name)
      group = ensure_internal_group_and_testers(app_id, group_name, group, jwt)
      groups_by_name[group_name] = group if group
    end
    unless group
      warn "Beta group '#{group_name}' not found on #{bundle_id}; skipping."
      next
    end
    gid = group.fetch('id')
    if group.dig('attributes', 'hasAccessToAllBuilds') == true
      puts "Internal beta group '#{group_name}' (#{gid}) already has access to all builds."
      next
    end
    res = asc_request(
      :post,
      "/v1/betaGroups/#{URI.encode_www_form_component(gid)}/relationships/builds",
      jwt,
      body: { data: [{ type: 'builds', id: build_id }] }
    )
    if res.code.to_i.between?(200, 299) || res.code.to_i == 409
      puts "Attached build #{build_number} (#{build_id}) to beta group '#{group_name}'."
      attached_external = true if external_names.include?(group_name)
    else
      warn "Failed attaching build to '#{group_name}' (#{res.code}): #{res.body.to_s[0, 300]}"
    end
  end

  if attached_external
    sub_res = asc_request(
      :post,
      '/v1/betaAppReviewSubmissions',
      jwt,
      body: {
        data: {
          type: 'betaAppReviewSubmissions',
          relationships: { build: { data: { type: 'builds', id: build_id } } }
        }
      }
    )
    if sub_res.code.to_i.between?(200, 299) || sub_res.code.to_i == 409
      puts "Submitted build #{build_number} for external Beta App Review."
    else
      warn "External Beta App Review submission returned #{sub_res.code}: #{sub_res.body.to_s[0, 300]}"
    end
  end
end
