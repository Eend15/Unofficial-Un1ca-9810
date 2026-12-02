# Hard press Home button (S9 pressure-sensitive Home key) for One UI 9
#
# One UI 9 dropped the "Hard press Home button" settings. This brings the stock S9 screens back into
# Settings > Display > Navigation bar without touching the existing entries:
# - "Hard press Home button" switch (summary "Pressure level x of 5") opening the stock sub-page with
#   the Lighter/Stronger slider and the Pressure test
# - "Unlock with Home button" switch
# The stock S9 smali is ported to One UI 9 APIs (main switch preference, SeslSeekBar, resources looked
# up by name). Settings mirrors its values into props that unica_hard_press.rc writes to the touch IC.

DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

APK_DIR="$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk"
NAV_XML="$APK_DIR/res/xml/samsung_navigationbar_settings_new.xml"

[ -f "$NAV_XML" ] || ABORT "Navigation bar settings xml not found"

LOG "- Adding hard press Home button classes to SecSettings"
EVAL "cp -a \"$MODPATH/SecSettings.apk/smali_classes4/.\" \"$APK_DIR/smali_classes4/\""

LOG "- Adding hard press Home button resources to SecSettings"
EVAL "python3 \"$MODPATH/merge_res.py\" \"$MODPATH/SecSettings.apk/res\" \"$APK_DIR/res\""

if ! grep -q "NavigationBarHardPressSwitchPreference" "$NAV_XML"; then
    LOG "- Adding hard press entries to the Navigation bar page"
    sed -i '/<\/PreferenceScreen>/i \
    <com.samsung.android.settings.navigationbar.NavigationBarHardPressSwitchPreference android:title="@string/navigationbar_pressure_sensitivity_title" android:key="navigationbar_hard_press" android:persistent="false" android:order="120" android:fragment="com.samsung.android.settings.navigationbar.NavigationBarHardPressSetting" />\
    <com.samsung.android.settings.navigationbar.NavigationBarUnlockWithHomePreference android:title="@string/navigationbar_unlock_with_home_btn_title" android:key="unlock_with_home_btn" android:persistent="false" android:order="130" />' "$NAV_XML"
fi

install -D -m 644 "$MODPATH/unica_hard_press.rc" "$WORK_DIR/system/system/etc/init/unica_hard_press.rc"
SET_METADATA "system" "system/etc/init/unica_hard_press.rc" 0 0 644 "u:object_r:system_file:s0"

unset APK_DIR NAV_XML
