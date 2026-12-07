#!/usr/bin/env bash
# Runs the GitHub Actions self-hosted runner in single-use `--ephemeral` mode for `cosinec/tarot-apple`,
# automatically scrubbing temporary signing keychains and work directories between jobs.
set -euo pipefail

REPO="${TAROT_GITHUB_REPO:-cosinec/tarot-apple}"
RUNNER_DIR="${TAROT_RUNNER_DIR:-$HOME/actions-runner-tarot-apple}"
RUNNER_LABEL="${TAROT_RUNNER_LABEL:-tarot-apple-mini}"
RUNNER_NAME="${TAROT_RUNNER_NAME:-tarot-apple-mini-$(hostname -s 2>/dev/null || echo mac)}"

build_config_args() {
  local url="$1" token="$2" name="$3" labels="$4" work="$5"
  printf '%s\n' \
    "--url" "$url" \
    "--token" "$token" \
    "--name" "$name" \
    "--labels" "$labels" \
    "--work" "$work" \
    "--ephemeral" \
    "--unattended" \
    "--replace"
}

scrub_ephemeral_state() {
  local work_dir="$1" temp_dir="$2"
  rm -rf "$work_dir" 2>/dev/null || true
  mkdir -p "$work_dir"
  find "$temp_dir" -maxdepth 1 \( -name 'tarot-signing-*.keychain-db' -o -name 'tarot-cert-*.p12' \) -exec rm -f {} + 2>/dev/null || true
}

run_self_test() {
  local args
  args="$(build_config_args "https://github.com/cosinec/tarot-apple" "TOK123" "mini-1" "tarot-apple-mini" "_work")"
  printf '%s\n' "$args" | grep -Fxq -- "--ephemeral" || { echo "FAIL: missing --ephemeral flag" >&2; exit 1; }
  printf '%s\n' "$args" | grep -Fxq -- "tarot-apple-mini" || { echo "FAIL: missing tarot-apple-mini label" >&2; exit 1; }

  local tmp
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  mkdir -p "$tmp/work/leftover" "$tmp/tmp"
  touch "$tmp/tmp/tarot-signing-123.keychain-db" "$tmp/tmp/keep.txt"
  scrub_ephemeral_state "$tmp/work" "$tmp/tmp"
  [ ! -d "$tmp/work/leftover" ] || { echo "FAIL: work dir not scrubbed" >&2; exit 1; }
  [ ! -e "$tmp/tmp/tarot-signing-123.keychain-db" ] || { echo "FAIL: signing keychain not scrubbed" >&2; exit 1; }
  [ -e "$tmp/tmp/keep.txt" ] || { echo "FAIL: unrelated temp file removed" >&2; exit 1; }

  echo "ci/self-hosted/ephemeral-runner.sh self-test passed."
}

if [ "${1:-}" = "--self-test" ]; then
  run_self_test
  exit 0
fi

if [ ! -x "$RUNNER_DIR/config.sh" ] || [ ! -x "$RUNNER_DIR/run.sh" ]; then
  echo "ERROR: GitHub Actions runner binaries not found in $RUNNER_DIR" >&2
  exit 1
fi

REG_TOKEN="$(gh api -X POST "repos/${REPO}/actions/runners/registration-token" --jq '.token')"
WORK_DIR="${RUNNER_DIR}/_work"
scrub_ephemeral_state "$WORK_DIR" "${TMPDIR:-/tmp}"

mapfile_args=()
while IFS= read -r line; do
  mapfile_args+=("$line")
done < <(build_config_args "https://github.com/${REPO}" "$REG_TOKEN" "$RUNNER_NAME" "$RUNNER_LABEL" "$WORK_DIR")

(
  cd "$RUNNER_DIR"
  ./config.sh "${mapfile_args[@]}"
  ./run.sh
)
scrub_ephemeral_state "$WORK_DIR" "${TMPDIR:-/tmp}"
