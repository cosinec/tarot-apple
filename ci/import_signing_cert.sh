#!/usr/bin/env bash
# Imports a base64-encoded PKCS#12 signing certificate into an isolated temporary macOS keychain
# without clobbering the host runner's login keychain, and surgically removes it on `--cleanup`.
set -euo pipefail

LOCK_DIR="${TAROT_KEYCHAIN_LOCK_DIR:-${TMPDIR:-/tmp}/tarot-keychain-list.lock}"

acquire_keychain_lock() {
  local attempts=0
  while ! mkdir "$LOCK_DIR" 2>/dev/null; do
    attempts=$((attempts + 1))
    if [ -f "$LOCK_DIR/pid" ]; then
      local owner_pid
      owner_pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || true)"
      if [ -n "$owner_pid" ] && ! kill -0 "$owner_pid" 2>/dev/null; then
        rm -rf "$LOCK_DIR"
        continue
      fi
    fi
    if [ "$attempts" -ge 150 ]; then
      echo "ERROR: Timed out acquiring keychain list lock $LOCK_DIR" >&2
      return 1
    fi
    sleep 0.1
  done
  printf '%s\n' "$$" > "$LOCK_DIR/pid"
}

release_keychain_lock() {
  rm -rf "$LOCK_DIR" 2>/dev/null || true
}

list_existing_user_keychains() {
  security list-keychains -d user | sed -E 's/^[[:space:]]*"(.*)"[[:space:]]*$/\1/' | awk 'NF'
}

canonicalize_keychain_path() {
  local raw="$1"
  local dir base
  dir="$(dirname "$raw")"
  base="$(basename "$raw")"
  if [ -d "$dir" ]; then
    printf '%s/%s\n' "$(cd "$dir" && pwd -P)" "$base"
  else
    printf '%s\n' "$raw"
  fi
}

cleanup_keychain() {
  local target="${1:-${TAROT_SIGNING_KEYCHAIN:-}}"
  [ -n "$target" ] || return 0
  local canonical_target
  canonical_target="$(canonicalize_keychain_path "$target")"

  acquire_keychain_lock
  local kept=() line
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    if [ "$line" != "$target" ] && [ "$line" != "$canonical_target" ]; then
      kept+=("$line")
    fi
  done < <(list_existing_user_keychains)
  if [ "${#kept[@]}" -gt 0 ]; then
    security list-keychains -d user -s "${kept[@]}"
  fi
  release_keychain_lock

  security delete-keychain "$canonical_target" >/dev/null 2>&1 || security delete-keychain "$target" >/dev/null 2>&1 || rm -f "$canonical_target" "$target"
}

import_p12() {
  local p12_b64_env="$1"
  local p12_pass_env="$2"
  local raw_keychain_path="${3:-${RUNNER_TEMP:-${TMPDIR:-/tmp}}/tarot-signing-$$.keychain-db}"
  mkdir -p "$(dirname "$raw_keychain_path")"
  local keychain_path
  keychain_path="$(canonicalize_keychain_path "$raw_keychain_path")"

  local p12_b64="${!p12_b64_env:-}"
  local p12_pass="${!p12_pass_env:-}"
  if [ -z "$p12_b64" ]; then
    echo "ERROR: Environment variable $p12_b64_env is empty." >&2
    return 1
  fi

  local kc_pass p12_file
  kc_pass="$(openssl rand -hex 24)"
  p12_file="$(mktemp "${TMPDIR:-/tmp}/tarot-cert-XXXXXX.p12")"
  chmod 600 "$p12_file"
  # Clean temporary .p12 unconditionally
  trap 'rm -f "$p12_file"' RETURN

  printf '%s' "$p12_b64" | base64 --decode > "$p12_file"

  security delete-keychain "$keychain_path" >/dev/null 2>&1 || rm -f "$keychain_path"
  security create-keychain -p "$kc_pass" "$keychain_path"
  security set-keychain-settings -lut 21600 "$keychain_path"
  security unlock-keychain -p "$kc_pass" "$keychain_path"

  security import "$p12_file" \
    -k "$keychain_path" \
    -P "$p12_pass" \
    -T /usr/bin/codesign \
    -T /usr/bin/security \
    -T /usr/bin/productbuild \
    -f pkcs12 >/dev/null

  security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$kc_pass" "$keychain_path" >/dev/null

  acquire_keychain_lock
  local current=("$keychain_path") line
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    if [ "$line" != "$keychain_path" ]; then
      current+=("$line")
    fi
  done < <(list_existing_user_keychains)
  security list-keychains -d user -s "${current[@]}"
  release_keychain_lock

  local serial=""
  serial="$(printf '%s\n' "$p12_pass" | openssl pkcs12 -in "$p12_file" -nokeys -passin stdin 2>/dev/null | openssl x509 -noout -serial 2>/dev/null | cut -d= -f2 || true)"
  if [ -z "$serial" ]; then
    serial="$(printf '%s\n' "$p12_pass" | openssl pkcs12 -legacy -in "$p12_file" -nokeys -passin stdin 2>/dev/null | openssl x509 -noout -serial 2>/dev/null | cut -d= -f2 || true)"
  fi

  echo "Imported signing identity into isolated keychain: $keychain_path (serial=${serial:-unknown})"
  if [ -n "${GITHUB_ENV:-}" ]; then
    {
      echo "TAROT_SIGNING_KEYCHAIN=${keychain_path}"
      [ -n "$serial" ] && echo "PRESERVE_DEV_CERT_SERIAL=${serial}"
    } >> "$GITHUB_ENV"
  fi
}

run_self_test() {
  if [ "$(uname -s)" != "Darwin" ]; then
    echo "ci/import_signing_cert.sh self-test skipped (macOS security CLI required)."
    return 0
  fi

  local tmp
  tmp="$(mktemp -d)"
  tmp="$(cd "$tmp" && pwd -P)"
  trap 'rm -rf "$tmp"' RETURN

  export TAROT_KEYCHAIN_LOCK_DIR="$tmp/kc.lock"
  # 1. Stale lock recovery test
  mkdir -p "$TAROT_KEYCHAIN_LOCK_DIR"
  echo "99999999" > "$TAROT_KEYCHAIN_LOCK_DIR/pid"
  acquire_keychain_lock
  release_keychain_lock

  # 2. Mint self-signed cert + legacy PKCS#12 and verify import + cleanup preserves original keychain list
  openssl req -x509 -newkey rsa:2048 -nodes \
    -keyout "$tmp/key.pem" -out "$tmp/cert.pem" \
    -subj "/CN=TarotApple Keychain SelfTest" -days 1 >/dev/null 2>&1

  local pass="selftest-pass-123"
  if ! printf '%s\n' "$pass" | openssl pkcs12 -export -legacy -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -out "$tmp/test.p12" -passout stdin >/dev/null 2>&1; then
    printf '%s\n' "$pass" | openssl pkcs12 -export -certpbe PBE-SHA1-3DES -keypbe PBE-SHA1-3DES -macalg sha1 -inkey "$tmp/key.pem" -in "$tmp/cert.pem" -out "$tmp/test.p12" -passout stdin >/dev/null 2>&1
  fi

  local before after kc="$tmp/selftest.keychain-db" env_file="$tmp/github_env"
  before="$(list_existing_user_keychains)"
  export SELFTEST_P12_B64
  SELFTEST_P12_B64="$(base64 < "$tmp/test.p12" | tr -d '\n')"
  export SELFTEST_P12_PASS="$pass"
  GITHUB_ENV="$env_file" import_p12 SELFTEST_P12_B64 SELFTEST_P12_PASS "$kc"

  grep -q "TAROT_SIGNING_KEYCHAIN=$kc" "$env_file" || { echo "FAIL: missing TAROT_SIGNING_KEYCHAIN in GITHUB_ENV" >&2; exit 1; }
  list_existing_user_keychains | grep -Fxq "$kc" || { echo "FAIL: keychain not registered in user search list" >&2; exit 1; }

  cleanup_keychain "$kc"
  if list_existing_user_keychains | grep -Fxq "$kc"; then
    echo "FAIL: keychain remained in search list after cleanup" >&2
    exit 1
  fi
  after="$(list_existing_user_keychains)"
  if [ "$before" != "$after" ]; then
    echo "FAIL: user keychain list changed across import/cleanup" >&2
    exit 1
  fi
  echo "ci/import_signing_cert.sh self-test passed."
}

case "${1:-}" in
  --self-test)
    run_self_test
    ;;
  --cleanup)
    cleanup_keychain "${2:-${TAROT_SIGNING_KEYCHAIN:-}}"
    ;;
  *)
    if [ "$#" -lt 2 ]; then
      echo "Usage: $0 <P12_BASE64_ENV_NAME> <P12_PASSWORD_ENV_NAME> [KEYCHAIN_PATH] | --cleanup [KEYCHAIN_PATH] | --self-test" >&2
      exit 2
    fi
    import_p12 "$1" "$2" "${3:-}"
    ;;
esac
