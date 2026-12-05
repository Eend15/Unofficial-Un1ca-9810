#!/usr/bin/env bash
# Regenerates ../bridge/NfcLegacyBridge*.smali from the Java source.
# Needs javac, the Android SDK (android-36, build-tools 36.0.0) and apktool.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_SDK:-$HOME/android-sdk}"
BT="$SDK/build-tools/36.0.0"
JAR="$SDK/platforms/android-36/android.jar"
APKTOOL="${APKTOOL:-apktool}"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT

mkdir -p "$W/stubs" "$W/classes" "$W/dex"
javac -source 8 -target 8 -nowarn -cp "$JAR" -d "$W/stubs" "$HERE"/stubs/android/os/*.java
javac -source 8 -target 8 -nowarn -cp "$JAR:$W/stubs" -d "$W/classes" \
    "$HERE"/com/samsung/android/app/ledcover/common/*.java
"$BT/d8" --release --min-api 28 --lib "$JAR" --classpath "$W/stubs" --output "$W/dex" \
    $(find "$W/classes" -name '*.class')
(cd "$W/dex" && zip -q "$W/bridge.jar" classes.dex)
"$APKTOOL" d -f -o "$W/out" "$W/bridge.jar" > /dev/null

DEST="$HERE/../bridge"
rm -f "$DEST"/NfcLegacyBridge*.smali
cp "$W"/out/smali/com/samsung/android/app/ledcover/common/NfcLegacyBridge*.smali "$DEST/"
ls "$DEST"/NfcLegacyBridge*.smali
