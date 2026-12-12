#!/usr/bin/env bash
# Runs the complete TarotApple (星璃塔罗 · Aether Tarot) engineering guard, CI self-test,
# workflow YAML audit, and 4-layer Swift 6 package test suite.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "=== [1/5] Static Engineering & Crash-Safety Guards ==="
bash ci/check_engineering_guards.sh
bash ci/check_crash_guards.sh

echo "=== [2/5] Shell, Ruby & Python Syntax Validation ==="
for sh_file in ci/*.sh ci/self-hosted/*.sh; do
  [ -f "$sh_file" ] || continue
  bash -n "$sh_file"
done
for rb_file in ci/*.rb; do
  [ -f "$rb_file" ] || continue
  ruby -c "$rb_file" >/dev/null
done
python3 -I -m py_compile ci/report_test_failures.py

echo "=== [3/5] CI Script & Self-Hosted Runner Offline Self-Tests ==="
bash ci/pick_runner.sh --self-test
bash ci/strip_static_embedded_frameworks.sh --self-test
bash ci/import_signing_cert.sh --self-test
ruby ci/asc_jwt.rb --self-test
ruby ci/cleanup_ephemeral_dev_certs.rb --self-test
ruby ci/provision_reusable_dev_cert.rb --self-test
ruby ci/ensure_apple_capabilities.rb --self-test
ruby ci/generate_release_notes.rb --self-test
ruby ci/asc_app_store_release.rb --self-test
bash ci/capture_app_store_screenshots.sh --self-test
python3 -I ci/report_test_failures.py --self-test

for sh_test in \
  ci/self-hosted/ui-test-lock.sh \
  ci/self-hosted/spm-cache.sh \
  ci/self-hosted/disk-cleanup.sh \
  ci/self-hosted/ephemeral-runner.sh \
  ci/self-hosted/job-started.sh; do
  if [ -f "$sh_test" ]; then
    bash "$sh_test" --self-test
  fi
done

echo "=== [4/5] Workflow YAML & XcodeGen Regression Audit ==="
for yml_file in .github/workflows/*.yml .github/actions/*/action.yml project.yml Apps/iOS/default-entitlements.yml; do
  [ -f "$yml_file" ] || continue
  ruby -ryaml -e 'YAML.load_file(ARGV[0])' "$yml_file"
done
ruby ci/audit_regression_test.rb

echo "=== [5/5] 4-Layer Swift 6 Package Unit Tests ==="
for pkg in Packages/TarotKit Packages/TarotCore Packages/TarotDesignSystem Packages/TarotFeatures; do
  echo "--- Testing ${pkg} ---"
  swift test --package-path "$pkg"
done

echo "✅ All TarotApple guards, CI self-tests, workflow audits, and Swift 6 package tests passed!"
