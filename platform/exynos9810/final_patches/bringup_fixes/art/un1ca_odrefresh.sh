#!/system/bin/sh
# Stand-in for odsign on Exynos9810 (see un1ca_odrefresh.rc).

# No signing key is used; let init raise the keystore boot level right away.
setprop odsign.key.done 1

# Reuse valid ART artifacts; recompile only what is stale after a framework change.
/apex/com.android.art/bin/odrefresh --compile
RC=$?

# odrefresh: 0 = artifacts already valid, 80 = compiled successfully.
case "$RC" in
    0|80) setprop odsign.verification.success 1 ;;
    *)    setprop odsign.verification.success 0 ;;
esac
log -t un1ca_odrefresh "odrefresh --compile exited $RC"

# Always release Zygote, even if compilation failed.
setprop odsign.verification.done 1
