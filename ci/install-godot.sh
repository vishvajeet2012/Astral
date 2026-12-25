#!/usr/bin/env bash
# Run on a Linux x86_64 runner. Only extract this job's release templates.
set -euo pipefail

case "${1:-}" in
  windows) files=(templates/windows_release_x86_64.exe templates/windows_release_x86_64_console.exe) ;;
  android) files=(templates/android_release.apk) ;;
  *) echo "Usage: $0 windows|android" >&2; exit 2 ;;
esac

version=4.7.2
release="Godot_v${version}-stable"
editor="${release}_linux.x86_64"
templates="${release}_export_templates.tpz"
base="https://github.com/godotengine/godot-builds/releases/download/$version-stable"
destination="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$version.stable"
mkdir -p "$RUNNER_TEMP/ci-download" "$RUNNER_TEMP/bin" "$destination"
cd "$RUNNER_TEMP/ci-download"

# Pin the official SHA512-SUMS.txt entries alongside the version.
fetch() {
  local filename=$1 expected=$2
  if [[ ! -f "$filename" ]]; then
    curl --fail --location --silent --show-error --retry 4 --output "$filename" "$base/$filename"
  fi
  printf '%s  %s\n' "$expected" "$filename" | sha512sum --check -
}
fetch "$editor.zip" 9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65
fetch "$templates" ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079
unzip -qo "$editor.zip" "$editor"
install -m 755 "$editor" "$RUNNER_TEMP/bin/godot"
unzip -qjo "$templates" templates/version.txt "${files[@]}" -d "$destination"
test "$(cat "$destination/version.txt")" = "$version.stable"
"$RUNNER_TEMP/bin/godot" --version
echo "$RUNNER_TEMP/bin" >> "$GITHUB_PATH"
