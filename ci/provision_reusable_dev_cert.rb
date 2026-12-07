#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Mints a single reusable Apple `DEVELOPMENT` signing certificate via App Store Connect
# and exports a macOS `security import`-compatible PKCS#12 bundle outside the repository root.

require 'base64'
require 'json'
require 'net/http'
require 'open3'
require 'openssl'
require 'pathname'
require 'securerandom'
require 'tmpdir'
require 'uri'
require_relative 'asc_jwt'

class ReusableDevCertProvisioner
  REPO_ROOT = File.realpath(File.expand_path('..', __dir__))

  def self.validate_out_p12_path!(out_path, repo_root: REPO_ROOT)
    expanded = File.expand_path(out_path.to_s)
    parent = File.dirname(expanded)
    real_parent = File.exist?(parent) ? File.realpath(parent) : parent
    candidate = File.join(real_parent, File.basename(expanded))
    root_prefix = repo_root.end_with?('/') ? repo_root : "#{repo_root}/"
    if candidate == repo_root || candidate.start_with?(root_prefix)
      raise ArgumentError, "Refusing to write PKCS#12 inside repository root (#{repo_root}): #{out_path}"
    end

    candidate
  end

  def self.export_legacy_p12!(key_pem_path:, cert_pem_path:, out_p12_path:, password:, friendly_name: 'TarotApple CI Reusable Dev Cert')
    attempts = [
      ['openssl', 'pkcs12', '-export', '-legacy', '-inkey', key_pem_path, '-in', cert_pem_path, '-name', friendly_name, '-out', out_p12_path, '-passout', 'stdin'],
      ['openssl', 'pkcs12', '-export', '-certpbe', 'PBE-SHA1-3DES', '-keypbe', 'PBE-SHA1-3DES', '-macalg', 'sha1', '-inkey', key_pem_path, '-in', cert_pem_path, '-name', friendly_name, '-out', out_p12_path, '-passout', 'stdin']
    ]
    last_err = nil
    attempts.each do |cmd|
      out, err, status = Open3.capture3(*cmd, stdin_data: "#{password}\n")
      return out_p12_path if status.success? && File.file?(out_p12_path) && File.size(out_p12_path).positive?

      last_err = "#{out}\n#{err}".strip
    end
    raise "Failed to export macOS-compatible PKCS#12: #{last_err}"
  end

  def self.run_self_test!
    rejected = false
    begin
      validate_out_p12_path!(File.join(REPO_ROOT, 'leaked.p12'))
    rescue ArgumentError
      rejected = true
    end
    raise 'Expected repo-interior .p12 output path to be rejected' unless rejected

    Dir.mktmpdir('tarot-dev-cert-test-') do |dir|
      safe_out = validate_out_p12_path!(File.join(dir, 'reusable.p12'))
      rsa = OpenSSL::PKey::RSA.new(2048)
      name = OpenSSL::X509::Name.parse('/CN=TarotApple CI Reusable Dev Cert/O=Aether Tarot')
      cert = OpenSSL::X509::Certificate.new
      cert.version = 2
      cert.serial = 42
      cert.subject = name
      cert.issuer = name
      cert.public_key = rsa.public_key
      cert.not_before = Time.now - 60
      cert.not_after = Time.now + 3600
      cert.sign(rsa, OpenSSL::Digest::SHA256.new)

      key_path = File.join(dir, 'key.pem')
      cert_path = File.join(dir, 'cert.pem')
      File.write(key_path, rsa.to_pem)
      File.write(cert_path, cert.to_pem)
      password = SecureRandom.hex(16)

      export_legacy_p12!(
        key_pem_path: key_path,
        cert_pem_path: cert_path,
        out_p12_path: safe_out,
        password: password
      )

      info_out, info_err, status = Open3.capture3(
        'openssl', 'pkcs12', '-in', safe_out, '-nokeys', '-passin', 'stdin',
        stdin_data: "#{password}\n"
      )
      unless status.success? && info_out.include?('BEGIN CERTIFICATE')
        # Retry inspection with -legacy on OpenSSL 3
        info_out, info_err, status = Open3.capture3(
          'openssl', 'pkcs12', '-legacy', '-in', safe_out, '-nokeys', '-passin', 'stdin',
          stdin_data: "#{password}\n"
        )
      end
      raise "PKCS#12 round-trip verification failed: #{info_err}" unless status.success? && info_out.include?('BEGIN CERTIFICATE')
    end
    puts 'ci/provision_reusable_dev_cert.rb self-test passed.'
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.include?('--self-test')
    ReusableDevCertProvisioner.run_self_test!
    exit 0
  end

  out_arg_idx = ARGV.index('--out-p12')
  out_p12 = if out_arg_idx && ARGV[out_arg_idx + 1]
              ReusableDevCertProvisioner.validate_out_p12_path!(ARGV[out_arg_idx + 1])
            else
              ReusableDevCertProvisioner.validate_out_p12_path!(File.join(Dir.tmpdir, "tarot-reusable-dev-#{Process.pid}.p12"))
            end
  upload_gh_repo = begin
    idx = ARGV.index('--upload-github-secrets')
    idx ? ARGV[idx + 1] : nil
  end

  password = ENV['APPLE_DEV_CERT_PASSWORD'].to_s.strip
  password = SecureRandom.urlsafe_base64(24) if password.empty?

  jwt = AppStoreConnectJWT.generate(
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    key_path: ENV.fetch('APP_STORE_CONNECT_KEY_PATH')
  )

  Dir.mktmpdir('tarot-mint-cert-') do |dir|
    rsa = OpenSSL::PKey::RSA.new(2048)
    csr = OpenSSL::X509::Request.new
    csr.version = 0
    csr.subject = OpenSSL::X509::Name.parse('/CN=TarotApple CI Reusable Dev Cert/O=TarotApple')
    csr.public_key = rsa.public_key
    csr.sign(rsa, OpenSSL::Digest::SHA256.new)
    csr_der_b64 = Base64.strict_encode64(csr.to_der)

    uri = URI('https://api.appstoreconnect.apple.com/v1/certificates')
    req = Net::HTTP::Post.new(uri)
    req['Authorization'] = "Bearer #{jwt}"
    req['Content-Type'] = 'application/json'
    req['Accept'] = 'application/json'
    req.body = JSON.generate({
      data: {
        type: 'certificates',
        attributes: {
          certificateType: 'DEVELOPMENT',
          csrContent: csr_der_b64
        }
      }
    })
    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 30) { |h| h.request(req) }
    abort "ASC certificate creation failed (#{res.code}): #{res.body}" unless res.is_a?(Net::HTTPSuccess)

    payload = JSON.parse(res.body)
    cert_id = payload.dig('data', 'id')
    serial = payload.dig('data', 'attributes', 'serialNumber')
    cert_der = Base64.decode64(payload.dig('data', 'attributes', 'certificateContent').to_s)
    x509 = OpenSSL::X509::Certificate.new(cert_der)

    key_pem = File.join(dir, 'dev_key.pem')
    cert_pem = File.join(dir, 'dev_cert.pem')
    File.write(key_pem, rsa.to_pem)
    File.chmod(0o600, key_pem)
    File.write(cert_pem, x509.to_pem)

    ReusableDevCertProvisioner.export_legacy_p12!(
      key_pem_path: key_pem,
      cert_pem_path: cert_pem,
      out_p12_path: out_p12,
      password: password
    )
    File.chmod(0o600, out_p12)

    puts "Minted reusable DEVELOPMENT certificate id=#{cert_id} serial=#{serial} -> #{out_p12}"
    if ENV['GITHUB_ENV'] && !ENV['GITHUB_ENV'].empty?
      File.open(ENV['GITHUB_ENV'], 'a') do |f|
        f.puts "MINTED_CERT_ID=#{cert_id}"
        f.puts "MINTED_CERT_SERIAL=#{serial}"
        f.puts "MINTED_P12_PATH=#{out_p12}"
      end
    end

    if upload_gh_repo && !upload_gh_repo.empty?
      b64 = Base64.strict_encode64(File.binread(out_p12))
      secret_env = ENV['TARGET_SECRET_ENV'].to_s.strip
      env_args = secret_env.empty? ? [] : ['--env', secret_env]
      _, err1, st1 = Open3.capture3('gh', 'secret', 'set', 'APPLE_DEV_CERT_P12_BASE64', '--repo', upload_gh_repo, *env_args, stdin_data: b64)
      abort "Failed setting APPLE_DEV_CERT_P12_BASE64: #{err1}" unless st1.success?
      _, err2, st2 = Open3.capture3('gh', 'secret', 'set', 'APPLE_DEV_CERT_PASSWORD', '--repo', upload_gh_repo, *env_args, stdin_data: password)
      abort "Failed setting APPLE_DEV_CERT_PASSWORD: #{err2}" unless st2.success?
      puts "Uploaded APPLE_DEV_CERT_P12_BASE64 & APPLE_DEV_CERT_PASSWORD to #{upload_gh_repo}#{secret_env.empty? ? '' : " (env=#{secret_env})"}."
    end
  end
end
