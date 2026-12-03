APPLY_PATCH "system" "system/priv-app/TouchWizHome_2017/TouchWizHome_2017.apk" \
    "$MODPATH/TouchWizHome_2017.apk/0001-Run-catch-operation-when-gesture-scope-is-cancelled.patch"

# Set default homescreen layout (4x6: Weather 2x2, Store/Play Store/Gallery/Google folder, Phone/Messages/Camera dock)
_WS_SRC="$MODPATH/TouchWizHome_2017.apk/res/xml/default_workspace.xml"
_TW_DIR="$APKTOOL_DIR/system/priv-app/TouchWizHome_2017/TouchWizHome_2017.apk"
if [ -f "$_WS_SRC" ] && [ -d "$_TW_DIR/res/xml" ]; then
    LOG_STEP_IN "- Applying default homescreen workspace layout"
    cp -f "$_WS_SRC" "$_TW_DIR/res/xml/default_workspace.xml"
    cp -f "$_WS_SRC" "$_TW_DIR/res/xml/default_workspace_homeonly.xml"
    # Ensure carrier CSC default_workspace.xml files on prism cannot override it
    # (/prism is a folder of the system-as-root image, added by the csc module)
    if [ -d "$WORK_DIR/system/prism/etc/carriers" ]; then
        find "$WORK_DIR/system/prism/etc/carriers" -type f -name '*default_workspace*.xml' -exec cp -f "$_WS_SRC" {} \;
    fi
    LOG_STEP_OUT
fi
unset _WS_SRC _TW_DIR
