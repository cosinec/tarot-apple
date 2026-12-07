#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Exercises the real XcodeGen graph across the release-safe default (with dormant AI & Membership disabled)
# and every capability / dormant-feature flag combination.
require 'open3'
require 'json'

root = File.expand_path('..', __dir__)
Dir.chdir(root)
flags = %w[TAROT_APP_GROUP_ENABLED TAROT_ICLOUD_KVS TAROT_APNS TAROT_AI_CHAT]
checks = 0

begin
  [false, true].repeated_permutation(flags.length) do |app_group, icloud, apns, ai_chat|
    env = flags.zip([app_group, icloud, apns, ai_chat].map { |enabled| enabled ? 'YES' : '' }).to_h
    output, status = Open3.capture2e(env, 'ruby', 'ci/generate_project.rb')
    raise output unless status.success?

    pbx_json, pbx_status = Open3.capture2e('plutil', '-convert', 'json', '-o', '-', 'TarotApple.xcodeproj/project.pbxproj')
    raise pbx_json unless pbx_status.success?
    pbx_objects = JSON.parse(pbx_json).fetch('objects')

    target_settings_for = lambda do |target_name|
      target_obj = pbx_objects.values.find { |o| o['isa'] == 'PBXNativeTarget' && o['name'] == target_name }
      return nil unless target_obj

      config_list = pbx_objects.fetch(target_obj.fetch('buildConfigurationList'))
      config_list.fetch('buildConfigurations').map { |cid| pbx_objects.fetch(cid).fetch('buildSettings') }
    end

    json, status = Open3.capture2e('plutil', '-convert', 'json', '-o', '-', 'Apps/iOS/TarotApple.generated.entitlements')
    raise json unless status.success?
    entitlements = JSON.parse(json)

    {
      'com.apple.security.application-groups' => app_group,
      'com.apple.developer.ubiquity-kvstore-identifier' => icloud,
      'aps-environment' => apns
    }.each do |key, expected|
      raise "Incorrect capability #{key} for #{env}" unless entitlements.key?(key) == expected
      checks += 1
    end

    if icloud
      raise "Incorrect iCloud KVS identifier entitlement for #{env}" unless entitlements['com.apple.developer.ubiquity-kvstore-identifier'] == '$(TeamIdentifierPrefix)$(TAROT_BUNDLE_ID)'
      checks += 1
    end

    app_configs = target_settings_for.call('TarotApple')
    raise "Missing TarotApple target configs for #{env}" unless app_configs && !app_configs.empty?
    app_configs.each do |as|
      raise "Mismatched TarotApple PRODUCT_BUNDLE_IDENTIFIER for #{env}" unless as['PRODUCT_BUNDLE_IDENTIFIER'] == '$(TAROT_BUNDLE_ID)'
      raise "Missing TAROT_ICLOUD_KVS_ENABLED for #{env}" unless as['TAROT_ICLOUD_KVS_ENABLED'] == (icloud ? 'YES' : 'NO')
      raise "Missing TAROT_APNS_ENABLED for #{env}" unless as['TAROT_APNS_ENABLED'] == (apns ? 'YES' : 'NO')
      raise "Missing TAROT_AI_CHAT_ENABLED for #{env}" unless as['TAROT_AI_CHAT_ENABLED'] == (ai_chat ? 'YES' : 'NO')
      expected_app_group = app_group ? '$(TAROT_APP_GROUP)' : ''
      raise "Incorrect TarotApple TAROT_SHARED_APP_GROUP for #{env}" unless as['TAROT_SHARED_APP_GROUP'].to_s == expected_app_group
    end
    checks += 5

    raise 'macOS sandbox lost during project generation' unless File.read('Apps/macOS/TarotAppleMac.entitlements').include?('com.apple.security.app-sandbox')
    checks += 1
  end
ensure
  system('ruby', 'ci/generate_project.rb') || abort('Failed to restore project graph')
end

puts "System capability graph: #{checks} assertions passed (16 combinations)"
