#!/usr/bin/env bash
# ACTIONS_RUNNER_HOOK_JOB_COMPLETED hook for `tarot-apple-mini`.
# Clears the busy marker and removes any residual temporary signing keychains.
set -euo pipefail

RUNNER_DIR="${TAROT_RUNNER_DIR:-$HOME/actions-runner-tarot-apple}"
rm -f "${RUNNER_DIR}/.job-busy" 2>/dev/null || true

find "${RUNNER_TEMP:-${TMPDIR:-/tmp}}" -maxdepth 1 \
  \( -name 'tarot-signing-*.keychain-db' -o -name 'tarot-cert-*.p12' \) \
  -exec rm -f {} + 2>/dev/null || true
