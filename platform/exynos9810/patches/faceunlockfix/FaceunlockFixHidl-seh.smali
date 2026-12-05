
# Samsung-only ISehBiometricsFace 2.0 calls the S9 face HAL never had. One UI 9 makes them
# during registration and unlock; without these, each one is an AbstractMethodError that
# takes system_server down. Authentication and the client callback go to the standard
# paths, the rest report success or "no value".

.method public sehAuthenticate(JILjava/util/ArrayList;)I
    .locals 1

    invoke-virtual {p0, p1, p2}, Lcom/android/server/biometrics/sensors/face/faceunlockfix/FaceunlockFixHidl;->authenticate(J)I

    move-result v0

    return v0
.end method

.method public sehCloseTaSession()V
    .locals 0

    return-void
.end method

.method public sehGetEngineVersion()Ljava/lang/String;
    .locals 1

    const-string v0, ""

    return-object v0
.end method

.method public sehGetFaceTag(Lvendor/samsung/hardware/biometrics/face/V2_0/ISehBiometricsFace$sehGetFaceTagCallback;)V
    .locals 0

    return-void
.end method

.method public sehGetSecurityLevel(Lvendor/samsung/hardware/biometrics/face/V2_0/ISehBiometricsFace$sehGetSecurityLevelCallback;)V
    .locals 0

    return-void
.end method

.method public sehGetTaInfo()Ljava/lang/String;
    .locals 1

    const-string v0, ""

    return-object v0
.end method

.method public sehIsTaSessionClosed()Z
    .locals 1

    const/4 v0, 0x1

    return v0
.end method

.method public sehOpenTaSession()V
    .locals 0

    return-void
.end method

.method public sehPauseEnrollment()I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method

.method public sehResumeEnrollment()I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method

.method public sehSetCallback(Lvendor/samsung/hardware/biometrics/face/V2_0/ISehBiometricsFaceClientCallback;)Landroid/hardware/biometrics/face/V1_0/OptionalUint64;
    .locals 1

    invoke-virtual {p0, p1}, Lcom/android/server/biometrics/sensors/face/faceunlockfix/FaceunlockFixHidl;->setCallback(Landroid/hardware/biometrics/face/V1_0/IBiometricsFaceClientCallback;)Landroid/hardware/biometrics/face/V1_0/OptionalUint64;

    move-result-object v0

    return-object v0
.end method

.method public sehSetFaceTag(Ljava/util/ArrayList;)I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method

.method public sehSetRotation(I)I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method
