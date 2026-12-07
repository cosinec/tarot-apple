#!/usr/bin/env bash
# Manages a warm SwiftPM source-package cache (`~/Library/Caches/tarot-apple-ci/spm`)
# on self-hosted macOS runners using APFS clonefile (`cp -Rc`) fallback to `cp -R`.
set -euo pipefail

CACHE_ROOT="${TAROT_CI_CACHE_ROOT:-$HOME/Library/Caches/tarot-apple-ci}"
WARM_SPM_DIR="${CACHE_ROOT}/spm-source-packages"

clone_tree() {
  local src="$1" dst="$2"
  rm -rf "$dst"
  mkdir -p "$(dirname "$dst")"
  if cp -Rc "$src" "$dst" 2>/dev/null; then
    return 0
  fi
  cp -R "$src" "$dst"
}

seed_job_cache() {
  local job_dir="$1"
  if [ -d "$WARM_SPM_DIR" ] && [ -n "$(ls -A "$WARM_SPM_DIR" 2>/dev/null || true)" ]; then
    clone_tree "$WARM_SPM_DIR" "$job_dir"
    echo "Seeded job SwiftPM cache at $job_dir from $WARM_SPM_DIR"
  else
    mkdir -p "$job_dir"
    echo "Initialized empty job SwiftPM cache at $job_dir"
  fi
}

save_job_cache() {
  local job_dir="$1"
  [ -d "$job_dir" ] || return 0
  mkdir -p "$CACHE_ROOT"
  local staging="${CACHE_ROOT}/.spm-staging-$$"
  clone_tree "$job_dir" "$staging"
  rm -rf "$WARM_SPM_DIR"
  mv "$staging" "$WARM_SPM_DIR"
  echo "Updated warm SwiftPM cache at $WARM_SPM_DIR"
}

run_self_test() {
  local tmp
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN

  TAROT_CI_CACHE_ROOT="$tmp/cache" bash "$0" seed "$tmp/job1" >/dev/null
  [ -d "$tmp/job1" ] || { echo "FAIL: job1 dir not created" >&2; exit 1; }
  mkdir -p "$tmp/job1/checkouts/sample"
  echo "rev-1" > "$tmp/job1/checkouts/sample/HEAD"

  TAROT_CI_CACHE_ROOT="$tmp/cache" bash "$0" save "$tmp/job1" >/dev/null
  TAROT_CI_CACHE_ROOT="$tmp/cache" bash "$0" seed "$tmp/job2" >/dev/null
  [ "$(cat "$tmp/job2/checkouts/sample/HEAD")" = "rev-1" ] || { echo "FAIL: warm seed mismatch" >&2; exit 1; }

  echo "ci/self-hosted/spm-cache.sh self-test passed."
}

case "${1:-}" in
  --self-test) run_self_test ;;
  seed)
    [ -n "${2:-}" ] || { echo "Usage: $0 seed <job_spm_dir>" >&2; exit 2; }
    seed_job_cache "$2"
    ;;
  save)
    [ -n "${2:-}" ] || { echo "Usage: $0 save <job_spm_dir>" >&2; exit 2; }
    save_job_cache "$2"
    ;;
  *)
    echo "Usage: $0 {seed|save} <dir> | --self-test" >&2
    exit 2
    ;;
esac
