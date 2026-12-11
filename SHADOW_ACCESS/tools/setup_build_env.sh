#!/usr/bin/env bash
# Installs everything needed to build the Android APK in a fresh Linux container:
# Godot 4.8 (editor + Android export templates), Android SDK (platform-tools, build-tools 36.1.0,
# platform 36), debug/release keystores. JDK 17+ must already exist (java -version).
set -euo pipefail
GODOT_VER=4.8
mkdir -p /opt/godot /opt/android-sdk/cmdline-tools ~/.local/share/godot/export_templates/${GODOT_VER}.stable /root/keys
if ! command -v godot >/dev/null; then
  curl -sL -o /tmp/godot.zip "https://downloads.godotengine.org/?version=${GODOT_VER}&flavor=stable&slug=linux.x86_64.zip"
  unzip -oq /tmp/godot.zip -d /opt/godot && rm /tmp/godot.zip
  ln -sf /opt/godot/Godot_v${GODOT_VER}-stable_linux.x86_64 /usr/local/bin/godot
fi
T=~/.local/share/godot/export_templates/${GODOT_VER}.stable
if [ ! -f "$T/android_release.apk" ]; then
  curl -sL -o /tmp/tpl.tpz "https://downloads.godotengine.org/?version=${GODOT_VER}&flavor=stable&slug=export_templates.tpz"
  unzip -oq /tmp/tpl.tpz 'templates/android*' 'templates/version.txt' -d /tmp/tpl && mv /tmp/tpl/templates/* "$T/" && rm -rf /tmp/tpl /tmp/tpl.tpz
fi
if [ ! -d /opt/android-sdk/build-tools/36.1.0 ]; then
  curl -sL -o /tmp/clt.zip https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip
  unzip -oq /tmp/clt.zip -d /opt/android-sdk/cmdline-tools && mv /opt/android-sdk/cmdline-tools/cmdline-tools /opt/android-sdk/cmdline-tools/latest && rm /tmp/clt.zip
  export ANDROID_HOME=/opt/android-sdk
  yes | /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager --licenses >/dev/null 2>&1 || true
  yes | /opt/android-sdk/cmdline-tools/latest/bin/sdkmanager "platform-tools" "build-tools;36.1.0" "platforms;android-36" >/dev/null
fi
cd /root/keys
[ -f debug.keystore ] || keytool -genkeypair -keystore debug.keystore -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"
[ -f release.keystore ] || keytool -genkeypair -keystore release.keystore -alias shadowaccess -keyalg RSA -keysize 2048 -validity 10000 -storepass shadowaccess -keypass shadowaccess -dname "CN=Shadow Access, O=Shadow Access, C=KZ"
# editor settings: SDK, JDK, debug keystore (created on first editor start if missing)
godot --headless --quit >/dev/null 2>&1 || true
ES=$(ls ~/.config/godot/editor_settings-*.tres | head -1)
JDK=$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")
sed -i "s#export/android/android_sdk_path = \".*\"#export/android/android_sdk_path = \"/opt/android-sdk\"#; s#export/android/java_sdk_path = \".*\"#export/android/java_sdk_path = \"$JDK\"#; s#export/android/debug_keystore = \".*\"#export/android/debug_keystore = \"/root/keys/debug.keystore\"#" "$ES"
echo "build environment ready"
