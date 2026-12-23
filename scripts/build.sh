#!/usr/bin/env bash
set -euo pipefail
mkdir -p build
: "${ANDROID_HOME:?Provide an Android SDK with platform-tools and build-tools}"
: "${JAVA_HOME:?Provide a JDK}"
config="${XDG_CONFIG_HOME:-$HOME/.config}/godot/editor_settings-4.7.tres"
mkdir -p "$(dirname "$config")"
if ! test -s "$config"; then
  printf '%s\n' '[gd_resource type="EditorSettings" format=3]' '' '[resource]' > "$config"
fi
printf '\nexport/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\n' "$ANDROID_HOME" "$JAVA_HOME" >> "$config"
keyfile="${OML_TEST_KEY:-${RUNNER_TEMP:-$HOME}/oml-debug.keystore}"
if ! test -f "$keyfile"; then
  if test -n "${ANDROID_TEST_KEYSTORE:-}"; then
    echo "$ANDROID_TEST_KEYSTORE" | base64 --decode > "$keyfile"
  else
    keytool -genkeypair -keystore "$keyfile" -storepass android -alias androiddebugkey -keypass android \
      -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Android Debug,O=Android,C=US'
  fi
fi
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$keyfile"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
godot --headless --export-release Android "$PWD/build/OneMillionLeft.apk"
tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
"$tools/apksigner" verify --verbose build/OneMillionLeft.apk
"$tools/aapt" dump permissions build/OneMillionLeft.apk > build/permissions.txt
if grep -q 'android.permission.INTERNET' build/permissions.txt; then exit 1; fi
godot --headless --export-release Windows "$PWD/build/OneMillionLeft.exe"
file build/OneMillionLeft.exe | grep -q 'PE32+'
test -s build/OneMillionLeft.apk && test -s build/OneMillionLeft.exe
(cd build && sha256sum OneMillionLeft.apk OneMillionLeft.exe > SHA256SUMS)
