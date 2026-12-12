#!/usr/bin/env bash
# Renders 繁體中文 App Store screenshots on a 6.9" iPhone and a 13" iPad Simulator and sorts them into
# <out>/<ASC screenshotDisplayType>/NN-name.png for ci/asc_app_store_release.rb screenshots.
#   bash ci/capture_app_store_screenshots.sh <out-dir>
#   bash ci/capture_app_store_screenshots.sh --self-test
set -euo pipefail

display_type_for_size() {
  case "$1" in
    1320x2868|1290x2796) echo "APP_IPHONE_67" ;;
    2064x2752|2048x2732) echo "APP_IPAD_PRO_3GEN_129" ;;
    *) echo "" ;;
  esac
}

if [ "${1:-}" = "--self-test" ]; then
  [ "$(display_type_for_size 1320x2868)" = "APP_IPHONE_67" ] || { echo "self-test: iPhone 6.9 mapping" >&2; exit 1; }
  [ "$(display_type_for_size 2064x2752)" = "APP_IPAD_PRO_3GEN_129" ] || { echo "self-test: iPad 13 mapping" >&2; exit 1; }
  [ -z "$(display_type_for_size 1179x2556)" ] || { echo "self-test: 6.1 must be rejected" >&2; exit 1; }
  echo "capture_app_store_screenshots self-test passed"
  exit 0
fi

OUT_DIR="${1:?usage: capture_app_store_screenshots.sh <out-dir>}"
DERIVED_DATA="${TAROT_DERIVED_DATA_ROOT:-DerivedData}/appstore-shots"
RAW_DIR="${OUT_DIR}/raw"
mkdir -p "$RAW_DIR"

ruby ci/generate_project.rb

# Newest iOS runtime and the largest current iPhone / iPad device types it supports.
read -r RUNTIME IPHONE_TYPE IPAD_TYPE < <(xcrun simctl list -j runtimes devicetypes | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
rts = [r for r in d["runtimes"] if r.get("platform") == "iOS" and r.get("isAvailable")]
rts.sort(key=lambda r: [int(x) for x in r["version"].split(".")])
rt = rts[-1]
supported = {t["identifier"] for t in rt.get("supportedDeviceTypes", [])}
types = [t for t in d["devicetypes"] if t["identifier"] in supported]
def pick(pred):
    c = [t for t in types if pred(t["name"])]
    return c[-1]["identifier"] if c else ""
iphone = pick(lambda n: n.startswith("iPhone") and n.endswith("Pro Max"))
ipad = pick(lambda n: n.startswith("iPad Pro") and "13-inch" in n)
print(rt["identifier"], iphone, ipad)
')
echo "Runtime=$RUNTIME iPhone=$IPHONE_TYPE iPad=$IPAD_TYPE"
[ -n "$IPHONE_TYPE" ] && [ -n "$IPAD_TYPE" ] || { echo "::error::No 6.9\" iPhone or 13\" iPad Simulator type available" >&2; exit 1; }

IPHONE_UDID="$(xcrun simctl create "appstore-iphone" "$IPHONE_TYPE" "$RUNTIME")"
IPAD_UDID="$(xcrun simctl create "appstore-ipad" "$IPAD_TYPE" "$RUNTIME")"
cleanup() {
  for udid in "$IPHONE_UDID" "$IPAD_UDID"; do
    xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
    xcrun simctl delete "$udid" >/dev/null 2>&1 || true
  done
}
trap cleanup EXIT

COMMON=(-project TarotApple.xcodeproj -scheme TarotApple -derivedDataPath "$DERIVED_DATA")
if [ -n "${CLONED_SOURCE_PACKAGES_DIR:-}" ]; then
  COMMON+=(-clonedSourcePackagesDirPath "$CLONED_SOURCE_PACKAGES_DIR")
fi

xcodebuild build-for-testing "${COMMON[@]}" \
  -destination "id=$IPHONE_UDID" \
  -skipPackagePluginValidation -skipMacroValidation -enableCodeCoverage NO \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" COMPILER_INDEX_STORE_ENABLE=NO DEBUG_INFORMATION_FORMAT=dwarf

for pair in "iphone:$IPHONE_UDID" "ipad:$IPAD_UDID"; do
  label="${pair%%:*}"
  udid="${pair#*:}"
  xcrun simctl boot "$udid" || true
  xcrun simctl bootstatus "$udid" -b
  xcrun simctl ui "$udid" appearance dark || true
  xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 \
    --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100 || true
  mkdir -p "$RAW_DIR/$label"
  status=0
  TEST_RUNNER_TAROT_APPSTORE_SCREENSHOT_DIR="$RAW_DIR/$label" xcodebuild test-without-building "${COMMON[@]}" \
    -destination "id=$udid" \
    -only-testing:TarotAppleUITests/AppStoreScreenshotTests \
    -resultBundlePath "$OUT_DIR/$label.xcresult" || status=$?
  if [ "$status" -ne 0 ]; then
    echo "::error::Screenshot run failed on $label ($status)" >&2
    exit "$status"
  fi
  xcrun simctl shutdown "$udid" || true
done

count=0
for png in "$RAW_DIR"/*/*.png; do
  [ -f "$png" ] || continue
  w="$(sips -g pixelWidth "$png" | awk '/pixelWidth/ {print $2}')"
  h="$(sips -g pixelHeight "$png" | awk '/pixelHeight/ {print $2}')"
  type="$(display_type_for_size "${w}x${h}")"
  if [ -z "$type" ]; then
    echo "::error::$png is ${w}x${h}, not an accepted App Store size" >&2
    exit 1
  fi
  mkdir -p "$OUT_DIR/$type"
  # App Store rejects alpha channels; flatten to RGB.
  sips -s format jpeg "$png" --out "${png%.png}.jpg" >/dev/null
  sips -s format png "${png%.png}.jpg" --out "$OUT_DIR/$type/$(basename "$png")" >/dev/null
  count=$((count + 1))
done
rm -rf "$RAW_DIR"
echo "Prepared $count App Store screenshots:"
find "$OUT_DIR" -name '*.png' | sort
[ "$count" -gt 0 ]
