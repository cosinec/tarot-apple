#!/usr/bin/env bash
# Runs real iOS Simulator Unit + UI smoke tests AND audits Simulator logs & crash reports.
#
# Fails CI immediately if ANY of the following occur during UI navigation:
#   1. Any XCTest / XCUITest failure (including dormant AI & Membership invisibility checks)
#   2. Any `UIObservationTrackingFeedbackLoopDetected` layout infinite loop assertion
#   3. Any `BUG IN CLIENT OF KVS` iCloud entitlement fault
#   4. Any `AttributeGraph: cycle` feedback warning
#   5. Any new `TarotApple*.ips` crash report generated during the test run

set -euo pipefail

PROJECT_PATH="${PROJECT_PATH:-TarotApple.xcodeproj}"
SCHEME="${SCHEME:-TarotApple}"
DERIVED_DATA="${DERIVED_DATA:-DerivedData}"
SIM_UDID="${SIM_UDID:-}"
CLONED_SOURCE_PACKAGES_DIR="${CLONED_SOURCE_PACKAGES_DIR:-}"
SHUTDOWN_AFTER_TEST="${SHUTDOWN_AFTER_TEST:-0}"
TRIM_SIM_DAEMONS="${TRIM_SIM_DAEMONS:-0}"
CRASH_REPORT_FILTER_UDID="${CRASH_REPORT_FILTER_UDID:-0}"
EXTRA_SIM_UDIDS="${EXTRA_SIM_UDIDS:-}"
SIM_PERSISTENT="${SIM_PERSISTENT:-0}"
SKIP_BUILD="${SKIP_BUILD:-0}"
CONCURRENT_DESTINATIONS="${CONCURRENT_DESTINATIONS:-$SIM_PERSISTENT}"
APP_BUNDLE_ID="${APP_BUNDLE_ID:-io.cosine.tarot.ios}"

if [ "$PROJECT_PATH" = "TarotApple.xcodeproj" ]; then
  ruby ci/generate_project.rb
fi

if [ -z "$SIM_UDID" ]; then
  SIM_UDID="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
data = json.load(sys.stdin)
candidates = []
for runtime, devs in data.get("devices", {}).items():
    if "iOS" not in runtime:
        continue
    for d in devs:
        if d.get("isAvailable") and "iPhone" in d.get("name", "") and "Duo" not in d.get("name", ""):
            candidates.append((runtime, d.get("state") == "Booted", d["udid"], d["name"]))
candidates.sort(key=lambda x: (x[1], x[0]), reverse=True)
print(candidates[0][2] if candidates else "")
')"
fi

if [ -z "$SIM_UDID" ]; then
  echo "ERROR: No available iPhone Simulator found." >&2
  exit 1
fi

trim_simulator_background_daemons() {
  local udid="$1"
  local services=(
    com.apple.assistantd
    com.apple.siriactionsd
    com.apple.siriknowledged
    com.apple.suggestd
    com.apple.corespotlightd
    com.apple.photoanalysisd
    com.apple.mediaanalysisd
    com.apple.cloudd
    com.apple.bird
    com.apple.fitnessintelligenced
    com.apple.newsd
    com.apple.parsec-fbf
    com.apple.duetexpertd
    com.apple.triald
  )
  local disabled=0
  for svc in "${services[@]}"; do
    if xcrun simctl spawn "$udid" launchctl disable "system/$svc" >/dev/null 2>&1; then
      disabled=$((disabled + 1))
    fi
    xcrun simctl spawn "$udid" launchctl kill SIGTERM "system/$svc" >/dev/null 2>&1 || true
  done
  echo "SimSlim daemon trim applied to $udid ($disabled non-essential daemons disabled)."
}

ALL_UDIDS=("$SIM_UDID")
for extra in $EXTRA_SIM_UDIDS; do
  ALL_UDIDS+=("$extra")
done

boot_simulator() {
  local udid="$1"
  if [ "$(uname -m)" = "arm64" ]; then
    xcrun simctl boot "$udid" --arch=arm64 2>/dev/null || xcrun simctl boot "$udid" 2>/dev/null || true
  else
    xcrun simctl boot "$udid" 2>/dev/null || true
  fi
}

MARKER_FILE="$(mktemp)"
cleanup() {
  rm -f "$MARKER_FILE"
  if [ "$SHUTDOWN_AFTER_TEST" = "1" ]; then
    for udid in "${ALL_UDIDS[@]}"; do
      xcrun simctl shutdown "$udid" 2>/dev/null || true
    done
  fi
}
trap cleanup EXIT

XCODE_COMMON_ARGS=(
  -project "$PROJECT_PATH"
  -scheme "$SCHEME"
  -derivedDataPath "$DERIVED_DATA"
)
if [ -n "$CLONED_SOURCE_PACKAGES_DIR" ]; then
  XCODE_COMMON_ARGS+=(-clonedSourcePackagesDirPath "$CLONED_SOURCE_PACKAGES_DIR")
fi

if [ "$SKIP_BUILD" != "1" ]; then
  BUILD_ARGS=(
    -skipPackagePluginValidation
    -skipMacroValidation
    -enableCodeCoverage NO
  )
  if [ -f "$PROJECT_PATH/project.xcworkspace/xcshareddata/swiftpm/Package.resolved" ]; then
    BUILD_ARGS+=(-disableAutomaticPackageResolution)
  fi
  echo "=== Building TarotApple for testing (once for all destinations) ==="
  xcodebuild build-for-testing \
    "${XCODE_COMMON_ARGS[@]}" \
    -destination "id=$SIM_UDID" \
    "${BUILD_ARGS[@]}" \
    -showBuildTimingSummary \
    CODE_SIGNING_ALLOWED=YES \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGN_STYLE=Manual \
    DEVELOPMENT_TEAM="" \
    PROVISIONING_PROFILE_SPECIFIER="" \
    ONLY_ACTIVE_ARCH=YES \
    COMPILER_INDEX_STORE_ENABLE=NO \
    DEBUG_INFORMATION_FORMAT=dwarf
fi

prepare_simulator() {
  local udid="$1"
  xcrun simctl bootstatus "$udid" -b
  if [ "$TRIM_SIM_DAEMONS" = "1" ]; then
    trim_simulator_background_daemons "$udid"
  fi
  if [ "$SIM_PERSISTENT" = "1" ]; then
    for bundle in "$APP_BUNDLE_ID" "$APP_BUNDLE_ID.tests" "$APP_BUNDLE_ID.uitests.xctrunner" "$APP_BUNDLE_ID.uitests"; do
      xcrun simctl terminate "$udid" "$bundle" >/dev/null 2>&1 || true
      xcrun simctl uninstall "$udid" "$bundle" >/dev/null 2>&1 || true
    done
  fi
}

FAIL=0
RUN_INDEX=0

report_test_failures() {
  local bundle="$1"
  [ -d "$bundle" ] || return 0
  xcrun xcresulttool get test-results summary --path "$bundle" --compact 2>/dev/null \
    | python3 -I "$(dirname "$0")/report_test_failures.py" || true
}

run_tests() {
  local args=() udid status=0
  for udid in "$@"; do
    args+=(-destination "id=$udid")
  done
  echo "=== Running TarotApple tests (Unit + XCUITest) on $* ==="
  RUN_INDEX=$((RUN_INDEX + 1))
  local bundle="$DERIVED_DATA/Logs/Test/ci-run-$RUN_INDEX.xcresult"
  local log_file="$DERIVED_DATA/Logs/Test/ci-run-$RUN_INDEX.log"
  mkdir -p "$(dirname "$log_file")"
  rm -rf "$bundle"
  xcodebuild test-without-building \
    "${XCODE_COMMON_ARGS[@]}" \
    "${args[@]}" \
    -resultBundlePath "$bundle" \
    -enableCodeCoverage NO 2>&1 | tee "$log_file" || status=$?
  # Simulator infrastructure race (seen on iOS 27 runtimes): the freshly installed UI test runner is
  # "unknown to FrontBoard" and never launches, so no test ran. Retry once; real test failures are not retried.
  if [ "$status" -ne 0 ] && grep -q "Failed to install or launch the test runner" "$log_file"; then
    echo "::warning::UI test runner failed to launch on $*; retrying once" >&2
    status=0
    rm -rf "$bundle"
    xcodebuild test-without-building \
      "${XCODE_COMMON_ARGS[@]}" \
      "${args[@]}" \
      -resultBundlePath "$bundle" \
      -enableCodeCoverage NO || status=$?
  fi
  if [ "$status" -ne 0 ]; then
    echo "::error::xcodebuild test-without-building failed with exit code $status" >&2
    report_test_failures "$bundle"
    FAIL=1
  fi
}

audit_simulator_logs() {
  local udid="$1" log_audit count
  echo "=== Auditing Simulator $udid logs since $START_ISO for layout loops, KVS faults, and crashes ==="
  log_audit="$(xcrun simctl spawn "$udid" log show --start "$START_ISO" \
    --predicate 'process == "TarotApple" AND (eventMessage CONTAINS "UIObservationTrackingFeedbackLoopDetected" OR eventMessage CONTAINS "Observation tracking feedback loop" OR eventMessage CONTAINS "BUG IN CLIENT OF KVS" OR eventMessage CONTAINS "AttributeGraph: cycle")' \
    --style compact 2>/dev/null | grep -E "UIObservationTrackingFeedbackLoopDetected|Observation tracking feedback loop|BUG IN CLIENT OF KVS|AttributeGraph: cycle" || true)"
  if [ -n "$log_audit" ]; then
    count="$(printf '%s\n' "$log_audit" | wc -l | tr -d ' ')"
    echo "::error::Detected $count fatal SwiftUI/UIKit runtime fault(s) in Simulator $udid logs!" >&2
    printf '%s\n' "$log_audit" | head -n 15 >&2
    FAIL=1
  else
    echo "Runtime log audit clean: 0 feedback loops, 0 KVS faults, 0 AttributeGraph cycles."
  fi
}

START_ISO="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
touch "$MARKER_FILE"

if [ "$CONCURRENT_DESTINATIONS" = "1" ]; then
  for udid in "${ALL_UDIDS[@]}"; do
    echo "=== Preparing Simulator $udid ==="
    boot_simulator "$udid"
  done
  for udid in "${ALL_UDIDS[@]}"; do
    prepare_simulator "$udid"
  done
  run_tests "${ALL_UDIDS[@]}"
  for udid in "${ALL_UDIDS[@]}"; do
    audit_simulator_logs "$udid"
  done
else
  for udid in "${ALL_UDIDS[@]}"; do
    echo "=== Preparing Simulator $udid ==="
    boot_simulator "$udid"
    prepare_simulator "$udid"
    run_tests "$udid"
    audit_simulator_logs "$udid"
    if [ "$SHUTDOWN_AFTER_TEST" = "1" ]; then
      xcrun simctl shutdown "$udid" 2>/dev/null || true
    fi
  done
fi

CRASH_REPORTS="$(find "$HOME/Library/Logs/DiagnosticReports" -name "*TarotApple*.ips" -newer "$MARKER_FILE" 2>/dev/null || true)"
if [ -n "$CRASH_REPORTS" ] && [ "$CRASH_REPORT_FILTER_UDID" = "1" ]; then
  OURS=""
  OTHER_REPORTS=""
  while IFS= read -r report; do
    [ -n "$report" ] || continue
    matched=0
    for udid in "${ALL_UDIDS[@]}"; do
      if grep -q "$udid" "$report"; then matched=1; break; fi
    done
    if [ "$matched" = "1" ]; then
      OURS="${OURS}${report}"$'\n'
    else
      OTHER_REPORTS="${OTHER_REPORTS}${report}"$'\n'
    fi
  done <<< "$CRASH_REPORTS"
  CRASH_REPORTS="${OURS%$'\n'}"
  if [ -n "$OTHER_REPORTS" ]; then
    echo "Ignoring $(printf '%s' "$OTHER_REPORTS" | grep -c .) crash report(s) from other simulators on this Mac."
  fi
fi
if [ -n "$CRASH_REPORTS" ]; then
  echo "::error::Detected TarotApple crash report(s) during UI smoke tests:" >&2
  printf '%s\n' "$CRASH_REPORTS" >&2
  FAIL=1
else
  echo "Crash report audit clean: 0 new .ips crash reports."
fi

exit "$FAIL"
