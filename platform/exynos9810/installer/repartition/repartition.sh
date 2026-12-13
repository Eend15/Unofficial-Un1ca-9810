#!/sbin/sh

SELF_DIR="$(dirname "$0")"
DISK=/dev/block/sda

find_sgdisk()
{
    for bin in "$SELF_DIR/sgdisk" /system/bin/sgdisk /sbin/sgdisk /tmp/sgdisk; do
        if [ -x "$bin" ] && "$bin" --version >/dev/null 2>&1; then
            echo "$bin"
            return 0
        fi
    done

    return 1
}

SGDISK="$(find_sgdisk)" || {
    echo "E9810: sgdisk binary not found"
    exit 1
}

# $2: empty = make room for the images, keeping data when possible;
# "reclaim" = always rebuild the whole layout (erases data);
# "check" = change nothing, only print reclaimable_mib=<space a rebuild returns to data>.
MODE="${2:-}"

case "$1" in
    crownlte)
        odmsize=860
        cachesize=520
        ;;
    starlte|star2lte|"")
        odmsize=700
        cachesize=600
        ;;
    *)
        echo "E9810: unsupported target $1"
        exit 1
        ;;
esac
# EROFS releases use the common Exynos9810 community layout (VENDOR 725, ODM 700
# (Note9 860), CACHE 600 (Note9 520) MiB, the partition order unchanged), with SYSTEM
# 7000 instead of its 6700: One UI 9 system images are larger than 6700 MiB. Phones
# on that layout only get SYSTEM grown, out of HIDDEN, with data kept. Uncompressed
# ext4 test builds need the large layout.
FS_TYPE="$(sed -n 's/^fs_type=//p' "$SELF_DIR/fs_type.prop" 2>/dev/null)"
if [ "$FS_TYPE" = "erofs" ]; then
    systemsize=7000
    vendorsize=725
else
    systemsize=10800
    vendorsize=1300
fi

# Keep the sizes above whenever the image (size written at build time) fits;
# only an image that does not fit grows its partition, to the image size rounded
# up to 64 MiB plus 128 MiB headroom for updates.
fit_image()
{
    image_mib="$(sed -n "s/^$1_min_mib=//p" "$SELF_DIR/fs_type.prop" 2>/dev/null)"
    if [ -n "$image_mib" ] && [ "$image_mib" -gt "$2" ]; then
        echo $(( (image_mib + 63) / 64 * 64 + 128 ))
        return
    fi
    echo "$2"
}
systemsize="$(fit_image system "$systemsize")"
vendorsize="$(fit_image vendor "$vendorsize")"
odmsize="$(fit_image odm "$odmsize")"
[ "$MODE" = "check" ] || echo "E9810: new layout: system ${systemsize}MiB, vendor ${vendorsize}MiB, odm ${odmsize}MiB, cache ${cachesize}MiB"

TABLE_RAW="$("$SGDISK" --print "$DISK")"
sector="$(echo "$TABLE_RAW" | sed -n 's/^Sector size (logical[^:]*): \([0-9]*\).*/\1/p')"
last_usable="$(echo "$TABLE_RAW" | sed -n 's/.*last usable sector is \([0-9]*\).*/\1/p')"
case "$sector:$last_usable" in
    :*|*:|*[!0-9:]*) echo "E9810: cannot read the partition table"; exit 1 ;;
esac
spm=$((1048576 / sector))
# number, first sector, last sector, name
table="$(echo "$TABLE_RAW" | awk '$1 ~ /^[0-9]+$/ && NF >= 7 { print $1, $2, $3, $NF }')"
diskcode="$(echo "$TABLE_RAW" | awk '$NF == "SYSTEM" { print $6; exit }')"
field() { echo "$table" | awk -v n="$1" -v f="$2" '$4 == n { print $f; exit }'; }
sectors_of() { echo $(( $(field "$1" 3) - $(field "$1" 2) + 1 )); }
# Every partition keeps its number, so recovery's by-name links stay valid.
add()
{
    plan="$plan --new=$(field "$1" 1):$next:$((next + $2 - 1)) --typecode=$(field "$1" 1):$diskcode --change-name=$(field "$1" 1):$1"
    next=$((next + $2))
}

for name in SYSTEM USERDATA CACHE; do
    if [ -z "$(field "$name" 1)" ] || [ -z "$diskcode" ]; then
        echo "E9810: required partition metadata missing"
        exit 1
    fi
done

# Dirty flash must keep working, so first try to resize without touching USERDATA:
# everything between the start of SYSTEM and the start of USERDATA is rewritten or
# formatted by the installer anyway. HIDDEN (preload, formatted after the install)
# gives up the room, OMR and CP_DEBUG keep their size. Exit 3 means data was kept.
HIDDEN_MIN_MIB=32
resize_keep_data()
{
    sys_start="$(field SYSTEM 2)"
    data_start="$(field USERDATA 2)"
    data_end="$(field USERDATA 3)"
    [ -n "$sys_start" ] && [ -n "$data_start" ] && [ "$data_start" -gt "$sys_start" ] || return 1

    # Only the known partitions may sit in the range, and none may cross its edges.
    in_range="$(echo "$table" | awk -v a="$sys_start" -v b="$data_start" '$2 >= a && $2 < b { print $4 }')"
    crossing="$(echo "$table" | awk -v a="$sys_start" -v b="$data_start" '($2 < a && $3 >= a) || ($2 < b && $3 >= b && $4 != "USERDATA") { print $4 }')"
    [ -z "$crossing" ] || { echo "E9810: $crossing crosses the system/data range"; return 1; }
    has_vendor=0 has_cache=0 has_odm=0 has_hidden=0 has_omr=0 has_cpdebug=0
    for name in $in_range; do
        case "$name" in
            SYSTEM) ;;
            VENDOR) has_vendor=1 ;;
            CACHE) has_cache=1 ;;
            ODM) has_odm=1 ;;
            HIDDEN) has_hidden=1 ;;
            OMR) has_omr=1 ;;
            CP_DEBUG) has_cpdebug=1 ;;
            *) echo "E9810: unexpected partition $name before USERDATA"; return 1 ;;
        esac
    done
    [ "$has_vendor" -eq 1 ] && [ "$has_cache" -eq 1 ] || return 1

    omr_sec=0; [ "$has_omr" -eq 1 ] && omr_sec="$(sectors_of OMR)"
    cpd_sec=0; [ "$has_cpdebug" -eq 1 ] && cpd_sec="$(sectors_of CP_DEBUG)"
    odm_mib=0; [ "$has_odm" -eq 1 ] && odm_mib="$odmsize"
    hidden_min=0; [ "$has_hidden" -eq 1 ] && hidden_min=$((HIDDEN_MIN_MIB * spm))
    fixed=$(( (systemsize + vendorsize + odm_mib + cachesize) * spm ))
    room=$((data_start - sys_start))
    spare=$((room - fixed - omr_sec - cpd_sec - hidden_min))
    if [ "$spare" -lt 0 ]; then
        echo "E9810: only $((room / spm))MiB before USERDATA, need $(( (fixed + omr_sec + cpd_sec + hidden_min) / spm ))MiB"
        return 1
    fi

    # One sgdisk transaction with exact sector ranges, no realignment.
    set -- --set-alignment=1
    for name in $in_range; do
        set -- "$@" --delete="$(field "$name" 1)"
    done
    next="$sys_start"
    plan=""
    add SYSTEM $((systemsize * spm))
    add VENDOR $((vendorsize * spm))
    [ "$has_odm" -eq 1 ] && add ODM $((odm_mib * spm))
    add CACHE $((cachesize * spm))
    [ "$has_hidden" -eq 1 ] && add HIDDEN $((hidden_min + spare))
    [ "$has_omr" -eq 1 ] && add OMR "$omr_sec"
    [ "$has_cpdebug" -eq 1 ] && add CP_DEBUG "$cpd_sec"
    [ "$next" -le "$data_start" ] || return 1
    # shellcheck disable=SC2086
    set -- "$@" $plan

    # Dry run, and prove USERDATA keeps its exact sectors.
    after="$("$SGDISK" --pretend "$@" --print "$DISK" 2>/dev/null)" || { echo "E9810: invalid resize plan; disk unchanged"; return 1; }
    echo "$after" | awk -v s="$data_start" -v e="$data_end" '$1 ~ /^[0-9]+$/ && $NF == "USERDATA" && $2 == s && $3 == e { ok = 1 } END { exit !ok }' \
        || { echo "E9810: resize plan would move USERDATA; disk unchanged"; return 1; }
    "$SGDISK" --backup="$SELF_DIR/gpt-before-repartition.bin" "$DISK" >/dev/null 2>&1 \
        || { echo "E9810: cannot back up GPT; disk unchanged"; return 1; }
    "$SGDISK" "$@" "$DISK" || { echo "E9810: GPT write failed; backup: $SELF_DIR/gpt-before-repartition.bin"; exit 1; }
    echo "E9810: resized system/vendor, USERDATA untouched (hidden now $(( (hidden_min + spare) / spm ))MiB)"
    sync
    exit 3
}

# Full layout: every partition this ROM rewrites is laid out again from the first free
# sector after the partitions that stay. PRODUCT has to be part of it: it is not used
# (product is inside the system image), and leaving it in place between the old SYSTEM
# and USERDATA made sgdisk put SYSTEM behind it, which lost all space in front of it.
PRODUCT_MIB=8
DATA_MIN_MIB=8192
plan_full()
{
    sys_no="$(field SYSTEM 1)"
    sys_start="$(field SYSTEM 2)"
    rewrite=" SYSTEM CACHE USERDATA "
    [ -n "$(field VENDOR 1)" ] && rewrite="$rewrite VENDOR "
    for name in PRODUCT ODM HIDDEN OMR CP_DEBUG; do
        no="$(field "$name" 1)"
        [ -n "$no" ] || continue
        if [ "$no" -gt "$sys_no" ] || [ "$(field "$name" 2)" -gt "$sys_start" ]; then
            rewrite="$rewrite $name "
        fi
    done

    next="$(echo "$table" | awk -v r="$rewrite" 'index(r, " " $4 " ") == 0 && $3 >= m { m = $3 + 1 } END { print m + 0 }')"
    next=$(( (next + spm - 1) / spm * spm ))
    [ "$next" -gt 0 ] && [ "$next" -lt "$(field USERDATA 2)" ] || return 1

    plan="--set-alignment=1"
    for name in $rewrite; do
        plan="$plan --delete=$(field "$name" 1)"
    done
    add SYSTEM $((systemsize * spm))
    for name in VENDOR ODM CACHE PRODUCT HIDDEN OMR CP_DEBUG; do
        case "$rewrite" in *" $name "*) ;; *) continue ;; esac
        case "$name" in
            VENDOR) add VENDOR $((vendorsize * spm)) ;;
            ODM) add ODM $((odmsize * spm)) ;;
            CACHE) add CACHE $((cachesize * spm)) ;;
            PRODUCT) add PRODUCT $((PRODUCT_MIB * spm)) ;;
            HIDDEN) add HIDDEN $((HIDDEN_MIN_MIB * spm)) ;;
            *) add "$name" "$(sectors_of "$name")" ;;
        esac
    done
    [ $((last_usable - next)) -ge $((DATA_MIN_MIB * spm)) ] || return 1
    gain_mib=$(( ($(field USERDATA 2) - next) / spm ))
    add USERDATA $((last_usable - next + 1))
}

if [ "$MODE" = "check" ]; then
    plan_full || gain_mib=0
    echo "reclaimable_mib=$gain_mib"
    exit 0
fi

if [ "$MODE" != "reclaim" ]; then
    resize_keep_data
    echo "E9810: cannot resize without moving USERDATA; full repartition"
fi

plan_full || { echo "E9810: no valid layout for this partition table; disk unchanged"; exit 1; }

# Keep all changes in one sgdisk transaction, and execute the same geometry in memory
# first (--pretend) without writing.
# shellcheck disable=SC2086
set -- $plan
if ! "$SGDISK" --pretend "$@" "$DISK"; then
    echo "E9810: invalid repartition plan; disk unchanged"
    exit 1
fi
if ! "$SGDISK" --backup="$SELF_DIR/gpt-before-repartition.bin" "$DISK"; then
    echo "E9810: cannot back up GPT; disk unchanged"
    exit 1
fi
if ! "$SGDISK" "$@" "$DISK"; then
    echo "E9810: GPT write failed; backup: $SELF_DIR/gpt-before-repartition.bin"
    exit 1
fi

sync
exit 0
