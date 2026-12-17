#!/sbin/sh
set -u
umask 022

BY_NAME="${E9810_BY_NAME:-/dev/block/platform/11120000.ufs/by-name}"
SELF_DIR="$(dirname "$0")"
if [ -f "$SELF_DIR/installer_ui.sh" ]; then
    # shellcheck source=/dev/null
    . "$SELF_DIR/installer_ui.sh"
else
    ui_print() { echo "$1"; }
fi
VENDOR_MNT=/tmp/mnt_vendor_bootfix
SYSTEM_MNT=/tmp/mnt_system_bootfix
SYSTEM_TEMP_MOUNTED=false
EFS_MNT=/tmp/mnt_efs_bootfix
EFS_TEMP_MOUNTED=false

log()
{
    echo "E9810 vendorfix: $*"
}

# Shown on the recovery screen, not only in the log.
warn()
{
    ui_print "E9810 vendorfix: $*"
}

# Unmount every place a block device is mounted. Recovery (or a flash started from
# its UI) can keep VENDOR or SYSTEM mounted read-only, and then a second read-write
# mount of the same filesystem fails.
unmount_block()
{
    _dev="$(readlink -f "$1" 2>/dev/null)"
    [ -n "$_dev" ] || return 0
    awk '{ print $1, $2 }' /proc/mounts 2>/dev/null | while read -r _src _mp; do
        if [ "$(readlink -f "$_src" 2>/dev/null)" = "$_dev" ]; then
            umount "$_mp" 2>/dev/null || umount -l "$_mp" 2>/dev/null || true
        fi
    done
}

# Mount read-write; keep the error text so a failure says why.
mount_rw()
{
    _err=/tmp/e9810_mount_$$.log
    unmount_block "$1"
    mkdir -p "$2"
    mount -t ext4 -o rw "$1" "$2" 2>"$_err" || mount -o rw "$1" "$2" 2>>"$_err" || {
        log "mount $1: $(tr '\n' ' ' < "$_err")"
        rm -f "$_err"
        return 1
    }
    rm -f "$_err"
}

run_quiet()
{
    "$@" >/dev/null 2>&1
}

cleanup_mounts()
{
    run_quiet umount "$VENDOR_MNT" || true
    [ "$SYSTEM_TEMP_MOUNTED" = true ] && run_quiet umount "$SYSTEM_MNT" || true
    [ "$EFS_TEMP_MOUNTED" = true ] && run_quiet umount "$EFS_MNT" || true
}

trap cleanup_mounts EXIT

fix_path()
{
    _path="$1"
    _mode="$2"
    _context="$3"

    [ -e "$_path" ] || return 0
    chown 0:0 "$_path" || true
    chmod "$_mode" "$_path" || true
    if [ -n "$CHCON" ]; then
        "$CHCON" "$_context" "$_path" || true
    fi
}

set_prop_file()
{
    _file="$1"
    _key="$2"
    _value="$3"

    [ -f "$_file" ] || return 1
    sed -i "/^${_key}=/d" "$_file" || return 1
    printf '%s=%s\n' "$_key" "$_value" >> "$_file" || return 1
}

find_system_prop()
{
    SYSTEM_PROP=
    for _system_prop in \
        /system/system/build.prop \
        /system/build.prop \
        /system_root/system/build.prop \
        /system_root/build.prop; do
        [ -f "$_system_prop" ] && {
            mount -o rw,remount /system 2>/dev/null || \
                mount -o rw,remount /system_root 2>/dev/null || true
            SYSTEM_PROP="$_system_prop"
            return 0
        }
    done

    if mount_rw "$BY_NAME/SYSTEM" "$SYSTEM_MNT"; then
        SYSTEM_TEMP_MOUNTED=true
        for _system_prop in \
            "$SYSTEM_MNT/system/build.prop" \
            "$SYSTEM_MNT/build.prop"; do
            [ -f "$_system_prop" ] && {
                SYSTEM_PROP="$_system_prop"
                return 0
            }
        done
    fi
    return 1
}

run_quiet umount /vendor || true
run_quiet umount "$VENDOR_MNT" || true
mkdir -p "$VENDOR_MNT"

# Erofs is read-only: the bootfix is baked into the image at build time
# (unica/mods/erofs/customize.sh), so there is nothing to patch here.
if mount -t erofs -o ro "$BY_NAME/VENDOR" "$VENDOR_MNT" 2>/dev/null; then
    log "vendor is erofs (read-only); bootfix was baked at build time"
    run_quiet umount "$VENDOR_MNT" || true
    exit 0
fi

if ! mount_rw "$BY_NAME/VENDOR" "$VENDOR_MNT"; then
    sleep 2
    if ! mount_rw "$BY_NAME/VENDOR" "$VENDOR_MNT"; then
        warn "cannot mount vendor read-write (see recovery log)"
        exit 1
    fi
fi

RC3="$VENDOR_MNT/etc/init/android.hardware.keymaster@3.0-service.rc"
if [ -f "$RC3" ] && ! grep -q 'interface android.hardware.keymaster@3.0::IKeymasterDevice default' "$RC3"; then
    awk '
        {
            print
            if ($0 ~ /^service vendor\.keymaster-3-0 /) {
                print "    interface android.hardware.keymaster@3.0::IKeymasterDevice default"
            }
        }
    ' "$RC3" > "$RC3.tmp" && mv "$RC3.tmp" "$RC3"
fi

HEALTH_RC="$VENDOR_MNT/etc/init/android.hardware.health@2.1-service-samsung.rc"
if [ -f "$HEALTH_RC" ] && ! grep -q 'interface android.hardware.health@2.0::IHealth default' "$HEALTH_RC"; then
    awk '
        {
            print
            if ($0 ~ /^service health-hal-2-1-samsung /) {
                print "    interface android.hardware.health@2.0::IHealth default"
            }
        }
    ' "$HEALTH_RC" > "$HEALTH_RC.tmp" && mv "$HEALTH_RC.tmp" "$HEALTH_RC"
fi
if [ -f "$HEALTH_RC" ] && ! grep -q 'interface android.hardware.health@2.1::IHealth default' "$HEALTH_RC"; then
    awk '
        {
            print
            if ($0 ~ /^service health-hal-2-1-samsung /) {
                print "    interface android.hardware.health@2.1::IHealth default"
            }
        }
    ' "$HEALTH_RC" > "$HEALTH_RC.tmp" && mv "$HEALTH_RC.tmp" "$HEALTH_RC"
fi

if [ -f "$VENDOR_MNT/build.prop" ]; then
    sed -i '/^ro.vendor.build.security_patch=/d' "$VENDOR_MNT/build.prop"
    sed -i '/^ro.security.keystore.keytype=/d' "$VENDOR_MNT/build.prop"
    sed -i '/^ro.hardware.keystore=/d' "$VENDOR_MNT/build.prop"
    sed -i '/^ro.hardware.keystore_desede=/d' "$VENDOR_MNT/build.prop"
    sed -i '/^# Exynos9810 Android 16 keystore compat$/d' "$VENDOR_MNT/build.prop"
    sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$VENDOR_MNT/build.prop"
    {
        echo ''
        echo '# Exynos9810 Android 16 keystore compat'
        echo 'ro.vendor.build.security_patch=2026-05-05'
        echo 'ro.hardware.keystore=mdfpp'
        echo 'ro.security.keystore.keytype=sak'
    } >> "$VENDOR_MNT/build.prop"
fi

# The installer can still be used with legacy ext4 images. Detect the exact
# Samsung EFS topology at flash time because F and F/DS commonly report the
# same model string. Never guess the physical slot count from the codename.
get_prop()
{
    getprop "$1" 2>/dev/null || true
}

DEVICE_MODEL="$(get_prop ro.boot.em.model)"
[ -n "$DEVICE_MODEL" ] || DEVICE_MODEL="$(get_prop ro.product.model)"
FACTORY_PROP=

# EFS keeps the SIM topology in factory.prop at its root. Vendor init copies it to
# imei/factory.prop on every boot, and that copy can be left empty by a reboot at
# the wrong moment: only take a file that really holds the SIM keys.
has_sim_keys()
{
    [ -s "$1" ] && grep -qE '^(ro\.multisim\.simslotcount|persist\.radio\.multisim\.config)=' "$1" 2>/dev/null
}

find_factory_prop()
{
    for _efs_prop in "$@"; do
        if has_sim_keys "$_efs_prop"; then
            FACTORY_PROP="$_efs_prop"
            return 0
        fi
    done
    return 1
}

mount_efs_factory_prop()
{
    find_factory_prop /efs/factory.prop /mnt/vendor/efs/factory.prop /efs/imei/factory.prop && return 0

    mkdir -p "$EFS_MNT"
    for _efs_block in \
        "$BY_NAME/EFS" \
        /dev/block/bootdevice/by-name/EFS \
        /dev/block/by-name/EFS; do
        [ -e "$_efs_block" ] || continue
        if mount -t ext4 -o ro "$_efs_block" "$EFS_MNT" 2>/dev/null || \
            mount -o ro "$_efs_block" "$EFS_MNT" 2>/dev/null; then
            EFS_TEMP_MOUNTED=true
            find_factory_prop "$EFS_MNT/factory.prop" "$EFS_MNT/imei/factory.prop" && return 0
            run_quiet umount "$EFS_MNT" || true
            EFS_TEMP_MOUNTED=false
        fi
    done
    return 1
}

mount_efs_factory_prop || true
SIM_SLOTS="$(sed -n 's/^ro\.multisim\.simslotcount=//p' "$FACTORY_PROP" 2>/dev/null | head -n 1 | tr -d '\r')"
MULTISIM_CONFIG="$(sed -n 's/^persist\.radio\.multisim\.config=//p' "$FACTORY_PROP" 2>/dev/null | head -n 1 | tr -d '\r')"
case "$MULTISIM_CONFIG:$SIM_SLOTS" in
    ss:1|dsds:2) SIM_SOURCE=efs_factory ;;
    ss:*) SIM_SLOTS=1; SIM_SOURCE=efs_factory ;;
    dsds:*) SIM_SLOTS=2; SIM_SOURCE=efs_factory ;;
    *:1) MULTISIM_CONFIG=ss; SIM_SOURCE=efs_factory ;;
    *:2) MULTISIM_CONFIG=dsds; SIM_SOURCE=efs_factory ;;
    *)
        case "$DEVICE_MODEL" in
            SM-G960N*|SM-G965N*|SM-N960N*)
                SIM_SLOTS=1; MULTISIM_CONFIG=ss; SIM_SOURCE=korean_model ;;
            *)
                SIM_SOURCE= ;;
        esac
        ;;
esac

# The ROM is already written at this point: a missing SIM setting must not abort the
# install (that leaves the phone without its kernel), it only keeps the ROM defaults.
VENDOR_PROP="$VENDOR_MNT/build.prop"
SYSTEM_PROP=
if [ -n "$SIM_SOURCE" ]; then
    log "radio topology: model=$DEVICE_MODEL slots=$SIM_SLOTS mode=$MULTISIM_CONFIG source=$SIM_SOURCE"
    for _key in ro.multisim.simslotcount ro.vendor.multisim.simslotcount ro.telephony.sim_slots.count; do
        set_prop_file "$VENDOR_PROP" "$_key" "$SIM_SLOTS" || warn "cannot set $_key in vendor"
    done
    set_prop_file "$VENDOR_PROP" persist.radio.multisim.config "$MULTISIM_CONFIG" || warn "cannot set the SIM mode in vendor"
    set_prop_file "$VENDOR_PROP" ro.config.show4gforlte true || true

    find_system_prop || true
    if [ -n "$SYSTEM_PROP" ]; then
        set_prop_file "$SYSTEM_PROP" ro.telephony.sim_slots.count "$SIM_SLOTS" || warn "cannot set the SIM count in system"
        set_prop_file "$SYSTEM_PROP" ro.multisim.simslotcount "$SIM_SLOTS" || true
        set_prop_file "$SYSTEM_PROP" persist.radio.multisim.config "$MULTISIM_CONFIG" || true
        set_prop_file "$SYSTEM_PROP" ro.config.show4gforlte true || true
    else
        warn "system build.prop not found; SIM settings only set in vendor"
    fi
else
    warn "cannot read the SIM count from EFS ($DEVICE_MODEL); ROM defaults kept"
fi

CHCON=
for candidate in /system/bin/chcon /sbin/chcon /vendor/bin/chcon; do
    if [ -x "$candidate" ]; then
        CHCON="$candidate"
        break
    fi
done

if [ -f "$VENDOR_MNT/etc/init/init.samsungexynos9810.rc" ]; then
    mkdir -p "$VENDOR_MNT/etc/init/hw"
    cp -pf "$VENDOR_MNT/etc/init/init.samsungexynos9810.rc" "$VENDOR_MNT/etc/init/hw/init.samsungexynos9810.rc"
fi

PANEL_WAKE_RC="$VENDOR_MNT/etc/init/exynos9810-panel-wake.rc"
# printf, not a heredoc: recovery's sh cannot always create the temporary file a heredoc needs.
printf '%s\n' \
    'on property:sys.boot_completed=1' \
    '    write /sys/class/lcd/panel/alpm 0' \
    '' \
    'on property:debug.tracing.screen_state=2' \
    '    write /sys/class/lcd/panel/alpm 0' > "$PANEL_WAKE_RC" || warn "cannot write $PANEL_WAKE_RC"

fix_path "$VENDOR_MNT/build.prop" 0644 u:object_r:vendor_file:s0
[ -n "$SYSTEM_PROP" ] && fix_path "$SYSTEM_PROP" 0644 u:object_r:system_file:s0
fix_path "$RC3" 0644 u:object_r:vendor_configs_file:s0
fix_path "$VENDOR_MNT/etc/init/hw" 0755 u:object_r:vendor_configs_file:s0
fix_path "$VENDOR_MNT/etc/init/hw/init.samsungexynos9810.rc" 0644 u:object_r:vendor_configs_file:s0
fix_path "$HEALTH_RC" 0644 u:object_r:vendor_configs_file:s0
fix_path "$PANEL_WAKE_RC" 0644 u:object_r:vendor_configs_file:s0
fix_path "$VENDOR_MNT/bin/hw/android.hardware.keymaster@3.0-service" 0755 u:object_r:hal_keymaster_default_exec:s0
fix_path "$VENDOR_MNT/bin/hw/android.hardware.keymaster@4.0-service" 0755 u:object_r:hal_keymaster_default_exec:s0
fix_path "$VENDOR_MNT/bin/hw/android.hardware.gatekeeper@1.0-service" 0755 u:object_r:hal_gatekeeper_default_exec:s0
fix_path "$VENDOR_MNT/bin/hw/android.hardware.health@2.1-service-samsung" 0755 u:object_r:hal_health_default_exec:s0

sync
cleanup_mounts
trap - EXIT
log "done"
exit 0
