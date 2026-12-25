#!/usr/bin/env bash
# Export unsigned first. Only the signing step needs access to key material.
set -euo pipefail
tools="$ANDROID_HOME/build-tools/36.0.0"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
export XDG_CONFIG_HOME="$RUNNER_TEMP/asterfall-android-config"
mkdir -p "$XDG_CONFIG_HOME/godot"
cat > "$XDG_CONFIG_HOME/godot/editor_settings-4.7.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS

preset=export_presets.cfg
backup=$(mktemp)
cp "$preset" "$backup"
trap 'cp "$backup" "$preset"; rm -f "$backup"' EXIT
sed -i 's|^package/signed=true$|package/signed=false|' "$preset"
package=com.asterfall.lastember
case "$1" in
  production) ;;
  test)
    package+=.preview
    sed -i "s|^package/unique_name=.*|package/unique_name=\"$package\"|;s|^package/name=.*|package/name=\"The Last Ember Test\"|" "$preset"
    ;;
  *) exit 2 ;;
esac
raw="$RUNNER_TEMP/godot.apk"
aligned="$RUNNER_TEMP/aligned.apk"
godot --headless --path . --export-release Android "$raw"
"$tools/zipalign" -f -P 16 4 "$raw" "$aligned"
"$tools/aapt" dump badging "$aligned" > "$RUNNER_TEMP/badging.txt"
grep -F "package: name='$package'" "$RUNNER_TEMP/badging.txt"
grep -F "targetSdkVersion:'36'" "$RUNNER_TEMP/badging.txt"
if grep -q '^application-debuggable' "$RUNNER_TEMP/badging.txt"; then
  echo 'Refusing to ship a debuggable APK' >&2
  exit 1
fi
unzip -Z1 "$aligned" > "$RUNNER_TEMP/apk-files.txt"
grep -Fx 'lib/arm64-v8a/libgodot_android.so' "$RUNNER_TEMP/apk-files.txt"
grep -Fx 'lib/armeabi-v7a/libgodot_android.so' "$RUNNER_TEMP/apk-files.txt"
for room in levels/*.txt; do
  grep -Fxq "assets/$room" "$RUNNER_TEMP/apk-files.txt" || { echo "Missing $room"; exit 1; }
done
