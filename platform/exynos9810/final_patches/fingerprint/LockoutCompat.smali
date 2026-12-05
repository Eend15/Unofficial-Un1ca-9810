.class public final Lcom/samsung/android/biometrics/app/setting/un1ca/LockoutCompat;
.super Ljava/lang/Object;
.source "LockoutCompat.java"


# Android 17 removed LockPatternUtils.getLockoutAttemptDeadline(int) and
# setLockoutAttemptDeadline(int, int). The lockout end time is now kept by
# the lock settings service as a Duration since boot.

.method public static getLockoutAttemptDeadline(Lcom/android/internal/widget/LockPatternUtils;I)J
    .locals 4

    invoke-virtual {p0, p1}, Lcom/android/internal/widget/LockPatternUtils;->getLockoutEndTime(I)Ljava/time/Duration;

    move-result-object v0

    invoke-virtual {v0}, Ljava/time/Duration;->toMillis()J

    move-result-wide v0

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    cmp-long v2, v0, v2

    if-gtz v2, :cond_0

    const-wide/16 v0, 0x0

    :cond_0
    return-wide v0
.end method

# Android 17 passes the lockout timeout inside VerifyCredentialResponse
# instead of as a second onVerified() argument.
.method public static getTimeoutMs(Lcom/android/internal/widget/VerifyCredentialResponse;)I
    .locals 2

    invoke-virtual {p0}, Lcom/android/internal/widget/VerifyCredentialResponse;->getTimeout()Ljava/time/Duration;

    move-result-object p0

    if-nez p0, :cond_0

    const/4 p0, 0x0

    return p0

    :cond_0
    invoke-virtual {p0}, Ljava/time/Duration;->toMillis()J

    move-result-wide v0

    long-to-int p0, v0

    return p0
.end method

.method public static setLockoutAttemptDeadline(Lcom/android/internal/widget/LockPatternUtils;II)J
    .locals 4

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    int-to-long v2, p2

    add-long/2addr v0, v2

    return-wide v0
.end method
