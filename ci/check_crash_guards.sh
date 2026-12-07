#!/usr/bin/env bash
set -euo pipefail

# Static crash-safety & layout-stability gate enforced in CI on every PR.
# Catches iOS/macOS crashes & SwiftUI feedback loops before simulator or TestFlight runs:
#   1. Dictionary(uniqueKeysWithValues:) traps on duplicate IDs
#   2. Force-unwrapped kCFBooleanTrue!/kCFBooleanFalse! in Keychain/CF queries
#   3. Missing TCC privacy usage descriptions or ProMotion 120Hz key in iOS/macOS Info.plist
#   4. Invalid Info.plist XML syntax
#   5. Unscoped withAnimation(...repeatForever) inside Packages/ (causes SwiftUI layout loops)

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

FAILURES=0

fail() {
  echo "❌ [CRASH GUARD] $1" >&2
  FAILURES=$((FAILURES + 1))
}

echo "=== Running TarotApple Static Crash & Stability Guards ==="

# 1. Ban Dictionary(uniqueKeysWithValues:) in production Sources
if grep -rn "Dictionary(uniqueKeysWithValues:" Apps/Shared Apps/iOS/Sources Apps/macOS/Sources Packages/*/Sources 2>/dev/null; then
  fail "Found unsafe Dictionary(uniqueKeysWithValues:) in Sources — use Dictionary(..., uniquingKeysWith: { _, latest in latest })."
fi

# 2. Ban kCFBooleanTrue! / kCFBooleanFalse! force-unwraps
if grep -rnE "kCFBoolean(True|False)!" Packages Apps 2>/dev/null; then
  fail "Found force-unwrapped kCFBooleanTrue!/kCFBooleanFalse! — pass Swift Bool instead."
fi

# 3. Verify required TCC privacy keys exist in iOS & macOS Info.plist
for key in NSFaceIDUsageDescription NSCameraUsageDescription NSMicrophoneUsageDescription NSSpeechRecognitionUsageDescription NSPhotoLibraryUsageDescription; do
  if ! grep -q "<key>${key}</key>" Apps/iOS/Info.plist; then
    fail "Apps/iOS/Info.plist is missing required TCC privacy key: ${key}."
  fi
done

if ! grep -q "<key>CADisableMinimumFrameDurationOnPhone</key>" Apps/iOS/Info.plist; then
  fail "Apps/iOS/Info.plist is missing CADisableMinimumFrameDurationOnPhone (required for 120Hz ProMotion on iPhone Pro)."
fi

for key in NSMicrophoneUsageDescription NSSpeechRecognitionUsageDescription; do
  if ! grep -q "<key>${key}</key>" Apps/macOS/Info.plist; then
    fail "Apps/macOS/Info.plist is missing required TCC privacy key: ${key}."
  fi
done

# 4. Lint Info.plist files
for plist in Apps/iOS/Info.plist Apps/macOS/Info.plist; do
  if command -v plutil >/dev/null 2>&1; then
    if ! plutil -lint "$plist" >/dev/null; then
      fail "Invalid plist syntax: $plist"
    fi
  else
    if ! python3 -c 'import plistlib, sys; plistlib.load(open(sys.argv[1], "rb"))' "$plist" >/dev/null 2>&1; then
      fail "Invalid plist syntax: $plist"
    fi
  fi
done

# 5. Ban unscoped withAnimation(...repeatForever) inside Packages
if grep -rnE "withAnimation\(.*repeatForever" Packages/ 2>/dev/null; then
  fail "Found unscoped withAnimation(...repeatForever) — use scoped PhaseAnimator + .transaction { \$0.animation = nil }."
fi

if [ "$FAILURES" -gt 0 ]; then
  echo "❌ Crash & stability guard failed with $FAILURES violation(s)." >&2
  exit 1
fi

echo "✅ All static crash-safety & layout-stability guards passed."
