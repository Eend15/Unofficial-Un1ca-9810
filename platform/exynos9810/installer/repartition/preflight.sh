#!/sbin/sh

BLOCK=/dev/block/platform/11120000.ufs/by-name
TOLERANCE_MIB=16

detect_target()
{
    case "$1" in
        starlte|star2lte|crownlte)
            echo "$1"
            return
            ;;
    esac

    bootloader="$(getprop ro.boot.bootloader 2>/dev/null)"
    case "$bootloader" in
        *N960*|*N965*)
            echo crownlte
            ;;
        *G965*)
            echo star2lte
            ;;
        *)
            echo starlte
            ;;
    esac
}

size_mib_of()
{
    node="$1"
    sectors="$(blockdev --getsz "$node" 2>/dev/null)"
    [ -n "$sectors" ] || sectors="$(busybox blockdev --getsz "$node" 2>/dev/null)"
    if [ -z "$sectors" ]; then
        real="$(readlink -f "$node" 2>/dev/null)"
        dev="$(basename "$real" 2>/dev/null)"
        sectors="$(cat "/sys/class/block/$dev/size" 2>/dev/null)"
    fi
    [ -n "$sectors" ] || return 1
    echo $((sectors / 2048))
}

check_partition()
{
    name="$1"
    required_mib="$2"
    node="$BLOCK/$name"

    if [ ! -e "$node" ]; then
        echo "E9810: missing $name partition"
        return 1
    fi

    actual_mib="$(size_mib_of "$node")" || {
        # Unknown is not "too small": never repartition (and wipe) on a
        # size we could not read.
        echo "E9810: cannot read $name partition size"
        return 2
    }

    minimum_mib=$((required_mib - TOLERANCE_MIB))
    if [ "$actual_mib" -lt "$minimum_mib" ]; then
        echo "E9810: $name is too small: ${actual_mib}MiB < ${required_mib}MiB"
        return 1
    fi
    # The image itself must fit completely; no tolerance here, a cut-off image
    # does not boot.
    if [ "$actual_mib" -lt "${3:-0}" ]; then
        echo "E9810: $name is too small for this ROM: ${actual_mib}MiB < ${3}MiB image"
        return 1
    fi

    echo "E9810: $name ok: ${actual_mib}MiB"
    return 0
}

target="$(detect_target "$1")"
# Minimum sizes for zips that do not record their image sizes. ext4 test builds are
# uncompressed and need the large layout; EROFS releases need SYSTEM 7000 and
# VENDOR 725 (the common Exynos9810 community layout has SYSTEM 6700).
PROP="$(dirname "$0")/fs_type.prop"
FS_TYPE="$(sed -n 's/^fs_type=//p' "$PROP" 2>/dev/null)"
# Real image sizes written at build time (installer/customize.sh).
system_image_mib="$(sed -n 's/^system_min_mib=//p' "$PROP" 2>/dev/null)"
vendor_image_mib="$(sed -n 's/^vendor_min_mib=//p' "$PROP" 2>/dev/null)"
odm_image_mib="$(sed -n 's/^odm_min_mib=//p' "$PROP" 2>/dev/null)"
if [ "$FS_TYPE" = "erofs" ]; then
    system_size_mib=7000
    vendor_size_mib=725
else
    system_size_mib=10800
    vendor_size_mib=1300
fi
cache_size_mib=600
odm_size_mib=700

if [ "$target" = "crownlte" ]; then
    odm_size_mib=860
    cache_size_mib=520
fi

# Repartition only when it is needed: with the real image sizes known, a partition
# is too small only when its image does not fit, so an update over an existing
# layout keeps it (and the data). The fixed sizes above remain the layout
# repartition.sh creates when it does have to resize, and the check for zips that
# do not record their image sizes.
if [ -n "$system_image_mib" ] && [ -n "$vendor_image_mib" ]; then
    system_size_mib=0
    vendor_size_mib=0
    odm_size_mib=0
    cache_size_mib=0
fi

# Exit codes: 0 = layout ready, 1 = a partition is missing or too small
# (repartition needed), 2 = a size could not be read (do not repartition).
ok=0
for spec in "SYSTEM $system_size_mib ${system_image_mib:-0}" "VENDOR $vendor_size_mib ${vendor_image_mib:-0}" \
    "ODM $odm_size_mib ${odm_image_mib:-0}" "CACHE $cache_size_mib 0"; do
    # shellcheck disable=SC2086
    check_partition $spec
    rc=$?
    if [ "$rc" -eq 2 ]; then
        ok=2
    elif [ "$rc" -ne 0 ] && [ "$ok" -eq 0 ]; then
        ok=1
    fi
done

exit "$ok"
