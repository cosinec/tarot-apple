#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Standalone CI & XcodeGen regression test suite for TarotApple (星璃塔罗).
# Uses only the Ruby standard library so it runs on stock Ubuntu and macOS runners.

require 'yaml'
require_relative 'select_testflight_build_number'

ROOT = File.expand_path('..', __dir__)
$assertions = 0

def assert(condition, message)
  raise "ASSERTION FAILED: #{message}" unless condition

  $assertions += 1
end

# 1. Verify ASC build-number pagination across relative and absolute links
pages = {
  '/v1/builds?filter[app]=APP1&fields[builds]=version&limit=200' => {
    'data' => [{ 'attributes' => { 'version' => '12' } }, { 'attributes' => { 'version' => 'not-a-number' } }],
    'links' => { 'next' => 'https://api.appstoreconnect.apple.com/v1/builds?cursor=page2' }
  },
  'https://api.appstoreconnect.apple.com/v1/builds?cursor=page2' => {
    'data' => [{ 'attributes' => { 'version' => '47' } }, { 'attributes' => { 'version' => '9' } }],
    'links' => {}
  }
}
max_num = maximum_build_number('APP1', 'unused-jwt', fetcher: ->(u) { pages.fetch(u) })
assert(max_num == 47, "Expected paginated maximum_build_number=47, got #{max_num}")

# 2. Verify project.yml, Config.defaults.xcconfig, and Info.plist invariants
project_yml = YAML.load_file(File.join(ROOT, 'project.yml'))
assert(project_yml.dig('configFiles', 'Debug') == 'Config.defaults.xcconfig', 'project.yml Debug must wire Config.defaults.xcconfig')
assert(project_yml.dig('configFiles', 'Release') == 'Config.defaults.xcconfig', 'project.yml Release must wire Config.defaults.xcconfig')

xcconfig = File.read(File.join(ROOT, 'Config.defaults.xcconfig'))
assert(xcconfig.include?('#include? "Config.xcconfig"'), 'Config.defaults.xcconfig must optionally include Config.xcconfig')
assert(xcconfig.include?('TAROT_AI_CHAT_ENABLED = NO'), 'Config.defaults.xcconfig must default TAROT_AI_CHAT_ENABLED = NO')
assert(xcconfig.include?('TAROT_MEMBERSHIP_ENABLED = NO'), 'Config.defaults.xcconfig must default TAROT_MEMBERSHIP_ENABLED = NO')

ios_plist = File.read(File.join(ROOT, 'Apps/iOS/Info.plist'))
%w[
  NSFaceIDUsageDescription
  TarotICloudKVSEnabled
  TarotAPNsEnabled
  TarotAIChatEnabled
  TarotMembershipEnabled
].each do |key|
  assert(ios_plist.include?("<key>#{key}</key>"), "Apps/iOS/Info.plist missing #{key}")
end
assert(ios_plist.include?('$(TeamIdentifierPrefix)$(TAROT_BUNDLE_ID)'), 'Apps/iOS/Info.plist must bind ubiquity KVS store ID to $(TeamIdentifierPrefix)$(TAROT_BUNDLE_ID)')

# 3. Workflow invariants across .github/workflows/*.yml
workflow_files = Dir.glob(File.join(ROOT, '.github/workflows/*.yml')).sort
assert(workflow_files.size >= 5, 'Expected at least 5 GitHub Actions workflows')

workflow_files.each do |wf_path|
  wf = YAML.load_file(wf_path)
  name = File.basename(wf_path)

  check_env_map = lambda do |env_hash, scope|
    next unless env_hash.is_a?(Hash)

    env_hash.each_key do |k|
      key_s = k.to_s
      assert(!key_s.start_with?('GITHUB_', 'RUNNER_'), "#{name} (#{scope}) must not override reserved #{key_s}")
    end
  end

  check_env_map.call(wf['env'], 'top-level')
  (wf['jobs'] || {}).each do |job_id, job_cfg|
    next unless job_cfg.is_a?(Hash)

    check_env_map.call(job_cfg['env'], "job:#{job_id}")
    Array(job_cfg['steps']).each_with_index do |step, idx|
      check_env_map.call(step['env'], "job:#{job_id}:step#{idx}") if step.is_a?(Hash)
    end
  end
end

macos_rel_raw = File.read(File.join(ROOT, '.github/workflows/macos-release.yml'))
pick_runner_raw = File.read(File.join(ROOT, 'ci/pick_runner.sh'))
assert(pick_runner_raw.include?('TAROT_HOSTED_RUNNER:-xcode-27'), 'ci/pick_runner.sh must default hosted fallback to the GA xcode-27 image (iOS 27 SDK, ITMS-90725)')
macos_rel_yml = YAML.load_file(File.join(ROOT, '.github/workflows/macos-release.yml'))
macos_triggers = macos_rel_yml[true] || macos_rel_yml['on']
assert(!macos_rel_raw.include?('upload_testflight'), 'macos-release.yml must not reference iOS upload_testflight')
assert(macos_triggers['workflow_run'].nil?, 'macos-release.yml must not auto-trigger on main workflow_run (iOS-first pipeline)')
assert(Array(macos_triggers.dig('push', 'tags')) == ['macos-v*'], 'macos-release.yml must only trigger on explicit macos-v* tags or workflow_dispatch')
macos_rel_runner_jobs = (macos_rel_yml['jobs'] || {}).values.count { |j| j.is_a?(Hash) && j['runs-on'].to_s.include?('pick-runner') }
assert(macos_rel_runner_jobs == 1, "macos-release.yml must allocate exactly 1 macOS VM job (got #{macos_rel_runner_jobs})")
ios_ci_yml = YAML.load_file(File.join(ROOT, '.github/workflows/ios-ci.yml'))
ios_ci_runner_jobs = (ios_ci_yml['jobs'] || {}).values.count { |j| j.is_a?(Hash) && j['runs-on'].to_s.include?('pick-runner') }
assert(ios_ci_runner_jobs <= 2, "ios_ci.yml must allocate <= 2 concurrent macOS VM jobs to avoid hosted arm64 starvation (got #{ios_ci_runner_jobs})")

tf_raw = File.read(File.join(ROOT, '.github/workflows/ios-testflight.yml'))
tf_yml = YAML.load_file(File.join(ROOT, '.github/workflows/ios-testflight.yml'))
triggers = tf_yml[true] || tf_yml['on']
assert(triggers.is_a?(Hash), 'ios-testflight.yml triggers must be a mapping')
assert(triggers.dig('workflow_run', 'workflows') == ['iOS CI'], 'ios-testflight.yml must trigger after iOS CI workflow_run')
assert(triggers.dig('workflow_run', 'branches') == ['main'], 'ios-testflight.yml workflow_run must target main')
assert(triggers.dig('push', 'branches').nil?, 'ios-testflight.yml must not trigger directly on push.branches')
assert(Array(triggers.dig('push', 'tags')).include?('v*'), 'ios-testflight.yml must trigger on v* tags')
assert(Array(triggers.dig('push', 'tags')).include?('ios-v*'), 'ios-testflight.yml must trigger on ios-v* tags')
assert(triggers.key?('workflow_dispatch'), 'ios-testflight.yml must support workflow_dispatch')
assert(tf_yml.dig('jobs', 'batch', 'environment') == 'ios-testflight', 'ios-testflight.yml batch job must bind ios-testflight environment')
assert(tf_yml.dig('jobs', 'testflight', 'environment') == 'ios-testflight', 'ios-testflight.yml testflight job must bind ios-testflight environment')
assert(tf_raw.include?('vars.APPLE_TEAM_ID'), 'ios-testflight.yml must read APPLE_TEAM_ID from ios-testflight environment variables')
assert(tf_raw.include?('PRESERVE_DEV_CERT_ID'), 'ios-testflight.yml must preserve shared team reusable dev cert ID')
assert(tf_raw.include?('PRESERVE_DEV_CERT_SERIAL'), 'ios-testflight.yml must preserve shared team reusable dev cert serial')
assert(tf_raw.include?('REQUIRE_REUSABLE_DEV_CERT'), 'ios-testflight.yml must honor REQUIRE_REUSABLE_DEV_CERT guard')
assert(tf_raw.include?('ios-testflight-noop-'), 'ios-testflight.yml must isolate cancelled workflow_run concurrency groups')
assert(tf_raw.include?('github.event.workflow_run.head_sha'), 'ios-testflight.yml Checkout must resolve workflow_run.head_sha')
assert(tf_raw.include?("github.event_name != 'workflow_run'"), 'ios-testflight.yml must skip redundant simulator smoke on workflow_run')

prov_path = File.join(ROOT, '.github/workflows/provision-dev-cert.yml')
prov_raw = File.read(prov_path)
prov_yml = YAML.load_file(prov_path)
prov_job = prov_yml.dig('jobs', 'provision')
assert(prov_job.is_a?(Hash), 'provision-dev-cert.yml must define jobs.provision')
assert(prov_job['environment'] == 'ios-testflight', 'provision-dev-cert.yml must bind ios-testflight environment')
assert(prov_job['env'].nil?, 'provision-dev-cert.yml job must not expose job-level env secrets')
assert(prov_job['if'].to_s.include?("refs/heads/main"), 'provision-dev-cert.yml must enforce refs/heads/main guard')

Array(prov_job['steps']).each do |step|
  if step['uses']
    assert(step['uses'].match?(/\A[^@]+@[0-9a-f]{40}\z/), "provision-dev-cert.yml uses must pin 40-char SHA: #{step['uses']}")
  end
  env_keys = (step['env'] || {}).keys.map(&:to_s)
  if env_keys.include?('APP_STORE_CONNECT_PRIVATE_KEY') || (step['env'] || {}).values.any? { |v| v.to_s.include?('APP_STORE_CONNECT_PRIVATE_KEY') }
    assert(step['name'] == 'Mint the certificate', "APP_STORE_CONNECT_PRIVATE_KEY may only appear on 'Mint the certificate' step (found on #{step['name']})")
  end
end
assert(prov_raw.scan(/secrets\.APP_STORE_CONNECT_PRIVATE_KEY\b/).size == 1, 'secrets.APP_STORE_CONNECT_PRIVATE_KEY must be referenced exactly once in provision-dev-cert.yml')

puts "ci/audit_regression_test.rb passed (#{$assertions} assertions)."
