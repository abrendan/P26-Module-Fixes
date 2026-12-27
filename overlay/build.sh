#!/bin/sh
# Rebuild with Android SDK Build Tools and a local signing key. Never commit the key.
set -eu
cd "$(dirname "$0")"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
: "${ANDROID_JAR:?Set ANDROID_JAR to the platform android.jar}" "${KEYSTORE:?Set KEYSTORE to your local signing keystore}"
aapt2 compile --dir res -o "$t/res.zip"
aapt2 link --manifest AndroidManifest.xml -I "$ANDROID_JAR" -o "$t/raw.apk" "$t/res.zip"
zipalign -f 4 "$t/raw.apk" "$t/aligned.apk"
apksigner sign --ks "$KEYSTORE" --out "$t/signed.apk" "$t/aligned.apk"
apksigner verify "$t/signed.apk"
cp "$t/signed.apk" KeyboardSpace.apk
sha256sum KeyboardSpace.apk > SHA256SUMS
