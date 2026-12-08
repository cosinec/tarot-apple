#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

require 'yaml'
require 'tmpdir'

# Explicit YES only. Unset/NO preserves the clean App-only ad-hoc simulator & initial signing path,
# while dormant AI consultation & Membership customization remain invisible unless explicitly enabled.
flags = {
  'icloud' => ENV['TAROT_ICLOUD_KVS'] == 'YES',
  'apns' => ENV['TAROT_APNS'] == 'YES',
  'apple_signin' => ENV['TAROT_APPLE_SIGNIN'] == 'YES',
  'app_group' => ENV['TAROT_APP_GROUP_ENABLED'] == 'YES',
  'ai_chat' => ENV['TAROT_AI_CHAT'] == 'YES',
  'membership' => ENV['TAROT_MEMBERSHIP'] == 'YES'
}
auth_api_base_url = ENV.fetch('TAROT_AUTH_API_BASE_URL', '').strip

root = File.expand_path('..', __dir__)
properties = {}
properties['com.apple.developer.ubiquity-kvstore-identifier'] = '$(TeamIdentifierPrefix)$(TAROT_BUNDLE_ID)' if flags['icloud']
properties['aps-environment'] = 'production' if flags['apns']
properties['com.apple.developer.applesignin'] = ['Default'] if flags['apple_signin']
if flags['app_group']
  properties['com.apple.security.application-groups'] = ['$(TAROT_APP_GROUP)']
end

spec = YAML.load_file(File.join(root, 'project.yml'))
spec['include'] = [{ 'path' => File.join(root, 'Apps/iOS/default-entitlements.yml') }]

app_target = spec.fetch('targets').fetch('TarotApple')
app_target['entitlements'] = {
  'path' => 'Apps/iOS/TarotApple.generated.entitlements',
  'properties' => properties
}

base_settings = app_target.fetch('settings').fetch('base')
base_settings['CODE_SIGN_ENTITLEMENTS'] = 'Apps/iOS/TarotApple.generated.entitlements'
base_settings['TAROT_ICLOUD_KVS_ENABLED'] = flags['icloud'] ? 'YES' : 'NO'
base_settings['TAROT_APNS_ENABLED'] = flags['apns'] ? 'YES' : 'NO'
base_settings['TAROT_APPLE_SIGNIN_ENABLED'] = flags['apple_signin'] ? 'YES' : 'NO'
base_settings['TAROT_AI_CHAT_ENABLED'] = flags['ai_chat'] ? 'YES' : 'NO'
base_settings['TAROT_MEMBERSHIP_ENABLED'] = flags['membership'] ? 'YES' : 'NO'
base_settings['TAROT_SHARED_APP_GROUP'] = flags['app_group'] ? '$(TAROT_APP_GROUP)' : ''
base_settings['TAROT_AUTH_API_BASE_URL'] = auth_api_base_url

mac_settings = spec.fetch('targets').fetch('TarotAppleMac').fetch('settings').fetch('base')
mac_settings['TAROT_AI_CHAT_ENABLED'] = flags['ai_chat'] ? 'YES' : 'NO'
mac_settings['TAROT_MEMBERSHIP_ENABLED'] = flags['membership'] ? 'YES' : 'NO'
mac_settings['TAROT_AUTH_API_BASE_URL'] = auth_api_base_url

Dir.mktmpdir('tarot-apple-project-') do |dir|
  path = File.join(dir, 'project.yml')
  File.write(path, YAML.dump(spec))
  abort 'XcodeGen generation failed' unless system('xcodegen', 'generate', '--spec', path, '--project', root, '--project-root', root)
end
