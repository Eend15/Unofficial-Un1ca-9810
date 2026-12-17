# Samsung's setup wizard opens Play's "additional apps" step whenever any app answers
# android.autoinstalls.config.action.PLAY_AUTO_INSTALL, which our empty config above does.
# Play then fills that step with Google's own list (Drive, Photos, YouTube Music, Google TV)
# and installs it as soon as the phone is online. Always skip the step.
SMALI_PATCH "system" "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk" \
    "smali/com/sec/android/app/SecSetupWizard/wrapper/GooglePAIWrapper.smali" "return" \
    "a()Z" "true" \
    || ABORT "Failed to skip the Play auto-install step in the setup wizard"
