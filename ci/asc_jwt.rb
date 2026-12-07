#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Shared App Store Connect ES256 JWT helper used across TarotApple CI scripts.
# Avoids external Ruby gems so it runs cleanly on stock macOS and Ubuntu runners.

require 'base64'
require 'json'
require 'openssl'

module AppStoreConnectJWT
  module_function

  def base64url(bytes)
    Base64.urlsafe_encode64(bytes, padding: false)
  end

  def der_to_raw_ecdsa(der_sig, coordinate_bytes = 32)
    asn1 = OpenSSL::ASN1.decode(der_sig)
    unless asn1.is_a?(OpenSSL::ASN1::Sequence) && asn1.value.size == 2
      raise ArgumentError, 'Invalid ASN.1 ECDSA signature'
    end

    asn1.value.map do |int_node|
      hex = int_node.value.to_s(16)
      hex = "0#{hex}" if hex.length.odd?
      raw = [hex].pack('H*')
      raw = raw.byteslice(-coordinate_bytes, coordinate_bytes) if raw.bytesize > coordinate_bytes
      raw.rjust(coordinate_bytes, "\x00")
    end.join
  end

  def generate(issuer_id:, key_id:, key_path:, now: Time.now.to_i, ttl: 900)
    raise ArgumentError, 'issuer_id required' if issuer_id.to_s.strip.empty?
    raise ArgumentError, 'key_id required' if key_id.to_s.strip.empty?
    raise ArgumentError, "key_path missing: #{key_path}" unless File.file?(key_path.to_s)

    ec_key = OpenSSL::PKey.read(File.read(key_path))
    header = { alg: 'ES256', kid: key_id, typ: 'JWT' }
    payload = {
      iss: issuer_id,
      iat: now - 30,
      exp: now + ttl,
      aud: 'appstoreconnect-v1'
    }

    signing_input = "#{base64url(JSON.generate(header))}.#{base64url(JSON.generate(payload))}"
    der_sig = ec_key.dsa_sign_asn1(OpenSSL::Digest::SHA256.digest(signing_input))
    raw_sig = der_to_raw_ecdsa(der_sig, 32)
    "#{signing_input}.#{base64url(raw_sig)}"
  end

  def run_self_test!
    require 'tmpdir'
    Dir.mktmpdir('tarot-asc-jwt-') do |dir|
      ec = OpenSSL::PKey::EC.generate('prime256v1')
      key_file = File.join(dir, 'AuthKey_TEST1234.p8')
      File.write(key_file, ec.to_pem)

      token = generate(
        issuer_id: '00000000-0000-0000-0000-000000000000',
        key_id: 'TEST1234',
        key_path: key_file,
        now: 1_800_000_000,
        ttl: 600
      )
      parts = token.split('.')
      raise 'Expected 3 JWT segments' unless parts.size == 3

      header = JSON.parse(Base64.urlsafe_decode64(parts[0]))
      payload = JSON.parse(Base64.urlsafe_decode64(parts[1]))
      raw_sig = Base64.urlsafe_decode64(parts[2])
      raise 'Unexpected JWT header' unless header['alg'] == 'ES256' && header['kid'] == 'TEST1234'
      raise 'Unexpected JWT aud' unless payload['aud'] == 'appstoreconnect-v1'
      raise 'Expected 64-byte raw ES256 signature' unless raw_sig.bytesize == 64

      r = OpenSSL::BN.new(raw_sig.byteslice(0, 32), 2)
      s = OpenSSL::BN.new(raw_sig.byteslice(32, 32), 2)
      der = OpenSSL::ASN1::Sequence.new([OpenSSL::ASN1::Integer.new(r), OpenSSL::ASN1::Integer.new(s)]).to_der
      digest = OpenSSL::Digest::SHA256.digest("#{parts[0]}.#{parts[1]}")
      raise 'ECDSA round-trip verification failed' unless ec.dsa_verify_asn1(digest, der)
    end
    puts 'ci/asc_jwt.rb self-test passed.'
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.include?('--self-test')
    AppStoreConnectJWT.run_self_test!
  else
    token = AppStoreConnectJWT.generate(
      issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
      key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
      key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
    )
    puts token
  end
end
