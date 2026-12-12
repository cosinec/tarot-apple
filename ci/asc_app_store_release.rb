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

  # ---------------------------------------------------------------- prepare

  def log(msg)
    puts "• #{msg}"
  end

  def upsert_localization(list_path, create_type, parent_rel, parent_type, parent_id, locale, attrs)
    attrs = attrs.compact
    existing = get_all(list_path).find { |l| l.dig('attributes', 'locale') == locale }
    if existing
      api(:patch, "/v1/#{create_type}/#{existing['id']}", { data: { type: create_type, id: existing['id'], attributes: attrs } }) unless attrs.empty?
      existing['id']
    else
      api(:post, "/v1/#{create_type}", {
            data: {
              type: create_type,
              attributes: attrs.merge(locale: locale),
              relationships: { parent_rel => { data: { type: parent_type, id: parent_id } } }
            }
          }).dig('data', 'id')
    end
  end

  def prepare
    m = metadata
    a = app
    info = editable_app_info
    version = ios_version(create: true)
    log "appInfo #{info['id']}, version #{version['id']} (#{version.dig('attributes', 'versionString')})"

    m.fetch('locales').each do |locale, loc|
      upsert_localization("/v1/appInfos/#{info['id']}/appInfoLocalizations", 'appInfoLocalizations', :appInfo, 'appInfos', info['id'], locale,
                          { name: loc['name'], subtitle: loc['subtitle'], privacyPolicyUrl: loc['privacyPolicyUrl'] })
      upsert_localization("/v1/appStoreVersions/#{version['id']}/appStoreVersionLocalizations", 'appStoreVersionLocalizations', :appStoreVersion,
                          'appStoreVersions', version['id'], locale,
                          { description: loc['description'], keywords: loc['keywords'], promotionalText: loc['promotionalText'],
                            supportUrl: loc['supportUrl'], marketingUrl: loc['marketingUrl'] })
      log "localization #{locale} applied"
    end

    app_attrs = { contentRightsDeclaration: m['contentRightsDeclaration'], primaryLocale: m['primaryLocale'] }.compact
    api(:patch, "/v1/apps/#{a['id']}", { data: { type: 'apps', id: a['id'], attributes: app_attrs } })
    log "app attributes #{app_attrs}"

    Array(m['removeLocales']).each do |locale|
      [["/v1/appInfos/#{info['id']}/appInfoLocalizations", 'appInfoLocalizations'],
       ["/v1/appStoreVersions/#{version['id']}/appStoreVersionLocalizations", 'appStoreVersionLocalizations']].each do |list, type|
        row = get_all(list).find { |l| l.dig('attributes', 'locale') == locale }
        next unless row

        api(:delete, "/v1/#{type}/#{row['id']}")
        log "removed #{type} #{locale}"
      end
    end

    rel = {}
    rel[:primaryCategory] = { data: { type: 'appCategories', id: m['primaryCategory'] } } if m['primaryCategory']
    rel[:secondaryCategory] = { data: { type: 'appCategories', id: m['secondaryCategory'] } } if m['secondaryCategory']
    api(:patch, "/v1/appInfos/#{info['id']}", { data: { type: 'appInfos', id: info['id'], relationships: rel } }) unless rel.empty?
    log "categories #{m['primaryCategory']} / #{m['secondaryCategory']}"

    age = api(:get, "/v1/appInfos/#{info['id']}/ageRatingDeclaration")['data']
    known = age['attributes'].keys
    age_attrs = m.fetch('ageRating').select { |k, _| known.include?(k) }
    api(:patch, "/v1/ageRatingDeclarations/#{age['id']}", { data: { type: 'ageRatingDeclarations', id: age['id'], attributes: age_attrs } })
    log "age rating declaration (#{age_attrs.size} answers)"

    api(:patch, "/v1/appStoreVersions/#{version['id']}", {
          data: { type: 'appStoreVersions', id: version['id'],
                  attributes: { releaseType: m['releaseType'], copyright: m['copyright'] }.compact }
        })
    log "version releaseType=#{m['releaseType']}"

    apply_price(a, m)
    apply_availability(a, m)
  end

  def apply_price(a, m)
    return unless m['price'] == 'FREE'

    base = m.fetch('territories').first
    points = api(:get, "/v1/apps/#{a['id']}/appPricePoints?filter[territory]=#{base}&limit=200")
    free = Array(points['data']).find { |p| p.dig('attributes', 'customerPrice').to_f.zero? }
    raise ApiError, "no free price point for #{base}" unless free

    api(:post, '/v1/appPriceSchedules', {
          data: {
            type: 'appPriceSchedules',
            relationships: {
              app: { data: { type: 'apps', id: a['id'] } },
              baseTerritory: { data: { type: 'territories', id: base } },
              manualPrices: { data: [{ type: 'appPrices', id: '${price0}' }] }
            }
          },
          included: [{
            type: 'appPrices', id: '${price0}',
            attributes: { startDate: nil },
            relationships: { appPricePoint: { data: { type: 'appPricePoints', id: free['id'] } } }
          }]
        })
    log "price FREE (base territory #{base})"
  end

  def apply_availability(a, m)
    wanted = m.fetch('territories')
    existing = api(:get, "/v1/apps/#{a['id']}/appAvailabilityV2", allow: [404])
    if existing
      avail_id = existing.dig('data', 'id')
      rows = get_all("/v2/appAvailabilities/#{avail_id}/territoryAvailabilities?include=territory&limit=200")
      rows.each do |row|
        territory = row.dig('relationships', 'territory', 'data', 'id')
        should = wanted.include?(territory)
        next if row.dig('attributes', 'available') == should

        api(:patch, "/v1/territoryAvailabilities/#{row['id']}",
            { data: { type: 'territoryAvailabilities', id: row['id'], attributes: { available: should } } })
      end
      log "availability updated: #{wanted.join(',')} only"
      return
    end

    # Every territory must be listed explicitly; only the wanted ones are available.
    all_territories = get_all('/v1/territories?limit=200').map { |t| t['id'] }
    included = all_territories.each_with_index.map do |t, i|
      { type: 'territoryAvailabilities', id: "${ta#{i}}", attributes: { available: wanted.include?(t) },
        relationships: { territory: { data: { type: 'territories', id: t } } } }
    end
    api(:post, '/v2/appAvailabilities', {
          data: {
            type: 'appAvailabilities',
            attributes: { availableInNewTerritories: false },
            relationships: {
              app: { data: { type: 'apps', id: a['id'] } },
              territoryAvailabilities: { data: included.map { |t| { type: t[:type], id: t[:id] } } }
            }
          },
          included: included
        })
    log "availability created: #{wanted.join(',')} only"
  end

  # ---------------------------------------------------------------- screenshots

  # <dir>/<SCREENSHOT_DISPLAY_TYPE>/NN-name.png, uploaded in file-name order to every metadata locale.
  def upload_screenshots(dir)
    version = ios_version || raise(ApiError, 'run prepare first')
    groups = Dir.children(dir).select { |d| d.start_with?('APP_') && File.directory?(File.join(dir, d)) }.sort
    raise ApiError, "no screenshot folders in #{dir}" if groups.empty?

    get_all("/v1/appStoreVersions/#{version['id']}/appStoreVersionLocalizations").each do |loc|
      next unless metadata.fetch('locales').key?(loc.dig('attributes', 'locale'))

      sets = get_all("/v1/appStoreVersionLocalizations/#{loc['id']}/appScreenshotSets")
      groups.each do |display_type|
        files = Dir.glob(File.join(dir, display_type, '*.png')).sort.first(10)
        next if files.empty?

        set = sets.find { |s| s.dig('attributes', 'screenshotDisplayType') == display_type }
        set_id = set ? set['id'] : api(:post, '/v1/appScreenshotSets', {
          data: { type: 'appScreenshotSets', attributes: { screenshotDisplayType: display_type },
                  relationships: { appStoreVersionLocalization: { data: { type: 'appStoreVersionLocalizations', id: loc['id'] } } } }
        }).dig('data', 'id')
        get_all("/v1/appScreenshotSets/#{set_id}/appScreenshots").each { |old| api(:delete, "/v1/appScreenshots/#{old['id']}") }
        files.each { |f| upload_one_screenshot(set_id, f) }
        log "#{loc.dig('attributes', 'locale')} #{display_type}: #{files.size} screenshots"
      end
    end
  end

  def upload_one_screenshot(set_id, path)
    bytes = File.binread(path)
    shot = api(:post, '/v1/appScreenshots', {
                 data: { type: 'appScreenshots', attributes: { fileName: File.basename(path), fileSize: bytes.bytesize },
                         relationships: { appScreenshotSet: { data: { type: 'appScreenshotSets', id: set_id } } } }
               })['data']
    Array(shot.dig('attributes', 'uploadOperations')).each do |op|
      uri = URI(op['url'])
      req = Net::HTTP.const_get(op['method'].capitalize).new(uri)
      Array(op['requestHeaders']).each { |h| req[h['name']] = h['value'] }
      req.body = bytes.byteslice(op['offset'], op['length'])
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 120) { |h| h.request(req) }
      raise ApiError, "screenshot upload part failed #{res.code}" unless res.code.to_i.between?(200, 299)
    end
    api(:patch, "/v1/appScreenshots/#{shot['id']}", {
          data: { type: 'appScreenshots', id: shot['id'], attributes: { uploaded: true, sourceFileChecksum: Digest::MD5.hexdigest(bytes) } }
        })
  end

  # ---------------------------------------------------------------- submit

  def review_contact
    first = ENV['REVIEW_CONTACT_FIRST_NAME'].to_s.strip
    last = ENV['REVIEW_CONTACT_LAST_NAME'].to_s.strip
    email = ENV['REVIEW_CONTACT_EMAIL'].to_s.strip
    if first.empty? || email.empty?
      holder = get_all('/v1/users?limit=200').find { |u| Array(u.dig('attributes', 'roles')).include?('ACCOUNT_HOLDER') }
      raise ApiError, 'set REVIEW_CONTACT_FIRST_NAME/LAST_NAME/EMAIL (no account holder visible to this key)' unless holder

      first = holder.dig('attributes', 'firstName') if first.empty?
      last = holder.dig('attributes', 'lastName') if last.empty?
      email = holder.dig('attributes', 'username') if email.empty?
    end
    phone = ENV['REVIEW_CONTACT_PHONE'].to_s.strip
    raise ApiError, 'REVIEW_CONTACT_PHONE secret is required by App Review' if phone.empty?

    { contactFirstName: first, contactLastName: last, contactEmail: email, contactPhone: phone }
  end

  def pick_build(version_string)
    wanted = ENV['BUILD_NUMBER'].to_s.strip
    builds = get_all("/v1/builds?filter[app]=#{app['id']}&filter[preReleaseVersion.version]=#{version_string}&filter[processingState]=VALID&sort=-uploadedDate&limit=50")
    build = wanted.empty? ? builds.first : builds.find { |b| b.dig('attributes', 'version') == wanted }
    raise ApiError, "no VALID build #{wanted} for version #{version_string}" unless build

    build
  end

  def submit
    m = metadata
    version = ios_version || raise(ApiError, 'run prepare first')
    build = pick_build(m.fetch('version'))
    api(:patch, "/v1/appStoreVersions/#{version['id']}/relationships/build", { data: { type: 'builds', id: build['id'] } })
    log "build #{build.dig('attributes', 'version')} attached to #{m['version']}"

    review = m.fetch('review')
    attrs = review_contact.merge(demoAccountRequired: review['demoAccountRequired'], notes: review['notes'])
    detail = api(:get, "/v1/appStoreVersions/#{version['id']}/appStoreReviewDetail", allow: [404])
    if detail && detail['data']
      api(:patch, "/v1/appStoreReviewDetails/#{detail.dig('data', 'id')}",
          { data: { type: 'appStoreReviewDetails', id: detail.dig('data', 'id'), attributes: attrs } })
    else
      api(:post, '/v1/appStoreReviewDetails', {
            data: { type: 'appStoreReviewDetails', attributes: attrs,
                    relationships: { appStoreVersion: { data: { type: 'appStoreVersions', id: version['id'] } } } }
          })
    end
    log 'review details saved'

    open_sub = get_all("/v1/reviewSubmissions?filter[app]=#{app['id']}&filter[platform]=IOS")
               .find { |r| %w[READY_FOR_REVIEW].include?(r.dig('attributes', 'state')) }
    sub_id = open_sub ? open_sub['id'] : api(:post, '/v1/reviewSubmissions', {
      data: { type: 'reviewSubmissions', attributes: { platform: 'IOS' },
              relationships: { app: { data: { type: 'apps', id: app['id'] } } } }
    }).dig('data', 'id')
    items = get_all("/v1/reviewSubmissions/#{sub_id}/items")
    if items.empty?
      api(:post, '/v1/reviewSubmissionItems', {
            data: { type: 'reviewSubmissionItems',
                    relationships: { reviewSubmission: { data: { type: 'reviewSubmissions', id: sub_id } },
                                     appStoreVersion: { data: { type: 'appStoreVersions', id: version['id'] } } } }
          })
    end
    api(:patch, "/v1/reviewSubmissions/#{sub_id}", { data: { type: 'reviewSubmissions', id: sub_id, attributes: { submitted: true } } })
    log "submitted for review (reviewSubmission #{sub_id})"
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
    %w[version releaseType locales review ageRating territories].each { |k| abort "metadata.json missing #{k}" unless m.key?(k) }
    m['locales'].each do |locale, loc|
      { 'name' => 30, 'subtitle' => 30, 'keywords' => 100, 'promotionalText' => 170, 'description' => 4000 }.each do |field, max|
        value = loc[field].to_s
        abort "#{locale}.#{field} is empty" if value.strip.empty?
        abort "#{locale}.#{field} exceeds #{max} characters (#{value.size})" if value.size > max
      end
      %w[privacyPolicyUrl supportUrl].each { |f| abort "#{locale}.#{f} must be https" unless loc[f].to_s.start_with?('https://') }
    end
    puts 'asc_app_store_release self-test passed'
  when 'inspect'
    AppStoreRelease.inspect_state
  when 'prepare'
    AppStoreRelease.prepare
    AppStoreRelease.inspect_state
  when 'screenshots'
    AppStoreRelease.upload_screenshots(ARGV[1] || abort('screenshots needs a directory'))
  when 'submit'
    AppStoreRelease.submit
    AppStoreRelease.inspect_state
  else
    abort "usage: #{$PROGRAM_NAME} inspect|prepare|screenshots <dir>|submit|--self-test"
  end
end
