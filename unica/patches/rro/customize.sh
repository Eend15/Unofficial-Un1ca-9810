SOURCE_PRODUCT_NAME="$(GET_PROP "system" "ro.product.system.name")"
TARGET_PRODUCT_NAME="$(GET_PROP "vendor" "ro.product.vendor.name")"

if [[ "$SOURCE_PRODUCT_NAME" == "$TARGET_PRODUCT_NAME" ]]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    unset SOURCE_PRODUCT_NAME TARGET_PRODUCT_NAME
    return 0
fi

_LOG() { if $DEBUG; then LOGW "$1"; else ABORT "$1"; fi }

while IFS= read -r f; do
    f="$(basename "$f")"

    DECODE_APK "product" "overlay/$f"
    LOG_STEP_IN "- Renaming $f to ${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}"
    DELETE_FROM_WORK_DIR "product" "overlay/$f"
    EVAL "mv -f \"$APKTOOL_DIR/product/overlay/$f\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}\""
    EVAL "sed -i \"s/${SOURCE_PRODUCT_NAME}/${TARGET_PRODUCT_NAME}/g\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/apktool.yml\""
    SET_METADATA "product" "overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}" 0 0 644 "u:object_r:system_file:s0"

    if [[ "$f" == "framework-res"* ]]; then
        if [ ! -d "$SRC_DIR/target/$TARGET_CODENAME/overlay" ]; then
            _LOG "Folder not found: target/$TARGET_CODENAME/overlay"
            continue
        fi
        LOG_STEP_IN "- Applying target product overlay"
        if [[ "$TARGET_PLATFORM" == "exynos9810" ]]; then
            # The Exynos target contributes selected values; merge them into donor resources.
            python3 "$MODPATH/merge_target_overlay.py" \
                "$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res" \
                "$SRC_DIR/target/$TARGET_CODENAME/overlay" || ABORT "Failed to merge Exynos target overlay"
        else
            EVAL "rm -rf \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res\""
            EVAL "cp -a \"$SRC_DIR/target/$TARGET_CODENAME/overlay\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res\""
        fi
        if [[ "$TARGET_PLATFORM" != "exynos9810" ]] && \
                [ "$(GET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS")" ] && \
                ! grep -q -w "config_Extra_Brightness_Display_Solution_Brightness_Value" "$SRC_DIR/target/$TARGET_CODENAME/overlay/values/arrays.xml" 2> /dev/null; then
            _LOG "SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS is set but \"config_Extra_Brightness_Display_Solution_Brightness_Value\" is missing in arrays.xml"
        fi
        if [[ "$TARGET_PLATFORM" != "exynos9810" ]] && \
                [[ "$(GET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_AOD_ITEM")" =~ activeclock|clocktransition ]] && \
                ! grep -q -w "physical_power_button_center_screen_location_y" "$SRC_DIR/target/$TARGET_CODENAME/overlay/values/dimens.xml" 2> /dev/null; then
            _LOG "AOD Clock Transition is enabled but \"physical_power_button_center_screen_location_y\" is missing in dimens.xml"
        fi
        LOG_STEP_OUT
    elif [[ "$f" == "SystemUI"* ]]; then
        EVAL "rm -f \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/public.xml\""
        if $TARGET_CAMERA_SUPPORT_CUTOUT_PROTECTION && \
                ! grep -q "config_enableDisplayCutoutProtection" "$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml" 2> /dev/null; \
                then
            LOG "- Enabling camera cutout protection"
            EVAL "sed -i \"/<resources>/a \\\ \\\ \\\ \\\ <bool name=\\\"config_enableDisplayCutoutProtection\\\">true</bool>\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml\""
        elif ! $TARGET_CAMERA_SUPPORT_CUTOUT_PROTECTION && \
                grep -q "config_enableDisplayCutoutProtection" "$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml" 2> /dev/null; \
                then
            LOG "- Disabling camera cutout protection"
            EVAL "sed -i \"/config_enableDisplayCutoutProtection/d\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml\""
        fi
        # Exynos9810 panels are rounded in hardware; the donor's software corners only add
        # thick black borders (the framework radius is zeroed in the target overlay).
        if [[ "$TARGET_PLATFORM" == "exynos9810" ]] && \
                grep -q "config_enableRoundedCorner\">true" "$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml" 2> /dev/null; then
            LOG "- Disabling software rounded corners"
            EVAL "sed -i \"s/\\(config_enableRoundedCorner\\\">\\)true/\\1false/\" \"$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/values/bools.xml\""
        fi
        # The donor's 128px corner drawables are drawn over the screen corners even with
        # config_enableRoundedCorner off (Note9 showed thick black corners); use SystemUI's own.
        if [[ "$TARGET_PLATFORM" == "exynos9810" ]]; then
            for d in "$APKTOOL_DIR/product/overlay/${f//$SOURCE_PRODUCT_NAME/$TARGET_PRODUCT_NAME}/res/drawable"*/rounded*.xml; do
                [ -f "$d" ] || continue
                LOG "- Removing software rounded corner drawable $(basename "$d")"
                EVAL "rm -f \"$d\""
            done
        fi
    fi

    LOG_STEP_OUT
done < <(find "$WORK_DIR/product/overlay" -maxdepth 1 -type f -name "*$SOURCE_PRODUCT_NAME*.apk")

unset SOURCE_PRODUCT_NAME TARGET_PRODUCT_NAME
unset -f _LOG
