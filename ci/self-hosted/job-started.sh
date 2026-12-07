#!/usr/bin/env bash
# ACTIONS_RUNNER_HOOK_JOB_STARTED guard for `tarot-apple-mini`.
# Rejects any job not originating from `cosinec/tarot-apple` or from an untrusted actor.
set -euo pipefail

TRUSTED_REPO="${TAROT_TRUSTED_REPO:-cosinec/tarot-apple}"
TRUSTED_ACTORS="${TAROT_TRUSTED_ACTORS:-cosinec}"
RUNNER_DIR="${TAROT_RUNNER_DIR:-$HOME/actions-runner-tarot-apple}"

actor_in_list() {
  local needle="$1" csv="$2" item
  [ -n "$needle" ] || return 1
  for item in $(printf '%s' "$csv" | tr ',' ' '); do
    [ "$needle" = "$item" ] && return 0
  done
  return 1
}

verify_job_trust() {
  local repo="$1" actor="$2" triggering_actor="${3:-}"
  if [ "$repo" != "$TRUSTED_REPO" ]; then
    echo "ERROR: Untrusted repository '$repo' (expected '$TRUSTED_REPO'). Aborting self-hosted job." >&2
    return 1
  fi
  if ! actor_in_list "$actor" "$TRUSTED_ACTORS"; then
    echo "ERROR: Actor '$actor' is not in TAROT_TRUSTED_ACTORS ($TRUSTED_ACTORS). Aborting self-hosted job." >&2
    return 1
  fi
  if [ -n "$triggering_actor" ] && ! actor_in_list "$triggering_actor" "$TRUSTED_ACTORS"; then
    echo "ERROR: Triggering actor '$triggering_actor' is not in TAROT_TRUSTED_ACTORS ($TRUSTED_ACTORS). Aborting." >&2
    return 1
  fi
  return 0
}

run_self_test() {
  TAROT_TRUSTED_REPO="cosinec/tarot-apple" TAROT_TRUSTED_ACTORS="cosinec,flipped0119" \
    bash -c 'source "$0" --source-only; verify_job_trust "cosinec/tarot-apple" "cosinec" "cosinec"' "$0"
  if TAROT_TRUSTED_REPO="cosinec/tarot-apple" TAROT_TRUSTED_ACTORS="cosinec" \
    bash -c 'source "$0" --source-only; verify_job_trust "evil/fork" "cosinec" ""' "$0" 2>/dev/null; then
    echo "FAIL: untrusted repo was allowed" >&2
    exit 1
  fi
  if TAROT_TRUSTED_REPO="cosinec/tarot-apple" TAROT_TRUSTED_ACTORS="cosinec" \
    bash -c 'source "$0" --source-only; verify_job_trust "cosinec/tarot-apple" "stranger" ""' "$0" 2>/dev/null; then
    echo "FAIL: untrusted actor was allowed" >&2
    exit 1
  fi
  echo "ci/self-hosted/job-started.sh self-test passed."
}

if [ "${1:-}" = "--source-only" ]; then
  return 0 2>/dev/null || exit 0
fi

if [ "${1:-}" = "--self-test" ]; then
  run_self_test
  exit 0
fi

verify_job_trust "${GITHUB_REPOSITORY:-}" "${GITHUB_ACTOR:-}" "${GITHUB_TRIGGERING_ACTOR:-}"
mkdir -p "$RUNNER_DIR"
date +%s > "${RUNNER_DIR}/.job-busy"
