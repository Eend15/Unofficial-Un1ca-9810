#!/usr/bin/env bash
# Regenerates ../smali/Bootstrap*.smali (the SystemUI side of the island) from Bootstrap.java.
# Needs javac, the Android SDK (android-36, build-tools 36.0.0) and apktool.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_SDK:-$HOME/android-sdk}"
BT="$SDK/build-tools/36.0.0"
JAR="$SDK/platforms/android-36/android.jar"
APKTOOL="${APKTOOL:-apktool}"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT

mkdir -p "$W/classes" "$W/dex"
javac -source 8 -target 8 -nowarn -cp "$JAR" -d "$W/classes" "$HERE/Bootstrap.java"
"$BT/d8" --release --min-api 28 --lib "$JAR" --output "$W/dex" $(find "$W/classes" -name '*.class')
(cd "$W/dex" && zip -q "$W/bootstrap.jar" classes.dex)
"$APKTOOL" d -f -o "$W/out" "$W/bootstrap.jar" > /dev/null

DEST="$HERE/../smali"
mkdir -p "$DEST"
rm -f "$DEST"/Bootstrap*.smali
cp "$W"/out/smali/io/mesalabs/unica/dynamicisland/Bootstrap*.smali "$DEST/"
ls "$DEST"/Bootstrap*.smali
