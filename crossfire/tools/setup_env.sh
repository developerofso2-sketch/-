#!/usr/bin/env bash
# Restores the CROSSFIRE toolchain in a fresh cloud container (idempotent).
# Godot 4.7.2 + export templates, Android SDK (platform 35, build-tools 35.0.1, NDK r28b),
# debug keystore, Godot editor settings, gamedev-skills plugin.  ~3-5 min cold.
set -euo pipefail
GV=4.7.2
GODOT_DIR=/opt/godot
SDK=/opt/android/sdk
TPL=~/.local/share/godot/export_templates/${GV}.stable

if ! command -v godot >/dev/null || ! godot --headless --version 2>/dev/null | grep -q "^${GV}"; then
  mkdir -p $GODOT_DIR && cd $GODOT_DIR
  curl -sL -o g.zip https://github.com/godotengine/godot/releases/download/${GV}-stable/Godot_v${GV}-stable_linux.x86_64.zip
  unzip -oq g.zip && rm g.zip
  ln -sf $GODOT_DIR/Godot_v${GV}-stable_linux.x86_64 /usr/local/bin/godot
fi
if [ ! -f "$TPL/android_debug.apk" ]; then
  mkdir -p "$TPL" /tmp/tplx
  curl -sL -o /tmp/tpl.tpz https://github.com/godotengine/godot/releases/download/${GV}-stable/Godot_v${GV}-stable_export_templates.tpz
  unzip -oq /tmp/tpl.tpz -d /tmp/tplx && cp -r /tmp/tplx/templates/* "$TPL/" && rm -rf /tmp/tpl.tpz /tmp/tplx
fi
if [ ! -d "$SDK/build-tools/35.0.1" ]; then
  mkdir -p /opt/android && cd /opt/android
  curl -sL -o clt.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -oq clt.zip && rm clt.zip && mkdir -p $SDK/cmdline-tools && rm -rf $SDK/cmdline-tools/latest && mv cmdline-tools $SDK/cmdline-tools/latest
  yes | $SDK/cmdline-tools/latest/bin/sdkmanager --sdk_root=$SDK --licenses >/dev/null
  $SDK/cmdline-tools/latest/bin/sdkmanager --sdk_root=$SDK "platform-tools" "build-tools;35.0.1" "platforms;android-35" "ndk;28.1.13356709" >/dev/null
fi
mkdir -p ~/.android
[ -f ~/.android/debug.keystore ] || keytool -genkeypair -keystore ~/.android/debug.keystore -storepass android \
  -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
JH=$(dirname "$(dirname "$(readlink -f "$(which java)")")")
mkdir -p ~/.config/godot
cat > ~/.config/godot/editor_settings-4.7.tres <<EOT
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$SDK"
export/android/java_sdk_path = "$JH"
export/android/debug_keystore = "$HOME/.android/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOT
if command -v claude >/dev/null; then
  claude plugin marketplace add gamedev-skills/awesome-gamedev-agent-skills >/dev/null 2>&1 || true
  claude plugin install gamedev@awesome-gamedev-agent-skills >/dev/null 2>&1 || true
fi
cd "$(dirname "$0")/.." && godot --headless --path . --import >/dev/null 2>&1 || true
echo "CROSSFIRE toolchain ready: $(godot --headless --version)"
