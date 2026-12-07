#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Revokes orphaned Xcode automatic-signing DEVELOPMENT certificates ("Created via API")
# when ephemeral signing is used. Short-circuits immediately with exit 0 whenever a fixed
# reusable development certificate (`APPLE_DEV_CERT_P12_BASE64` or `USING_FIXED_DEV_CERT=true`)
# is active so shared team certificates are never touched.

require 'json'
require 'net/http'
require 'uri'
require_relative 'asc_jwt'

module EphemeralDevCertCleaner
  DEV_TYPES = %w[DEVELOPMENT IOS_DEVELOPMENT].freeze

  module_function

  def should_short_circuit?(env)
    !env['APPLE_DEV_CERT_P12_BASE64'].to_s.strip.empty? || env['USING_FIXED_DEV_CERT'].to_s == 'true'
  end

  def normalize_serial(serial)
    serial.to_s.strip.upcase.sub(/\A0+/, '')
  end

  def candidates_to_revoke(cert_rows, preserve_id: nil, preserve_serial: nil)
    norm_preserve_serial = normalize_serial(preserve_serial)
    Array(cert_rows).select do |row|
      id = row['id'].to_s
      attrs = row['attributes'] || {}
      cert_type = attrs['certificateType'].to_s
      display_name = attrs['displayName'].to_s
      name = attrs['name'].to_s
      serial = normalize_serial(attrs['serialNumber'])

      next false unless DEV_TYPES.include?(cert_type)
      next false unless display_name.match?(/created via api/i) || name.match?(/created via api/i)
      next false if !preserve_id.to_s.strip.empty? && id == preserve_id.to_s.strip
      next false if !norm_preserve_serial.empty? && !serial.empty? && serial == norm_preserve_serial

      true
    end
  end

  def run_self_test!
    raise 'Must short-circuit when fixed p12 present' unless should_short_circuit?({ 'APPLE_DEV_CERT_P12_BASE64' => 'abc' })
    raise 'Must short-circuit when USING_FIXED_DEV_CERT=true' unless should_short_circuit?({ 'USING_FIXED_DEV_CERT' => 'true' })
    raise 'Must not short-circuit when empty' if should_short_circuit?({})

    rows = [
      { 'id' => 'keep-dist', 'attributes' => { 'certificateType' => 'DISTRIBUTION', 'displayName' => 'Created via API', 'serialNumber' => '01AA' } },
      { 'id' => 'keep-named', 'attributes' => { 'certificateType' => 'DEVELOPMENT', 'displayName' => 'TarotApple CI Reusable Dev Cert', 'serialNumber' => '02BB' } },
      { 'id' => 'keep-serial', 'attributes' => { 'certificateType' => 'DEVELOPMENT', 'displayName' => 'Created via API', 'serialNumber' => '0033CC' } },
      { 'id' => 'keep-id', 'attributes' => { 'certificateType' => 'IOS_DEVELOPMENT', 'displayName' => 'Created via API', 'serialNumber' => '44DD' } },
      { 'id' => 'revoke-me', 'attributes' => { 'certificateType' => 'DEVELOPMENT', 'displayName' => 'Created via API', 'serialNumber' => '55EE' } }
    ]
    doomed = candidates_to_revoke(rows, preserve_id: 'keep-id', preserve_serial: '33cc')
    raise "Expected only revoke-me, got #{doomed.map { |r| r['id'] }}" unless doomed.map { |r| r['id'] } == ['revoke-me']

    puts 'ci/cleanup_ephemeral_dev_certs.rb self-test passed.'
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.include?('--self-test')
    EphemeralDevCertCleaner.run_self_test!
    exit 0
  end

  if EphemeralDevCertCleaner.should_short_circuit?(ENV)
    puts 'Fixed reusable development certificate is active; skipping ephemeral certificate cleanup.'
    exit 0
  end

  dry_run = ARGV.include?('--dry-run')
  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )

  uri = URI('https://api.appstoreconnect.apple.com/v1/certificates?filter[certificateType]=DEVELOPMENT,IOS_DEVELOPMENT&limit=200')
  req = Net::HTTP::Get.new(uri)
  req['Authorization'] = "Bearer #{jwt}"
  req['Accept'] = 'application/json'
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) { |h| h.request(req) }
  abort "ASC certificates list failed (#{res.code})" unless res.is_a?(Net::HTTPSuccess)

  doomed = EphemeralDevCertCleaner.candidates_to_revoke(
    JSON.parse(res.body)['data'],
    preserve_id: ENV['PRESERVE_DEV_CERT_ID'],
    preserve_serial: ENV['PRESERVE_DEV_CERT_SERIAL']
  )

  if doomed.empty?
    puts 'No ephemeral API development certificates to clean up.'
    exit 0
  end

  doomed.each do |cert|
    cid = cert.fetch('id')
    serial = cert.dig('attributes', 'serialNumber')
    if dry_run
      puts "[dry-run] Would revoke ephemeral dev cert id=#{cid} serial=#{serial}"
      next
    end
    del_uri = URI("https://api.appstoreconnect.apple.com/v1/certificates/#{URI.encode_www_form_component(cid)}")
    del_req = Net::HTTP::Delete.new(del_uri)
    del_req['Authorization'] = "Bearer #{jwt}"
    del_res = Net::HTTP.start(del_uri.host, del_uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) { |h| h.request(del_req) }
    if del_res.code.to_i == 204 || del_res.code.to_i == 404
      puts "Revoked ephemeral dev cert id=#{cid} serial=#{serial}"
    else
      warn "Failed revoking cert id=#{cid} (#{del_res.code}): #{del_res.body.to_s[0, 200]}"
    end
  end
end
