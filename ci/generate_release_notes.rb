#!/usr/bin/env ruby
# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8

# Generates plain-text localized TestFlight `whatsNew` release notes (`zh-Hans` & `en-US`)
# from git commit history since the previous `testflight/*` tag.
# Strips non-BMP 4-byte characters (which App Store Connect rejects in `whatsNew`),
# removes Markdown syntax, filters internal chore/ci/test commits, and caps output at 3800 chars.

require 'open3'
require 'tmpdir'

module ReleaseNotesGenerator
  MAX_ITEMS = 25
  MAX_CHARS = 3800
  IGNORED_TYPES = %w[test tests ci chore docs style build refactor].freeze

  module_function

  def strip_non_bmp_and_markdown(text)
    cleaned = text.to_s.each_char.select { |ch| ch.ord <= 0xFFFF && (ch == "\n" || ch.ord >= 0x20) }.join
    cleaned
      .gsub(/`([^`]+)`/, '\1')
      .gsub(/\*\*([^*]+)\*\*/, '\1')
      .gsub(/\*([^*]+)\*/, '\1')
      .gsub(/\[([^\]]+)\]\([^)]+\)/, '\1')
      .gsub(/\s+/, ' ')
      .strip
  end

  def classify_subject(raw_subject)
    s = raw_subject.to_s.strip
    return nil if s.empty?

    if s =~ /\AMerge pull request #(\d+)[^\n]*\n+(.+)/m
      pr_num = Regexp.last_match(1)
      title = Regexp.last_match(2).lines.first.to_s.strip
      s = "#{title} (##{pr_num})"
    elsif s.start_with?('Merge branch ', 'Merge remote-tracking branch ')
      return nil
    end

    if s =~ /\A([a-zA-Z]+)(?:\([^)]*\))?!?:\s*(.+)\z/
      type = Regexp.last_match(1).downcase
      body = strip_non_bmp_and_markdown(Regexp.last_match(2))
      return nil if IGNORED_TYPES.include?(type) || body.empty?

      bucket = case type
               when 'feat', 'feature' then :feat
               when 'perf' then :perf
               when 'fix', 'bugfix', 'hotfix' then :fix
               else :other
               end
      [bucket, body]
    else
      body = strip_non_bmp_and_markdown(s.lines.first.to_s)
      body.empty? ? nil : [:other, body]
    end
  end

  def render_locale(locale:, version:, build_number:, short_sha:, items:)
    header = if locale == 'zh-Hans'
               "Aether Tarot #{version}（Build #{build_number} · #{short_sha}）"
             else
               "Aether Tarot #{version} (Build #{build_number} · #{short_sha})"
             end

    labels = if locale == 'zh-Hans'
               { feat: '新功能与体验', perf: '性能与流畅度', fix: '问题修复', other: '其他更新', fallback: '常规体验优化、78 张韦特塔罗牌阵与液态玻璃交互稳定性提升。' }
             else
               { feat: 'Features & Experience', perf: 'Performance', fix: 'Fixes', other: 'Other Updates', fallback: 'Routine experience refinements, 78-card RWS spread polish, and Liquid Glass stability improvements.' }
             end

    capped = items.first(MAX_ITEMS)
    grouped = { feat: [], perf: [], fix: [], other: [] }
    capped.each { |bucket, text| grouped[bucket] << text }

    lines = [header, '']
    if capped.empty?
      lines << "• #{labels[:fallback]}"
    else
      %i[feat perf fix other].each do |bucket|
        next if grouped[bucket].empty?

        lines << "【#{labels[bucket]}】" if locale == 'zh-Hans'
        lines << "[#{labels[bucket]}]" unless locale == 'zh-Hans'
        grouped[bucket].each { |entry| lines << "• #{entry}" }
        lines << ''
      end
    end

    out = lines.join("\n").strip
    out.length > MAX_CHARS ? "#{out[0, MAX_CHARS - 3]}..." : out
  end

  def collect_commits(repo_dir: '.', since_ref: nil, head_ref: 'HEAD')
    ref = since_ref
    if ref.to_s.strip.empty?
      tag_out, _, st = Open3.capture3('git', '-C', repo_dir, 'tag', '--list', 'testflight/*', '--sort=-creatordate')
      ref = tag_out.lines.map(&:strip).reject(&:empty?).first if st.success?
    end

    range = ref && !ref.empty? ? "#{ref}..#{head_ref}" : head_ref
    log_out, _, st = Open3.capture3('git', '-C', repo_dir, 'log', '--format=%B%x1e', '-n', '60', range)
    return [] unless st.success?

    seen = {}
    items = []
    log_out.split("\x1e").each do |raw|
      classified = classify_subject(raw)
      next unless classified

      key = classified[1].downcase
      next if seen[key]

      seen[key] = true
      items << classified
    end
    items
  end

  def run_self_test!
    cleaned = strip_non_bmp_and_markdown("🔮 **Liquid Glass** `Ritual` [Deck](https://example.com) ✨")
    raise "Expected 4-byte emoji stripped, got: #{cleaned}" if cleaned.each_char.any? { |c| c.ord > 0xFFFF }
    raise "Expected markdown stripped, got: #{cleaned}" unless cleaned.include?('Liquid Glass Ritual Deck')

    raise 'Expected chore filtered' unless classify_subject('chore(ci): bump cache key').nil?
    raise 'Expected feat classified' unless classify_subject('feat(ritual): add Celtic Cross synthesis') == [:feat, 'add Celtic Cross synthesis']

    Dir.mktmpdir('tarot-relnotes-test-') do |dir|
      system('git', '-C', dir, 'init', '-q') || raise('git init failed')
      system('git', '-C', dir, 'config', 'user.email', 'ci@example.com')
      system('git', '-C', dir, 'config', 'user.name', 'CI')
      File.write(File.join(dir, 'a.txt'), '1')
      system('git', '-C', dir, 'add', '.')
      system('git', '-C', dir, 'commit', '-q', '-m', 'feat: initial 78-card deck')
      system('git', '-C', dir, 'tag', 'testflight/1')
      File.write(File.join(dir, 'a.txt'), '2')
      system('git', '-C', dir, 'commit', '-q', '-am', 'fix(glass): smooth flip spring 🃏')
      File.write(File.join(dir, 'a.txt'), '3')
      system('git', '-C', dir, 'commit', '-q', '-am', "Merge pull request #12 from cosinec/topic\n\nperf: cache procedural card geometry")

      items = collect_commits(repo_dir: dir)
      raise "Unexpected commit items: #{items.inspect}" unless items.size == 2

      zh = render_locale(locale: 'zh-Hans', version: '0.1.0', build_number: '2', short_sha: 'abc1234', items: items)
      en = render_locale(locale: 'en-US', version: '0.1.0', build_number: '2', short_sha: 'abc1234', items: items)
      raise 'Missing zh header' unless zh.include?('Aether Tarot 0.1.0（Build 2 · abc1234）')
      raise 'Missing en header' unless en.include?('Aether Tarot 0.1.0 (Build 2 · abc1234)')
      raise '4-byte emoji leaked' if zh.each_char.any? { |c| c.ord > 0xFFFF }
    end

    puts 'ci/generate_release_notes.rb self-test passed.'
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.include?('--self-test')
    ReleaseNotesGenerator.run_self_test!
    exit 0
  end

  version = ENV.fetch('MARKETING_VERSION', '0.1.0')
  build_number = ENV.fetch('BUILD_NUMBER', '1')
  short_sha = ENV['SHORT_SHA'].to_s.strip
  if short_sha.empty?
    out, _, st = Open3.capture3('git', 'rev-parse', '--short=7', 'HEAD')
    short_sha = st.success? ? out.strip : 'local'
  end

  items = ReleaseNotesGenerator.collect_commits(since_ref: ENV['SINCE_TAG'])
  zh_notes = ReleaseNotesGenerator.render_locale(
    locale: 'zh-Hans',
    version: version,
    build_number: build_number,
    short_sha: short_sha,
    items: items
  )
  en_notes = ReleaseNotesGenerator.render_locale(
    locale: 'en-US',
    version: version,
    build_number: build_number,
    short_sha: short_sha,
    items: items
  )

  zh_out = ENV['RELEASE_NOTES_ZH_FILE']
  en_out = ENV['RELEASE_NOTES_EN_FILE']
  File.write(zh_out, zh_notes) if zh_out && !zh_out.empty?
  File.write(en_out, en_notes) if en_out && !en_out.empty?

  puts "=== zh-Hans ===\n#{zh_notes}\n\n=== en-US ===\n#{en_notes}"
end
