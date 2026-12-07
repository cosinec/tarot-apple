#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Running TarotApple (星璃塔罗) engineering & crash-safety guards..."

# 1. Forbid Dictionary(uniqueKeysWithValues:) in production Sources/Apps (crashes via fatalError on duplicate IDs)
if grep -rn --include='*.swift' "Dictionary(uniqueKeysWithValues:" Apps/Shared Apps/iOS/Sources Apps/macOS/Sources Packages/*/Sources 2>/dev/null; then
  echo "ERROR: Found Dictionary(uniqueKeysWithValues:) in production code. Use Dictionary(..., uniquingKeysWith: { _, latest in latest }) instead." >&2
  exit 1
fi

# 2. Forbid dangerous force-unwraps / fatal traps in production Sources/Apps
if grep -rnE --include='*.swift' '(^|[^[:alnum:]_])(try!|as!|fatalError\(|preconditionFailure\()' Apps/Shared Apps/iOS/Sources Apps/macOS/Sources Packages/*/Sources 2>/dev/null; then
  echo "ERROR: Found force-unwrap or unconditional trap (try!, as!, fatalError, preconditionFailure) in production code." >&2
  exit 1
fi

# 3. Strict 4-layer SwiftPM DAG guard: TarotKit & TarotCore MUST NOT import SwiftUI
if grep -rn --include='*.swift' '^import SwiftUI' Packages/TarotKit/Sources Packages/TarotCore/Sources 2>/dev/null; then
  echo "ERROR: Domain/Core layers (TarotKit, TarotCore) must remain UI-framework-free and never import SwiftUI." >&2
  exit 1
fi

# 4. Dormant Capabilities Contract guard: TarotFeatureFlags.default must keep AI & Membership disabled
if ! grep -q "enableAIChat: false" Packages/TarotCore/Sources/TarotCore/TarotFeatureFlags.swift || \
   ! grep -q "enableMembership: false" Packages/TarotCore/Sources/TarotCore/TarotFeatureFlags.swift; then
  echo "ERROR: TarotFeatureFlags.default must keep enableAIChat=false and enableMembership=false by default." >&2
  exit 1
fi

# 5. Ensure iOS and macOS Info.plists declare required TCC privacy usage descriptions matching referenced Apple frameworks
IOS_PLIST="Apps/iOS/Info.plist"
MACOS_PLIST="Apps/macOS/Info.plist"
check_plist_key() {
  local plist_file="$1"
  local key="$2"
  local reason="$3"
  if ! grep -q "<key>${key}</key>" "$plist_file"; then
    echo "ERROR: ${plist_file} is missing required privacy key <key>${key}</key> (${reason})." >&2
    exit 1
  fi
}

if grep -rq --include='*.swift' 'LAContext' Apps/Shared Apps/iOS/Sources Packages/*/Sources; then
  check_plist_key "$IOS_PLIST" "NSFaceIDUsageDescription" "LAContext biometric authentication"
fi
if grep -rq --include='*.swift' 'AVAudioEngine' Apps/Shared Apps/iOS/Sources Apps/macOS/Sources Packages/*/Sources; then
  check_plist_key "$IOS_PLIST" "NSMicrophoneUsageDescription" "AVAudioEngine audio capture"
  check_plist_key "$MACOS_PLIST" "NSMicrophoneUsageDescription" "AVAudioEngine audio capture on macOS"
fi
if grep -rq --include='*.swift' 'SFSpeechRecognizer' Apps/Shared Apps/iOS/Sources Packages/*/Sources; then
  check_plist_key "$IOS_PLIST" "NSSpeechRecognitionUsageDescription" "SFSpeechRecognizer speech dictation"
fi
if grep -rq --include='*.swift' 'PhotosPicker' Apps/Shared Apps/iOS/Sources Packages/*/Sources; then
  check_plist_key "$IOS_PLIST" "NSPhotoLibraryUsageDescription" "PhotosPicker photo library access"
fi
if grep -rq --include='*.swift' 'AVCaptureDevice' Apps/Shared Apps/iOS/Sources Packages/*/Sources; then
  check_plist_key "$IOS_PLIST" "NSCameraUsageDescription" "AVCaptureDevice camera scanning"
fi

# 6. Validate plist XML well-formedness (plutil on macOS, python3 fallback on Linux runners)
for plist in Apps/iOS/Info.plist Apps/macOS/Info.plist ci/ExportOptions.plist; do
  if command -v plutil >/dev/null 2>&1; then
    plutil -lint "$plist" >/dev/null
  else
    python3 -c 'import plistlib, sys; plistlib.load(open(sys.argv[1], "rb"))' "$plist"
  fi
done

# 7. Guard against Swift 6.3–6.4 -O TaskGroup tuple miscompile (swiftlang/swift#93208)
if grep -rnE "with(Throwing)?TaskGroup[[:space:]]*\([[:space:]]*of:[[:space:]]*\(" Apps Packages/*/Sources 2>/dev/null; then
  echo "ERROR: Returning a tuple from withTaskGroup/withThrowingTaskGroup triggers Swift 6.3-6.4 -O LLVM DSE miscompile. Use a named Sendable struct instead." >&2
  exit 1
fi

# 8. Validate GitHub Actions workflow expressions (secrets.* is forbidden in step/job `if:` lines)
if ls .github/workflows/*.yml >/dev/null 2>&1; then
  if grep -rnE '^[[:space:]]*if:.*(^|[^[:alnum:]_])secrets\.' .github/workflows/*.yml 2>/dev/null; then
    echo "ERROR: GitHub Actions does not permit 'secrets.*' inside 'if:' expressions. Map the secret to 'env:' and test 'env.*' instead." >&2
    exit 1
  fi
  if command -v actionlint >/dev/null 2>&1; then
    actionlint .github/workflows/*.yml
  fi
fi

echo "All engineering & crash-safety guards passed."
