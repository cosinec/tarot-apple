#!/usr/bin/env bash
# Publishes a 60-second JSON health heartbeat to repository variable `TAROT_MINI_RUNNER`
# so `ci/pick_runner.sh` knows whether `tarot-apple-mini` is online, idle, and has sufficient free disk.
set -euo pipefail

REPO="${TAROT_GITHUB_REPO:-cosinec/tarot-apple}"
VAR_NAME="${TAROT_HEARTBEAT_VAR:-TAROT_MINI_RUNNER}"
RUNNER_DIR="${TAROT_RUNNER_DIR:-$HOME/actions-runner-tarot-apple}"
MIN_FREE_GB="${TAROT_MIN_FREE_GB:-20}"

free_gb="$(df -g "${RUNNER_DIR%/*}" 2>/dev/null | awk 'NR==2 {print $4}' || echo 0)"
case "$free_gb" in ''|*[!0-9]*) free_gb=0 ;; esac

busy="false"
if pgrep -f "${RUNNER_DIR}/bin/Runner.Worker" >/dev/null 2>&1 || [ -f "${RUNNER_DIR}/.job-busy" ]; then
  busy="true"
fi

online="true"
if [ "$free_gb" -lt "$MIN_FREE_GB" ]; then
  online="false"
fi
if [ "${1:-}" = "--offline" ]; then
  online="false"
fi

now="$(date +%s)"
payload="$(printf '{"online":%s,"busy":%s,"ts":%s,"free_gb":%s}' "$online" "$busy" "$now" "$free_gb")"
gh variable set "$VAR_NAME" --repo "$REPO" --body "$payload"
echo "Published ${VAR_NAME} -> ${payload}"
