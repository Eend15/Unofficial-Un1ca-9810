#!/system/bin/sh
# The vendor namespace searches /vendor/lib but not its private runtime directory.
# Add the 32-bit runtime paths before HAL services start. The existing /vendor
# permitted path already covers these directories.
CONFIG="${1:-/linkerconfig/ld.config.txt}"
TEMP="${CONFIG}.un1ca"
BASE_PATH='namespace.default.search.paths += /vendor/${LIB}'
RUNTIME_PATH='namespace.default.search.paths += /vendor/${LIB}/runtime32'
OMX_PATH='namespace.default.search.paths += /vendor/${LIB}/runtime32/omx'

attempt=0
while [ ! -s "$CONFIG" ] && [ "$attempt" -lt 30 ]; do
    sleep 1
    attempt=$((attempt + 1))
done
[ -s "$CONFIG" ] || exit 1

ADD_RUNTIME=1
ADD_OMX=1
grep -Fqx "$RUNTIME_PATH" "$CONFIG" && ADD_RUNTIME=0
grep -Fqx "$OMX_PATH" "$CONFIG" && ADD_OMX=0
[ "$ADD_RUNTIME" -eq 0 ] && [ "$ADD_OMX" -eq 0 ] && exit 0

grep -Fqx "$BASE_PATH" "$CONFIG" || exit 1
/system/bin/awk -v base="$BASE_PATH" -v runtime="$RUNTIME_PATH" -v omx="$OMX_PATH" \
    -v add_runtime="$ADD_RUNTIME" -v add_omx="$ADD_OMX" '
    $0 == "[vendor]" { in_vendor = 1; print; next }
    in_vendor && /^\[/ { in_vendor = 0 }
    in_vendor && $0 == base {
        print
        if (add_omx) print omx
        if (add_runtime) print runtime
        inserted = 1
        next
    }
    { print }
    END { if (!inserted) exit 1 }
' "$CONFIG" > "$TEMP" || { /system/bin/rm -f "$TEMP"; exit 1; }
/system/bin/cat "$TEMP" > "$CONFIG" || { /system/bin/rm -f "$TEMP"; exit 1; }
/system/bin/rm -f "$TEMP"
