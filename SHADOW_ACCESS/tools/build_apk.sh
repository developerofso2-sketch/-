#!/usr/bin/env bash
# Builds build/android/ShadowAccess.apk (release, arm64-v8a, signed) and verifies it.
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-/root/keys/release.keystore}
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-shadowaccess}
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-shadowaccess}
mkdir -p build/android
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --export-release "Android" build/android/ShadowAccess.apk 2>&1 | grep -E "DONE|ERROR|rror" || true
APK=build/android/ShadowAccess.apk
test -s "$APK" || { echo "APK missing"; exit 1; }
B=$(ls -d /opt/android-sdk/build-tools/* | tail -1)
"$B/apksigner" verify "$APK" && echo "signature OK"
"$B/aapt2" dump badging "$APK" | grep -E "^package|native-code|targetSdk"
ls -la "$APK"
