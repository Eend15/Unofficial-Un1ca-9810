# The vendor does not depend on the One UI version: it is the vendor of the
# working 1.7 S9+ release (Keymaster 3 + patch-level pin, audio, NFC, sensors,
# panel wake, fstabs) with exact metadata. S9 and Note9 add their own overlay.
BLOBS="$SRC_DIR/platform/exynos9810/blobs"
META="$SRC_DIR/platform/exynos9810/metadata"

LOG_STEP_IN "- Installing Exynos9810 vendor and odm"
for p in vendor odm; do
    src="$BLOBS/$p"; [[ "$p" == "odm" ]] && src="$BLOBS/odm_partition"
    rm -rf "$WORK_DIR/$p"
    mkdir -p "$WORK_DIR/$p"
    EVAL "cp -a \"$src/.\" \"$WORK_DIR/$p/\"" || exit 1
    cp -a "$META/fs_config-$p" "$WORK_DIR/configs/fs_config-$p"
    cp -a "$META/file_context-$p" "$WORK_DIR/configs/file_context-$p"
done
# git does not keep empty directories
mkdir -p "$WORK_DIR/vendor/etc/init/hw" "$WORK_DIR/odm/etc/selinux"
LOG_STEP_OUT

if [[ "$TARGET_CODENAME" != "star2lte" ]]; then
    LOG_STEP_IN "- Applying $TARGET_CODENAME vendor overlay"
    OVERLAY="$BLOBS/device/$TARGET_CODENAME/vendor"
    EVAL "cp -a \"$OVERLAY/.\" \"$WORK_DIR/vendor/\"" || exit 1
    while IFS= read -r f; do
        rel="${f#$OVERLAY/}"
        grep -q "^vendor/$rel " "$WORK_DIR/configs/fs_config-vendor" && continue
        case "$rel" in
            bin/*) SET_METADATA "vendor" "$rel" 0 2000 755 "u:object_r:vendor_file:s0" ;;
            etc/*) SET_METADATA "vendor" "$rel" 0 0 644 "u:object_r:vendor_configs_file:s0" ;;
            firmware/*) SET_METADATA "vendor" "$rel" 0 0 644 "u:object_r:vendor_fw_file:s0" ;;
            *) SET_METADATA "vendor" "$rel" 0 0 644 "u:object_r:vendor_file:s0" ;;
        esac
    done < <(find "$OVERLAY" -type f)

    # Keep exactly the Trustonic registry the Keymaster 3 stack was proven with.
    for f in "$WORK_DIR/vendor/app/mcRegistry/"*; do
        grep -qxF "${f##*/}" "$META/mcregistry.list" || DELETE_FROM_WORK_DIR "vendor" "app/mcRegistry/${f##*/}"
    done

    case "$TARGET_CODENAME" in
        starlte) MODEL="SM-G960F" ;;
        crownlte) MODEL="SM-N960F" ;;
    esac
    sed -i "s/^ro.factory.model=.*/ro.factory.model=$MODEL/" "$WORK_DIR/vendor/build.prop"
    # The shared vendor carries the S9+/Note9 panel density (560). The S9 has the same
    # 1440x2960 resolution on a smaller panel; stock G960F uses 640 (360 dp wide).
    if [[ "$TARGET_CODENAME" == "starlte" ]]; then
        for PROP_FILE in build.prop vendor_dlkm/etc/build.prop odm_dlkm/etc/build.prop; do
            [ -f "$WORK_DIR/vendor/$PROP_FILE" ] || continue
            sed -i -e "s/^ro.sf.lcd_density=.*/ro.sf.lcd_density=640/" \
                -e "s/^ro.sf.init.lcd_density=.*/ro.sf.init.lcd_density=640/" "$WORK_DIR/vendor/$PROP_FILE"
        done
        unset PROP_FILE
    fi
    if [[ "$TARGET_CODENAME" == "crownlte" ]] && [[ -f "$WORK_DIR/vendor/lib64/sensors.sensorhub.so" ]]; then
        python3 "$SRC_DIR/platform/exynos9810/patches/infinity_wallpaper/patch_note9_sensorhub.py" \
            "$WORK_DIR/vendor/lib64/sensors.sensorhub.so" || exit 1
    fi
    LOG_STEP_OUT
fi

# One UI 9 NfcSettings throws unless the vendor antenna position equals the donor's
# SEC_PRODUCT_FEATURE_NFC_CONFIG_ANTENNA_POSITION (4). It only selects the guide image.
SET_PROP "vendor" "ro.vendor.nfc.info.antpos" "4"

# SurfaceFlinger at 60 Hz: wake apps 2 ms and SF 6 ms after VSync instead of both at 0, latch
# buffers before their fence signals and prime RenderEngine shaders at boot. Opening the
# notification shade/QS janked on 15.4% of SystemUI frames before, 10.4% after.
SET_PROP "vendor" "ro.surface_flinger.vsync_event_phase_offset_ns" "2000000"
SET_PROP "vendor" "ro.surface_flinger.vsync_sf_event_phase_offset_ns" "6000000"
SET_PROP "vendor" "debug.sf.latch_unsignaled" "1"
SET_PROP "vendor" "service.sf.prime_shader_cache" "1"
