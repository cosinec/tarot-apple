# Self-Hosted macOS Runner (`tarot-apple-mini`)

Optional self-hosted Apple Silicon runner kit for `cosinec/tarot-apple`, mirroring the dynamic runner architecture used across our Apple repositories.

## How Dynamic Runner Selection Works

1. Every Apple workflow calls `.github/workflows/pick-runner.yml` (`ci/pick_runner.sh`) first.
2. When no self-hosted Mac is online (the default out of the box), `pick-runner.sh` automatically selects GitHub-hosted **`"xcode-27"`** (Apple Silicon macOS 27 + Xcode 27 with the iOS 27 SDK required by App Store Connect from April 2027, overridable via the `HOSTED_RUNNER` repository variable) — zero setup or secrets required.
3. If you register an Apple Silicon Mac mini with the label **`tarot-apple-mini`** and enable `ci/self-hosted/heartbeat.sh` (updating the repository variable `TAROT_MINI_RUNNER` every 60s), `pick-runner.sh` routes trusted builds to `["self-hosted","tarot-apple-mini"]` whenever it is online, idle, has sufficient free disk, and has no queued jobs.

## Security & Isolation Controls

- `job-started.sh` enforces `TRUSTED_REPO="cosinec/tarot-apple"` and `TRUSTED_ACTORS` (`TAROT_TRUSTED_ACTORS`, defaulting to `cosinec`) before allowing any job step to run on the self-hosted machine.
- `ephemeral-runner.sh` registers single-use `--ephemeral` runner tokens and scrubs residual signing keychains (`tarot-signing-*.keychain-db`) and temporary workspaces after every job.
- `ui-test-lock.sh` serializes Simulator XCUITest runs across concurrent runner slots with stale-PID recovery.
- `spm-cache.sh` seeds per-job SwiftPM checkouts from `~/Library/Caches/tarot-apple-ci` via APFS copy-on-write (`cp -Rc`).
- `disk-cleanup.sh` prunes stale `TarotApple-*` DerivedData, orphaned temporary keychains, and old `.xcresult` bundles when free disk drops below threshold.
