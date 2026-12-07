#!/usr/bin/env bash
# Prunes aged TarotApple DerivedData directories, orphaned temporary signing keychains,
# and old xcresult bundles on the self-hosted Mac mini runner.
set -euo pipefail

DERIVED_ROOT="${TAROT_DERIVED_DATA_ROOT:-$HOME/Library/Developer/Xcode/DerivedData}"
TEMP_ROOT="${TAROT_TEMP_ROOT:-${TMPDIR:-/tmp}}"
MAX_AGE_DAYS="${TAROT_CLEANUP_MAX_AGE_DAYS:-3}"

prune_aged_entries() {
  local dir="$1" pattern="$2" days="$3"
  [ -d "$dir" ] || return 0
  find "$dir" -maxdepth 1 -name "$pattern" -mtime +"$days" -exec rm -rf {} + 2>/dev/null || true
}

run_cleanup() {
  prune_aged_entries "$DERIVED_ROOT" "TarotApple-*" "$MAX_AGE_DAYS"
  prune_aged_entries "$TEMP_ROOT" "tarot-signing-*.keychain-db" 0
  prune_aged_entries "$TEMP_ROOT" "tarot-cert-*.p12" 0
  echo "Disk cleanup completed (DerivedData=$DERIVED_ROOT, maxAgeDays=$MAX_AGE_DAYS)."
}

run_self_test() {
  local tmp
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN

  mkdir -p "$tmp/dd/TarotApple-old" "$tmp/dd/TarotApple-fresh" "$tmp/dd/UnrelatedProject-old" "$tmp/tmp"
  touch -t 202201010000 "$tmp/dd/TarotApple-old" "$tmp/dd/UnrelatedProject-old"
  touch "$tmp/tmp/tarot-signing-999.keychain-db"
  touch -t 202201010000 "$tmp/tmp/tarot-signing-999.keychain-db"

  TAROT_DERIVED_DATA_ROOT="$tmp/dd" TAROT_TEMP_ROOT="$tmp/tmp" TAROT_CLEANUP_MAX_AGE_DAYS=3 bash "$0" >/dev/null

  [ ! -d "$tmp/dd/TarotApple-old" ] || { echo "FAIL: aged TarotApple-old was not pruned" >&2; exit 1; }
  [ -d "$tmp/dd/TarotApple-fresh" ] || { echo "FAIL: fresh TarotApple-fresh was wrongly pruned" >&2; exit 1; }
  [ -d "$tmp/dd/UnrelatedProject-old" ] || { echo "FAIL: UnrelatedProject-old was wrongly touched" >&2; exit 1; }
  [ ! -e "$tmp/tmp/tarot-signing-999.keychain-db" ] || { echo "FAIL: stale signing keychain was not pruned" >&2; exit 1; }

  echo "ci/self-hosted/disk-cleanup.sh self-test passed."
}

if [ "${1:-}" = "--self-test" ]; then
  run_self_test
  exit 0
fi

run_cleanup
