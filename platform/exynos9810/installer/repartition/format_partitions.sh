#!/sbin/sh

set -eu

BY_NAME=/dev/block/platform/11120000.ufs/by-name

if [ -f "$(dirname "$0")/installer_ui.sh" ]; then
    # shellcheck source=/dev/null
    . "$(dirname "$0")/installer_ui.sh"
else
    ui_print() { echo "$1"; }
fi

find_mke2fs()
{
    for bin in /sbin/mke2fs /sbin/mkfs.ext4 /system/bin/mke2fs /system/bin/mkfs.ext4; do
        if [ -x "$bin" ]; then
            echo "$bin"
            return 0
        fi
    done

    if /sbin/busybox --list 2>/dev/null | grep -qx mke2fs; then
        echo "/sbin/busybox mke2fs"
        return 0
    fi

    return 1
}

unmount_path()
{
    mountpoint="$1"

    awk -v mp="$mountpoint" '$2 == mp || index($2, mp "/") == 1 { print $2 }' /proc/mounts 2>/dev/null | sort -r | while read -r mounted_path; do
        umount "$mounted_path" 2>/dev/null || umount -l "$mounted_path" 2>/dev/null || true
    done
}

format_ext4()
{
    label="$1"
    block="$2"
    mountpoint="$3"
    required="${4:-required}"

    if [ ! -b "$block" ]; then
        ui_print "E9810: $label block missing: $block"
        [ "$required" = "optional" ] && return 0
        return 1
    fi

    unmount_path "$mountpoint"
    ui_print "E9810: formatting $label"
    # shellcheck disable=SC2086
    $MKE2FS -t ext4 -F -L "$label" "$block" >/tmp/format_"$label".log 2>&1 || {
        cat /tmp/format_"$label".log || true
        ui_print "E9810: formatting $label failed"
        [ "$required" = "optional" ] && return 2
        return 1
    }
}

# The vendor fstab mounts /data with length=-20480: leave that 20 KiB at the end free.
format_data()
{
    block="$BY_NAME/USERDATA"
    [ -b "$block" ] || { ui_print "E9810: USERDATA block missing: $block"; return 1; }
    unmount_path /sdcard
    unmount_path /data
    # Count in 512-byte sectors: recovery's sh has 32-bit arithmetic, so a size in bytes
    # overflows there.
    sectors="$(blockdev --getsz "$block" 2>/dev/null || busybox blockdev --getsz "$block" 2>/dev/null)"
    [ -n "$sectors" ] || { ui_print "E9810: cannot read the USERDATA size"; return 1; }
    blocks=$(( (sectors - 40) / 8 ))
    ui_print "E9810: formatting data"
    # shellcheck disable=SC2086
    $MKE2FS -t ext4 -b 4096 -F -L data "$block" "$blocks" >/tmp/format_data.log 2>&1 && return 0
    if command -v make_ext4fs >/dev/null 2>&1; then
        make_ext4fs -l "$((blocks * 4))K" "$block" >>/tmp/format_data.log 2>&1 && return 0
    fi
    cat /tmp/format_data.log || true
    return 1
}

MKE2FS="$(find_mke2fs)" || {
    ui_print "E9810: mke2fs not found in recovery"
    exit 1
}

mode="${1:-post_install}"

# System/vendor/odm are erofs in this build and must not be ext4-formatted:
# their images are flashed over the whole partition, and formatting is both
# pointless and a needless failure point when recovery lacks mke2fs.
SELF_DIR="$(dirname "$0")"
FS_TYPE="$(sed -n 's/^fs_type=//p' "$SELF_DIR/fs_type.prop" 2>/dev/null)"

case "$mode" in
    layout_clean)
        if [ "$FS_TYPE" = "erofs" ]; then
            ui_print "E9810: erofs build: skipping ext4 format for system/vendor/odm"
        else
            format_ext4 system "$BY_NAME/SYSTEM" /system
            format_ext4 vendor "$BY_NAME/VENDOR" /vendor
            format_ext4 odm "$BY_NAME/ODM" /odm
        fi
        format_ext4 omr "$BY_NAME/OMR" /omr
        format_ext4 preload "$BY_NAME/HIDDEN" /preload
        ;;
    post_install)
        format_ext4 cache "$BY_NAME/CACHE" /cache optional || true
        format_ext4 omr "$BY_NAME/OMR" /omr optional || true
        format_ext4 preload "$BY_NAME/HIDDEN" /preload optional || true
        # Only a full repartition moves USERDATA; a resize that kept it (data_kept=1)
        # must leave data alone so a dirty flash stays possible.
        if [ "$(sed -n 's/^repartitioned=//p' "$SELF_DIR/layout.prop" 2>/dev/null)" = "1" ] &&
           [ "$(sed -n 's/^data_kept=//p' "$SELF_DIR/layout.prop" 2>/dev/null)" = "0" ]; then
            # The repartition recreated USERDATA at a new offset, so it holds no
            # filesystem and Android would reboot straight back to recovery. This runs
            # last, after every image is written, because the ROM zip itself may live
            # on internal storage.
            format_data || {
                ui_print "E9810: could not format data. In TWRP use Wipe > Format Data, then reboot."
                exit 1
            }
            ui_print "E9810: data formatted (new partition layout)"
            sync
            exit 0
        fi
        # Never format the data partition here: updating to a new ROM version keeps apps,
        # settings and internal storage. A clean install is the user's choice
        # (Wipe > Format Data in TWRP); only a repartition recreates data.
        ui_print "E9810: data kept (for a clean install use Wipe > Format Data in TWRP)"
        ;;
    *)
        ui_print "E9810: unknown format mode: $mode"
        exit 1
        ;;
esac

sync
