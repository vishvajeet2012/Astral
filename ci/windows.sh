#!/usr/bin/env bash
set -euo pipefail
out="$RUNNER_TEMP/windows"
mkdir -p "$out"
godot --headless --path . --export-release "Windows Desktop" "$out/The Last Ember.exe"
test -s "$out/The Last Ember.exe"
test -s "$out/The Last Ember.pck"
file "$out/The Last Ember.exe" | grep -F 'PE32+'
godot --headless --main-pack "$out/The Last Ember.pck" -- --check-maps 2>&1 | tee "$RUNNER_TEMP/pack.log"
grep -Fq 'PASS packaged rooms 38' "$RUNNER_TEMP/pack.log"
cp README.md "$out/"
mkdir -p "$out/docs"
cp docs/{GODOT-LICENSE.txt,LICENSE-Cinzel.txt,AUDIO.md,AUDIO_TODO.md,VERIFICATION.md,DECISIONS.md} "$out/docs/"
(cd "$out" && sha256sum ./*.exe ./*.pck > SHA256SUMS.txt)
