#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Upserts `zh-Hans` and `en-US` TestFlight `betaBuildLocalizations` (`whatsNew`)
# for the uploaded `BUILD_NUMBER`.

require 'json'
require 'net/http'
require 'uri'
require_relative 'asc_jwt'

ASC_HOST = 'api.appstoreconnect.apple.com'

def asc_http(method, path, jwt, body: nil)
  uri = URI("https://#{ASC_HOST}#{path}")
  klass = case method
          when :get then Net::HTTP::Get
          when :post then Net::HTTP::Post
          when :patch then Net::HTTP::Patch
          else raise ArgumentError, "Unsupported HTTP method: #{method}"
          end
  req = klass.new(uri)
  req['Authorization'] = "Bearer #{jwt}"
  req['Accept'] = 'application/json'
  if body
    req['Content-Type'] = 'application/json'
    req.body = JSON.generate(body)
  end
  Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) { |h| h.request(req) }
end

if $PROGRAM_NAME == __FILE__
  bundle_id = ENV.fetch('BUNDLE_ID', 'io.cosine.tarot.ios')
  build_number = ENV.fetch('BUILD_NUMBER')
  zh_file = ENV['RELEASE_NOTES_ZH_FILE'].to_s
  en_file = ENV['RELEASE_NOTES_EN_FILE'].to_s

  notes_by_locale = {}
  notes_by_locale['zh-Hans'] = File.read(zh_file).strip if !zh_file.empty? && File.file?(zh_file)
  notes_by_locale['en-US'] = File.read(en_file).strip if !en_file.empty? && File.file?(en_file)
  notes_by_locale.reject! { |_, v| v.empty? }

  if notes_by_locale.empty?
    puts 'No non-empty release note files found; skipping betaBuildLocalizations sync.'
    exit 0
  end

  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )

  apps_res = asc_http(:get, "/v1/apps?filter[bundleId]=#{URI.encode_www_form_component(bundle_id)}&limit=5", jwt)
  abort "ASC app lookup failed (#{apps_res.code})" unless apps_res.is_a?(Net::HTTPSuccess)
  app = Array(JSON.parse(apps_res.body)['data']).find { |a| a.dig('attributes', 'bundleId') == bundle_id }
  abort "App #{bundle_id} not found in ASC" unless app
  app_id = app.fetch('id')

  build_id = nil
  12.times do |attempt|
    res = asc_http(
      :get,
      "/v1/builds?filter[app]=#{URI.encode_www_form_component(app_id)}&filter[version]=#{URI.encode_www_form_component(build_number)}&limit=5",
      jwt
    )
    if res.is_a?(Net::HTTPSuccess)
      row = Array(JSON.parse(res.body)['data']).first
      if row
        build_id = row.fetch('id')
        break
      end
    end
    puts "Waiting for ASC build #{build_number} before syncing whatsNew (attempt #{attempt + 1}/12)..."
    sleep 15
  end

  unless build_id
    warn "Build #{build_number} not yet indexed in ASC; skipping localization sync."
    exit 0
  end

  existing_res = asc_http(:get, "/v1/builds/#{URI.encode_www_form_component(build_id)}/betaBuildLocalizations?limit=50", jwt)
  existing_by_locale = {}
  if existing_res.is_a?(Net::HTTPSuccess)
    Array(JSON.parse(existing_res.body)['data']).each do |loc|
      l = loc.dig('attributes', 'locale').to_s
      existing_by_locale[l] = loc.fetch('id') unless l.empty?
    end
  end

  notes_by_locale.each do |locale, whats_new|
    if existing_by_locale.key?(locale)
      loc_id = existing_by_locale[locale]
      res = asc_http(
        :patch,
        "/v1/betaBuildLocalizations/#{URI.encode_www_form_component(loc_id)}",
        jwt,
        body: {
          data: {
            type: 'betaBuildLocalizations',
            id: loc_id,
            attributes: { whatsNew: whats_new }
          }
        }
      )
      puts "PATCH betaBuildLocalizations[#{locale}] -> #{res.code}"
    else
      res = asc_http(
        :post,
        '/v1/betaBuildLocalizations',
        jwt,
        body: {
          data: {
            type: 'betaBuildLocalizations',
            attributes: { locale: locale, whatsNew: whats_new },
            relationships: { build: { data: { type: 'builds', id: build_id } } }
          }
        }
      )
      puts "POST betaBuildLocalizations[#{locale}] -> #{res.code}"
    end
  end
end
