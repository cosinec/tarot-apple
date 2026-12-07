#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Queries App Store Connect for the target bundle ID's open train and highest build number,
# optionally auto-bumping a closed marketing version train and emitting monotonic build numbers.

require 'json'
require 'net/http'
require 'uri'
require_relative 'asc_jwt'

CLOSED_STORE_STATES = %w[
  READY_FOR_SALE
  PENDING_DEVELOPER_RELEASE
  PROCESSING_FOR_APP_STORE
  IN_REVIEW
  WAITING_FOR_REVIEW
  PENDING_APPLE_RELEASE
].freeze

ASC_ORIGIN = URI('https://api.appstoreconnect.apple.com').freeze

def asc_resolve_url(path_or_url)
  uri = if path_or_url.start_with?('https://')
          URI(path_or_url)
        elsif path_or_url.start_with?('/')
          URI.join(ASC_ORIGIN.to_s, path_or_url)
        else
          raise ArgumentError, "Unsupported ASC URL: #{path_or_url}"
        end
  unless uri.scheme == 'https' && uri.host == ASC_ORIGIN.host
    raise ArgumentError, "Refusing off-origin ASC URL: #{uri}"
  end

  uri
end

def asc_get_json(path_or_url, jwt)
  uri = asc_resolve_url(path_or_url)
  req = Net::HTTP::Get.new(uri)
  req['Authorization'] = "Bearer #{jwt}"
  req['Accept'] = 'application/json'

  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) do |http|
    http.request(req)
  end
  unless res.is_a?(Net::HTTPSuccess)
    raise "ASC GET #{uri.request_uri} failed (#{res.code}): #{res.body.to_s[0, 400]}"
  end

  JSON.parse(res.body)
end

def maximum_build_number(app_id, jwt, fetcher: nil)
  fetch = fetcher || ->(url) { asc_get_json(url, jwt) }
  next_url = "/v1/builds?filter[app]=#{URI.encode_www_form_component(app_id)}&fields[builds]=version&limit=200"
  max_val = 0
  pages = 0

  while next_url && pages < 50
    pages += 1
    payload = fetch.call(next_url)
    Array(payload['data']).each do |item|
      ver_str = item.dig('attributes', 'version').to_s.strip
      next unless ver_str.match?(/\A\d+\z/)

      num = ver_str.to_i
      max_val = num if num > max_val
    end
    next_link = payload.dig('links', 'next')
    next_url = next_link.is_a?(String) && !next_link.empty? ? next_link : nil
  end

  max_val
end

def bump_patch_version(version)
  parts = version.to_s.strip.split('.').map(&:to_i)
  parts << 0 while parts.size < 3
  parts[2] += 1
  parts.first(3).join('.')
end

def closed_versions_for_app(app_id, jwt)
  url = "/v1/apps/#{URI.encode_www_form_component(app_id)}/appStoreVersions?filter[platform]=IOS&fields[appStoreVersions]=versionString,appStoreState&limit=50"
  payload = asc_get_json(url, jwt)
  closed = {}
  Array(payload['data']).each do |row|
    v = row.dig('attributes', 'versionString').to_s.strip
    state = row.dig('attributes', 'appStoreState').to_s.strip
    closed[v] = state if !v.empty? && CLOSED_STORE_STATES.include?(state)
  end
  closed
end

def read_default_xcconfig_versions(path = 'Config.defaults.xcconfig')
  marketing = '0.1.0'
  floor = 1
  if File.file?(path)
    File.readlines(path).each do |line|
      if line =~ /\A\s*MARKETING_VERSION\s*=\s*([0-9]+(?:\.[0-9]+){1,2})\s*\z/
        marketing = Regexp.last_match(1)
      elsif line =~ /\A\s*CURRENT_PROJECT_VERSION\s*=\s*(\d+)\s*\z/
        floor = Regexp.last_match(1).to_i
      end
    end
  end
  [marketing, floor]
end

if $PROGRAM_NAME == __FILE__
  default_marketing, default_floor = read_default_xcconfig_versions
  bundle_id = ENV.fetch('BUNDLE_ID', 'io.cosine.tarot.ios')
  marketing_version = ENV['REQUESTED_MARKETING_VERSION'].to_s.strip
  marketing_version = default_marketing if marketing_version.empty?
  requested_build = ENV['REQUESTED_BUILD_NUMBER'].to_s.strip
  floor_build = (ENV['FLOOR_BUILD_NUMBER'] || default_floor).to_i
  auto_advance = ENV['AUTO_ADVANCE_CLOSED_TRAIN'] == '1'
  enforce_open = ENV['ENFORCE_OPEN_TRAIN'] == '1'
  write_github_env = ARGV.include?('--github-env')

  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )

  apps_payload = asc_get_json("/v1/apps?filter[bundleId]=#{URI.encode_www_form_component(bundle_id)}&limit=10", jwt)
  app_row = Array(apps_payload['data']).find { |a| a.dig('attributes', 'bundleId') == bundle_id }

  if app_row.nil?
    build_number = requested_build.match?(/\A\d+\z/) ? requested_build.to_i : [floor_build, 1].max
    warn "App #{bundle_id} not yet registered in App Store Connect; using version=#{marketing_version} build=#{build_number}"
  else
    app_id = app_row.fetch('id')
    closed = closed_versions_for_app(app_id, jwt)
    if closed.key?(marketing_version)
      if auto_advance
        original = marketing_version
        marketing_version = bump_patch_version(marketing_version) while closed.key?(marketing_version)
        warn "Train #{original} is closed (#{closed[original]}); auto-advancing MARKETING_VERSION to #{marketing_version}"
      elsif enforce_open
        abort "ERROR: App Store train #{marketing_version} is closed (#{closed[marketing_version]}). Bump MARKETING_VERSION or enable AUTO_ADVANCE_CLOSED_TRAIN=1."
      end
    end

    asc_max = maximum_build_number(app_id, jwt)
    build_number = if requested_build.match?(/\A\d+\z/)
                     req = requested_build.to_i
                     abort "ERROR: REQUESTED_BUILD_NUMBER=#{req} must exceed existing ASC max #{asc_max}" if req <= asc_max
                     req
                   else
                     [asc_max, floor_build].max + 1
                   end
  end

  puts "MARKETING_VERSION=#{marketing_version}"
  puts "BUILD_NUMBER=#{build_number}"

  if write_github_env && ENV['GITHUB_ENV'] && !ENV['GITHUB_ENV'].empty?
    File.open(ENV['GITHUB_ENV'], 'a') do |f|
      f.puts "MARKETING_VERSION=#{marketing_version}"
      f.puts "BUILD_NUMBER=#{build_number}"
    end
  end
end
