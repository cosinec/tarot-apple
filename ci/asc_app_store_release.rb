#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# App Store (not TestFlight) release automation for 星璃塔羅 via the App Store Connect API.
#
#   ruby ci/asc_app_store_release.rb inspect              # read-only status report
#   ruby ci/asc_app_store_release.rb prepare              # idempotently apply appstore/metadata.json
#   ruby ci/asc_app_store_release.rb screenshots <dir>    # replace screenshots from <dir>/<displayType>/*.png
#   ruby ci/asc_app_store_release.rb submit               # attach build, review details, submit for review
#   ruby ci/asc_app_store_release.rb --self-test
#
# Env: APP_STORE_CONNECT_ISSUER_ID, APP_STORE_CONNECT_KEY_ID, APP_STORE_CONNECT_KEY_PATH,
#      BUNDLE_ID (default io.cosine.tarot.ios), BUILD_NUMBER (submit; default newest valid build of the version),
#      REVIEW_CONTACT_PHONE (submit; required by App Review).

require 'digest'
require 'json'
require 'net/http'
require 'uri'
require_relative 'asc_jwt'

module AppStoreRelease
  module_function

  ASC_HOST = 'api.appstoreconnect.apple.com'
  ROOT = File.expand_path('..', __dir__)
  METADATA_PATH = File.join(ROOT, 'appstore', 'metadata.json')

  class ApiError < StandardError; end

  def jwt
    @jwt = nil if @jwt_at && Time.now - @jwt_at > 600
    @jwt ||= begin
      @jwt_at = Time.now
      AppStoreConnectJWT.generate(
        issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
        key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
        key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
      )
    end
  end

  def api(method, path, body = nil, allow: [])
    uri = URI(path.start_with?('http') ? path : "https://#{ASC_HOST}#{path}")
    klass = { get: Net::HTTP::Get, post: Net::HTTP::Post, patch: Net::HTTP::Patch, delete: Net::HTTP::Delete }.fetch(method)
    req = klass.new(uri)
    req['Authorization'] = "Bearer #{jwt}"
    req['Accept'] = 'application/json'
    if body
      req['Content-Type'] = 'application/json'
      req.body = JSON.generate(body)
    end
    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 20, read_timeout: 60) { |h| h.request(req) }
    code = res.code.to_i
    return nil if allow.include?(code)
    raise ApiError, "#{method.upcase} #{uri.path} -> #{code}: #{res.body.to_s[0, 1500]}" unless code.between?(200, 299)

    res.body.to_s.empty? ? {} : JSON.parse(res.body)
  end

  def get_all(path)
    rows = []
    url = path
    while url
      page = api(:get, url)
      rows.concat(Array(page['data']))
      url = page.dig('links', 'next')
    end
    rows
  end

  def app
    bundle_id = ENV.fetch('BUNDLE_ID', 'io.cosine.tarot.ios')
    @app ||= Array(api(:get, "/v1/apps?filter[bundleId]=#{URI.encode_www_form_component(bundle_id)}")['data'])
             .find { |a| a.dig('attributes', 'bundleId') == bundle_id } || raise(ApiError, "app #{bundle_id} not found")
  end

  def metadata
    @metadata ||= JSON.parse(File.read(METADATA_PATH))
  end

  # The editable appInfo is the one not yet READY_FOR_DISTRIBUTION.
  def editable_app_info
    infos = get_all("/v1/apps/#{app['id']}/appInfos")
    infos.find { |i| i.dig('attributes', 'appStoreState') != 'READY_FOR_SALE' && i.dig('attributes', 'state') != 'READY_FOR_DISTRIBUTION' } || infos.first
  end

  def ios_version(create: false)
    version_string = metadata.fetch('version')
    rows = get_all("/v1/apps/#{app['id']}/appStoreVersions?filter[platform]=IOS")
    found = rows.find { |v| v.dig('attributes', 'versionString') == version_string }
    editable = rows.find { |v| %w[PREPARE_FOR_SUBMISSION DEVELOPER_REJECTED REJECTED METADATA_REJECTED].include?(v.dig('attributes', 'appStoreState')) }
    return found if found
    if editable && create
      # Re-point the open draft at our version string instead of creating a second one.
      api(:patch, "/v1/appStoreVersions/#{editable['id']}", { data: { type: 'appStoreVersions', id: editable['id'], attributes: { versionString: version_string } } })
      return api(:get, "/v1/appStoreVersions/#{editable['id']}")['data']
    end
    return nil unless create

    api(:post, '/v1/appStoreVersions', {
          data: {
            type: 'appStoreVersions',
            attributes: { platform: 'IOS', versionString: version_string, releaseType: metadata.fetch('releaseType') },
            relationships: { app: { data: { type: 'apps', id: app['id'] } } }
          }
        })['data']
  end

  # ---------------------------------------------------------------- inspect

  def inspect_state
    a = app
    puts "App #{a['id']} name=#{a.dig('attributes', 'name')} primaryLocale=#{a.dig('attributes', 'primaryLocale')} " \
         "contentRights=#{a.dig('attributes', 'contentRightsDeclaration').inspect}"
    get_all("/v1/apps/#{a['id']}/appInfos").each do |info|
      attrs = info['attributes']
      puts "appInfo #{info['id']} state=#{attrs['state'] || attrs['appStoreState']} ageRating=#{attrs['appStoreAgeRating']}"
      get_all("/v1/appInfos/#{info['id']}/appInfoLocalizations").each do |l|
        la = l['attributes']
        puts "  infoLoc #{la['locale']}: name=#{la['name'].inspect} subtitle=#{la['subtitle'].inspect} privacy=#{la['privacyPolicyUrl'].inspect}"
      end
      cat = api(:get, "/v1/appInfos/#{info['id']}/primaryCategory", allow: [404])
      puts "  primaryCategory=#{cat&.dig('data', 'id').inspect}"
      age = api(:get, "/v1/appInfos/#{info['id']}/ageRatingDeclaration", allow: [404])
      puts "  ageRatingDeclaration=#{age && JSON.generate(age.dig('data', 'attributes'))}"
    end
    get_all("/v1/apps/#{a['id']}/appStoreVersions").each do |v|
      va = v['attributes']
      puts "version #{v['id']} #{va['platform']} #{va['versionString']} state=#{va['appStoreState']} release=#{va['releaseType']}"
      get_all("/v1/appStoreVersions/#{v['id']}/appStoreVersionLocalizations").each do |l|
        sets = get_all("/v1/appStoreVersionLocalizations/#{l['id']}/appScreenshotSets")
        shots = sets.map { |s| "#{s.dig('attributes', 'screenshotDisplayType')}" }.join(',')
        puts "  verLoc #{l.dig('attributes', 'locale')} desc=#{l.dig('attributes', 'description').to_s.size}ch kw=#{l.dig('attributes', 'keywords').inspect} support=#{l.dig('attributes', 'supportUrl').inspect} sets=[#{shots}]"
      end
    end
    builds = api(:get, "/v1/builds?filter[app]=#{a['id']}&sort=-uploadedDate&limit=5&include=preReleaseVersion")
    Array(builds['data']).each do |b|
      ba = b['attributes']
      puts "build #{b['id']} #{ba['version']} state=#{ba['processingState']} expired=#{ba['expired']} uploaded=#{ba['uploadedDate']}"
    end
    avail = api(:get, "/v1/apps/#{a['id']}/appAvailabilityV2", allow: [404])
    puts "availability=#{avail ? JSON.generate(avail.dig('data', 'attributes')) : 'none'}"
    sched = api(:get, "/v1/apps/#{a['id']}/appPriceSchedule", allow: [404])
    puts "priceSchedule=#{sched ? sched.dig('data', 'id') : 'none'}"
  end
end

if $PROGRAM_NAME == __FILE__
  case ARGV[0]
  when '--self-test'
    abort 'metadata.json missing' unless File.file?(AppStoreRelease::METADATA_PATH)
    m = AppStoreRelease.metadata
    %w[version releaseType locales].each { |k| abort "metadata.json missing #{k}" unless m.key?(k) }
    puts 'asc_app_store_release self-test passed'
  when 'inspect'
    AppStoreRelease.inspect_state
  else
    abort "usage: #{$PROGRAM_NAME} inspect|prepare|screenshots <dir>|submit|--self-test"
  end
end
