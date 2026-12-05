#!/system/bin/sh
# The vendor namespace searches /vendor/lib but not its private runtime directory.
# Add the 32-bit runtime paths before HAL services start. The existing /vendor
# permitted path already covers these directories.
#
# awk rewrites the file itself, in init's domain: toybox tools (cat, cp, rm) run in
# the toolbox domain, which may not write /linkerconfig under Enforcing. awk reads
# the whole file first and only opens it for writing once the edit is known to
# apply, so a failure leaves the generated config untouched.
CONFIG="${1:-/linkerconfig/ld.config.txt}"
BASE_PATH='namespace.default.search.paths += /vendor/${LIB}'
RUNTIME_PATH='namespace.default.search.paths += /vendor/${LIB}/runtime32'
OMX_PATH='namespace.default.search.paths += /vendor/${LIB}/runtime32/omx'

attempt=0
while [ ! -s "$CONFIG" ] && [ "$attempt" -lt 30 ]; do
    sleep 1
    attempt=$((attempt + 1))
done
[ -s "$CONFIG" ] || exit 1

/system/bin/awk -v base="$BASE_PATH" -v runtime="$RUNTIME_PATH" -v omx="$OMX_PATH" -v dst="$CONFIG" '
    { line[NR] = $0 }
    $0 == runtime { have_runtime = 1 }
    $0 == omx { have_omx = 1 }
    END {
        if (have_runtime && have_omx) exit 0
        n = 0
        for (i = 1; i <= NR; i++) {
            if (line[i] == "[vendor]") in_vendor = 1
            else if (in_vendor && line[i] ~ /^\[/) in_vendor = 0
            out[++n] = line[i]
            if (in_vendor && line[i] == base) {
                if (!have_omx) out[++n] = omx
                if (!have_runtime) out[++n] = runtime
                inserted = 1
            }
        }
        if (!inserted) exit 1
        for (i = 1; i <= n; i++) print out[i] > dst
        close(dst)
    }
' "$CONFIG"
