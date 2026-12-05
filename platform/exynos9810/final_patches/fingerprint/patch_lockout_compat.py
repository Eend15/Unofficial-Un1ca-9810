#!/usr/bin/env python3
"""Point the One UI 8 BiometricSetting credential views at LockoutCompat.

Android 17 removed LockPatternUtils.getLockoutAttemptDeadline(I)J and
setLockoutAttemptDeadline(II)J. The PIN/password view of the biometric
prompt called them in onAttachedToWindow, so tapping "Use PIN" crashed.
"""
import glob
import os
import re
import shutil
import sys

LPU = "Lcom/android/internal/widget/LockPatternUtils;"
COMPAT = "Lcom/samsung/android/biometrics/app/setting/un1ca/LockoutCompat;"
CALLS = {
    "getLockoutAttemptDeadline(I)J": f"getLockoutAttemptDeadline({LPU}I)J",
    "setLockoutAttemptDeadline(II)J": f"setLockoutAttemptDeadline({LPU}II)J",
}

# Android 17 also changed LockPatternChecker.OnVerifyCallback to
# onVerified(VerifyCredentialResponse); the old callbacks never got called
# and the PIN view froze after entering the PIN.
VERIFY_CB = "Lcom/android/internal/widget/LockPatternChecker$OnVerifyCallback;"
VCR = "Lcom/android/internal/widget/VerifyCredentialResponse;"
OLD_VERIFY = f"onVerified({VCR}I)V"
NEW_VERIFY = f"onVerified({VCR})V"
BRIDGE = f"""
.method public final onVerified({VCR})V
    .locals 1

    invoke-static {{{{p1}}}}, {COMPAT}->getTimeoutMs({VCR})I

    move-result v0

    invoke-virtual {{{{p0, p1, v0}}}}, {{cls}}->{OLD_VERIFY}

    return-void
.end method
"""


def main():
    apk_dir, compat_smali = sys.argv[1], sys.argv[2]
    pattern = re.compile(
        r"invoke-virtual \{([^}]*)\}, " + re.escape(LPU) + r"->("
        + "|".join(re.escape(k) for k in CALLS) + r")"
    )
    patched = 0
    for path in glob.glob(os.path.join(apk_dir, "smali*", "**", "*.smali"), recursive=True):
        with open(path, encoding="utf-8") as f:
            text = f.read()
        new, n = pattern.subn(
            lambda m: f"invoke-static {{{m.group(1)}}}, {COMPAT}->{CALLS[m.group(2)]}", text
        )
        if n:
            with open(path, "w", encoding="utf-8") as f:
                f.write(new)
            patched += n
    bridged = 0
    for path in glob.glob(os.path.join(apk_dir, "smali*", "**", "*.smali"), recursive=True):
        with open(path, encoding="utf-8") as f:
            text = f.read()
        if f".implements {VERIFY_CB}" not in text or NEW_VERIFY in text:
            continue
        if OLD_VERIFY not in text:
            sys.exit(f"Unexpected OnVerifyCallback without the old method: {path}")
        cls = re.search(r"^\.class .* (L[^;]+;)", text, re.M).group(1)
        with open(path, "a", encoding="utf-8") as f:
            f.write(BRIDGE.format(cls=cls))
        bridged += 1
    if bridged == 0 and patched:
        sys.exit("No OnVerifyCallback implementations found")
    print(f"Bridged {bridged} verify callbacks")

    if not glob.glob(os.path.join(apk_dir, "smali*", "com", "samsung", "android", "biometrics",
                                  "app", "setting", "un1ca", "LockoutCompat.smali")):
        if patched == 0:
            sys.exit("No LockPatternUtils lockout calls found")
        dest = os.path.join(apk_dir, "smali", "com", "samsung", "android", "biometrics",
                            "app", "setting", "un1ca")
        os.makedirs(dest, exist_ok=True)
        shutil.copy(compat_smali, os.path.join(dest, "LockoutCompat.smali"))
    print(f"Patched {patched} lockout calls")


if __name__ == "__main__":
    main()
