#!/usr/bin/env bash
# Serializes Simulator XCUITest execution on a multi-slot self-hosted Mac mini
# using an atomic directory lock with stale-PID recovery.
set -euo pipefail

LOCK_DIR="${TAROT_UI_TEST_LOCK_DIR:-${TMPDIR:-/tmp}/tarot-apple-ui-test.lock}"
TIMEOUT_SEC="${TAROT_UI_TEST_LOCK_TIMEOUT:-900}"

acquire_lock() {
  local waited=0 owner_pid
  while ! mkdir "$LOCK_DIR" 2>/dev/null; do
    if [ -f "$LOCK_DIR/pid" ]; then
      owner_pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || true)"
      if [ -n "$owner_pid" ] && ! kill -0 "$owner_pid" 2>/dev/null; then
        echo "Reclaiming stale UI test lock from exited PID $owner_pid" >&2
        rm -rf "$LOCK_DIR"
        continue
      fi
    fi
    if [ "$waited" -ge "$TIMEOUT_SEC" ]; then
      echo "ERROR: Timed out waiting ${TIMEOUT_SEC}s for UI test lock ($LOCK_DIR)" >&2
      return 1
    fi
    sleep 1
    waited=$((waited + 1))
  done
  printf '%s\n' "$$" > "$LOCK_DIR/pid"
}

release_lock() {
  if [ -f "$LOCK_DIR/pid" ] && [ "$(cat "$LOCK_DIR/pid" 2>/dev/null || true)" = "$$" ]; then
    rm -rf "$LOCK_DIR" 2>/dev/null || true
  fi
}

run_self_test() {
  local tmp
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN

  # 1. Stale PID recovery
  mkdir -p "$tmp/stale.lock"
  echo "99999998" > "$tmp/stale.lock/pid"
  TAROT_UI_TEST_LOCK_DIR="$tmp/stale.lock" bash "$0" true
  [ ! -d "$tmp/stale.lock" ] || { echo "FAIL: stale lock not cleaned up" >&2; exit 1; }

  # 2. Propagates wrapped command exit code and still releases lock
  if TAROT_UI_TEST_LOCK_DIR="$tmp/fail.lock" bash "$0" bash -c 'exit 7'; then
    echo "FAIL: expected non-zero exit code" >&2
    exit 1
  else
    rc=$?
    [ "$rc" -eq 7 ] || { echo "FAIL: expected exit 7, got $rc" >&2; exit 1; }
  fi
  [ ! -d "$tmp/fail.lock" ] || { echo "FAIL: lock leaked after command failure" >&2; exit 1; }

  echo "ci/self-hosted/ui-test-lock.sh self-test passed."
}

if [ "${1:-}" = "--self-test" ]; then
  run_self_test
  exit 0
fi

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <command> [args...] | --self-test" >&2
  exit 2
fi

acquire_lock
trap release_lock EXIT INT TERM
"$@"
