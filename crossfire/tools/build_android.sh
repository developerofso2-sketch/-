#!/usr/bin/env bash
# Builds the signed debug APK: build/android/crossfire-stage01-debug.apk
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/android
godot --headless --path . --import >/dev/null 2>&1 || true
godot --headless --path . --export-debug "Android" build/android/crossfire-stage01-debug.apk
/opt/android/sdk/build-tools/35.0.1/apksigner verify build/android/crossfire-stage01-debug.apk && echo "APK OK: $(du -h build/android/crossfire-stage01-debug.apk | cut -f1)"
