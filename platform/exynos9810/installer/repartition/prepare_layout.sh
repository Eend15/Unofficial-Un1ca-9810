#!/sbin/sh

SELF_DIR="$(dirname "$0")"
if [ -f "$SELF_DIR/installer_ui.sh" ]; then
    # shellcheck source=/dev/null
    . "$SELF_DIR/installer_ui.sh"
else
    ui_print() { echo "$1"; }
fi
TARGET="$1"
DISK=/dev/block/sda
BY_NAME=/dev/block/platform/11120000.ufs/by-name
STATE_FILE="$SELF_DIR/layout.prop"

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

# repartitioned=1: the layout changed (new partitions need formatting).
# data_kept=1: USERDATA kept its sectors, so data must not be formatted.
write_state()
{
    printf 'repartitioned=%s\ndata_kept=%s\n' "$1" "${2:-1}" > "$STATE_FILE"
    sync
}

refresh_partitions()
{
    sync

    blockdev --rereadpt "$DISK" 2>/dev/null || true
    busybox blockdev --rereadpt "$DISK" 2>/dev/null || true
    partprobe "$DISK" 2>/dev/null || true
    SGDISK="$(find_sgdisk 2>/dev/null || true)"
    [ -n "$SGDISK" ] && "$SGDISK" --verify "$DISK" >/dev/null 2>&1 || true

    if [ -w /sys/block/sda/device/rescan ]; then
        echo 1 > /sys/block/sda/device/rescan 2>/dev/null || true
    fi
    if [ -w /sys/class/block/sda/device/rescan ]; then
        echo 1 > /sys/class/block/sda/device/rescan 2>/dev/null || true
    fi

    sleep 3
    sync
}

# The images are written through the by-name nodes, so these must already point at the
# sectors of the new table: a busy disk can keep the old one until recovery restarts.
kernel_uses_new_table()
{
    SGDISK="$(find_sgdisk)" || return 1
    raw="$("$SGDISK" --print "$DISK")"
    per="$(echo "$raw" | sed -n 's/^Sector size (logical[^:]*): \([0-9]*\).*/\1/p')"
    [ -n "$per" ] || return 1
    per=$((per / 512))
    for name in SYSTEM VENDOR ODM CACHE USERDATA; do
        # shellcheck disable=SC2046
        set -- $(echo "$raw" | awk -v n="$name" '$1 ~ /^[0-9]+$/ && $NF == n { print $2, $3; exit }')
        [ -n "$2" ] || continue
        dev="$(basename "$(readlink -f "$BY_NAME/$name")")"
        if [ "$(cat "/sys/class/block/$dev/start" 2>/dev/null)" != "$(($1 * per))" ] ||
           [ "$(cat "/sys/class/block/$dev/size" 2>/dev/null)" != "$((($2 - $1 + 1) * per))" ]; then
            echo "E9810: recovery still uses the old $name partition"
            return 1
        fi
    done
}

# Space in front of USERDATA that this ROM's layout does not need, in MiB. Phones that
# were repartitioned before can have lost up to 15 GB there.
RECLAIM_MIN_MIB=1024
reclaimable_mib()
{
    mib="$(/sbin/sh "$SELF_DIR/repartition.sh" "$TARGET" check 2>/dev/null | sed -n 's/^reclaimable_mib=//p')"
    case "$mib" in ''|*[!0-9]*) echo 0 ;; *) echo "$mib" ;; esac
}

# Giving that space back moves USERDATA and so erases it: only done on a clean install,
# when data was just formatted. Anything unclear (data does not mount, cannot be listed,
# holds a single file that is not recovery's own) counts as "in use".
DATA_MNT=/tmp/e9810_data
data_is_empty()
{
    # Still mounted after the installer's unmount: something uses it.
    grep -q ' /data ' /proc/mounts && return 1
    mkdir -p "$DATA_MNT"
    mount -t ext4 -o ro "$BY_NAME/USERDATA" "$DATA_MNT" 2>/dev/null ||
        mount -t f2fs -o ro "$BY_NAME/USERDATA" "$DATA_MNT" 2>/dev/null || return 1
    empty=1
    for dir in system data app misc user_de; do
        [ -e "$DATA_MNT/$dir" ] && empty=0
    done
    if files="$(find "$DATA_MNT" ! -type d 2>/dev/null)"; then
        files="$(echo "$files" | grep -v -e "^$DATA_MNT/recovery/" -e "^$DATA_MNT/cache/" -e '/\.twrps$' -e '^$')"
        [ -z "$files" ] || empty=0
    else
        empty=0
    fi
    umount "$DATA_MNT" 2>/dev/null || return 1
    [ "$empty" -eq 1 ]
}

wait_for_layout()
{
    i=0
    while [ "$i" -lt 12 ]; do
        if /sbin/sh "$SELF_DIR/preflight.sh" "$TARGET" && kernel_uses_new_table; then
            return 0
        fi
        refresh_partitions
        i=$((i + 1))
    done

    return 1
}

echo "E9810: checking partition layout"
write_state 0
# Repartitioning erases data, so only do it when the layout is really too
# small. Recovery can expose by-name nodes or sizes late; re-read the table
# and check again before deciding, and never repartition on an unreadable size.
attempt=0
mode=""
while :; do
    /sbin/sh "$SELF_DIR/preflight.sh" "$TARGET"
    rc=$?
    if [ "$rc" -eq 0 ]; then
        unused="$(reclaimable_mib)"
        if [ "$unused" -lt "$RECLAIM_MIN_MIB" ]; then
            echo "E9810: partition layout is ready, no repartition needed"
            exit 0
        fi
        if ! data_is_empty; then
            ui_print "E9810: note: ${unused} MiB of storage is unused by the partition layout."
            ui_print "E9810: data is in use and was kept. To get the storage back, do a clean"
            ui_print "E9810: install: Wipe > Format Data, then flash this zip from SD card or USB."
            exit 0
        fi
        mode=reclaim
        break
    fi
    attempt=$((attempt + 1))
    [ "$attempt" -ge 3 ] && break
    echo "E9810: layout check failed ($rc), re-reading partition table"
    refresh_partitions
done

if [ "$mode" != "reclaim" ] && [ "$rc" -ne 1 ]; then
    ui_print "E9810: cannot read the partition sizes; nothing was changed."
    ui_print "E9810: reboot recovery and flash again."
    exit 1
fi

if [ "$mode" = "reclaim" ]; then
    ui_print "E9810: clean install: adding ${unused} MiB of unused storage to data."
else
    ui_print "E9810: system/vendor are too small for this ROM; resizing them."
    ui_print "E9810: data is kept when there is room before it, else it is erased."
fi
sync

/sbin/sh "$SELF_DIR/repartition.sh" "$TARGET" "$mode"
rc=$?
if [ "$rc" -eq 0 ] || [ "$rc" -eq 3 ]; then
    sync
    if [ "$rc" -eq 3 ]; then
        write_state 1 1
        ui_print "E9810: partitions resized, data and internal storage kept"
    else
        write_state 1 0
        ui_print "E9810: full repartition: data and internal storage will be erased"
    fi
    echo "E9810: repartition completed"
    echo "E9810: refreshing partition table"
    if wait_for_layout; then
        echo "E9810: partition layout is ready"
        exit 0
    fi

    echo "E9810: partition refresh failed"
    echo "E9810: reboot recovery, format data, then flash again"
    exit 1
fi

sync
echo "E9810: repartition failed"
exit 1
