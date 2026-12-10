#!/usr/bin/env bash
# Verify a built release APK before distribution.
set -euo pipefail
cd "$(dirname "$0")/.."
APK="${1:-build/app/outputs/flutter-apk/app-release.apk}"
[ -f "$APK" ] || { echo "Missing APK: $APK" >&2; exit 1; }

source .envrc 2>/dev/null || true
APKSIGNER="$(find "${ANDROID_HOME:-$HOME/tools/android-sdk}/build-tools" -type f -name apksigner | sort -V | tail -1)"
[ -x "$APKSIGNER" ] || { echo "apksigner not found" >&2; exit 1; }

"$APKSIGNER" verify --verbose --print-certs "$APK" > /tmp/muroqib-apksigner.txt
if grep -q "CN=Android Debug" /tmp/muroqib-apksigner.txt; then
  echo "ERROR: APK is debug-signed" >&2
  exit 1
fi

EXPECTED_PACKAGE="com.muroqib.ai"
EXPECTED_ACTIVITY="com.muroqib.ai.MainActivity"
AAPT="$(find "${ANDROID_HOME:-$HOME/tools/android-sdk}/build-tools" -type f -name aapt | sort -V | tail -1)"
DUMP="$($AAPT dump badging "$APK")"
echo "$DUMP" | grep -q "package: name='$EXPECTED_PACKAGE'" || { echo "ERROR: wrong package" >&2; exit 1; }
echo "$DUMP" | grep -q "launchable-activity: name='$EXPECTED_ACTIVITY'" || { echo "ERROR: wrong launcher activity" >&2; exit 1; }

unzip -l "$APK" > /tmp/muroqib-apk-contents.txt
 grep -q 'assets/flutter_assets/assets/quran/quran.db' /tmp/muroqib-apk-contents.txt || { echo "ERROR: quran.db missing" >&2; exit 1; }
grep -q 'assets/flutter_assets/assets/fonts/AmiriQuran.ttf' /tmp/muroqib-apk-contents.txt || { echo "ERROR: AmiriQuran missing" >&2; exit 1; }
grep -q 'assets/flutter_assets/assets/fonts/PlusJakartaSans.ttf' /tmp/muroqib-apk-contents.txt || { echo "ERROR: PlusJakartaSans missing" >&2; exit 1; }
# Android resource XML is compiled into resources.arsc, so verify its source
# resources and the resolved launcher activity instead of searching the ZIP.
[ -f android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml ] || {
  echo "ERROR: adaptive icon source missing" >&2
  exit 1
}
[ -f android/app/src/main/res/drawable/ic_muroqib_foreground.xml ] || {
  echo "ERROR: icon foreground source missing" >&2
  exit 1
}

sha256sum "$APK"
echo "Release APK verification passed: $APK"
