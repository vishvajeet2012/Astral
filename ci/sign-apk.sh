#!/usr/bin/env bash
# Use a temporary, private directory and pass passwords by environment variable.
set -euo pipefail
umask 077
tools="$ANDROID_HOME/build-tools/36.0.0"
export PATH="$JAVA_HOME/bin:$PATH"
tmp=$(mktemp -d "$RUNNER_TEMP/keystore.XXXXXXXX")
store="$tmp/key.jks"
trap 'rm -f "$store"; rmdir "$tmp"' EXIT
case "$1" in
  production)
    : "${ANDROID_KEYSTORE_BASE64:?Missing keystore}" "${ANDROID_KEY_ALIAS:?Missing alias}" "${ANDROID_KEYSTORE_PASSWORD:?Missing store password}"
    export ANDROID_KEY_PASSWORD="${ANDROID_KEY_PASSWORD:-$ANDROID_KEYSTORE_PASSWORD}"
    printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$store"
    unset ANDROID_KEYSTORE_BASE64
    ;;
  test)
    export ANDROID_KEY_ALIAS=preview
    ANDROID_KEYSTORE_PASSWORD=$(openssl rand -hex 24)
    export ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_PASSWORD="$ANDROID_KEYSTORE_PASSWORD"
    keytool -genkeypair -keystore "$store" -storepass:env ANDROID_KEYSTORE_PASSWORD \
      -alias "$ANDROID_KEY_ALIAS" -keypass:env ANDROID_KEY_PASSWORD -dname "CN=Asterfall Temporary Test" \
      -keyalg RSA -keysize 2048 -validity 365 -noprompt
    ;;
  *) exit 2 ;;
esac
out="$RUNNER_TEMP/android"
mkdir -p "$out"
apk="$out/LastEmber-$1.apk"
"$tools/apksigner" sign --ks "$store" --ks-key-alias "$ANDROID_KEY_ALIAS" \
  --ks-pass env:ANDROID_KEYSTORE_PASSWORD --key-pass env:ANDROID_KEY_PASSWORD \
  --v4-signing-enabled false --out "$apk" "$RUNNER_TEMP/aligned.apk"
"$tools/apksigner" verify --verbose --print-certs "$apk" | tee "$RUNNER_TEMP/signature.log"
if [[ $1 == production ]] && grep -Eqi 'CN=(Android Debug|Asterfall Temporary Test)' "$RUNNER_TEMP/signature.log"; then
  echo 'Refusing a debug or test certificate for production' >&2
  exit 1
fi
"$tools/zipalign" -c -P 16 4 "$apk"
(cd "$out" && sha256sum "LastEmber-$1.apk" > SHA256SUMS.txt)
