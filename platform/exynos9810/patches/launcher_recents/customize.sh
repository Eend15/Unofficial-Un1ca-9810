APPLY_PATCH "system" "system/priv-app/TouchWizHome_2017/TouchWizHome_2017.apk" \
    "$MODPATH/TouchWizHome_2017.apk/0001-Run-catch-operation-when-gesture-scope-is-cancelled.patch"
APPLY_PATCH "system" "system/priv-app/TouchWizHome_2017/TouchWizHome_2017.apk" \
    "$MODPATH/TouchWizHome_2017.apk/0002-Ignore-end-of-a-replaced-launch-animator-set.patch"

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

# Show the Finder button next to the Google search bar by default. The search bar itself is
# already on by default outside China; the Finder button defaulted to off.
SMALI_PATCH "system" "system/priv-app/TouchWizHome_2017/TouchWizHome_2017.apk" \
    "smali_classes4/com/honeyspace/ui/common/preference/CommonSettingsDataSourceImpl.smali" "replace" \
    '<init>(Landroid/content/Context;Lkotlinx/coroutines/CoroutineScope;)V' \
    'CommonSettingsDataSourceImpl$special$$inlined$createFlow$4;-><init>' \
    '    sget-object v3, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;\n\n    invoke-direct {v2, p0, v3, p2, v1}, Lcom/honeyspace/ui/common/preference/CommonSettingsDataSourceImpl$special$$inlined$createFlow$4;-><init>(Lcom/honeyspace/ui/common/preference/CommonSettingsDataSourceImpl;Ljava/lang/Object;Landroidx/datastore/preferences/core/Preferences$Key;Lkotlin/coroutines/Continuation;)V' \
    || ABORT "Failed to turn on the Finder button by default"
