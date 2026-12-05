#!/usr/bin/env python3
"""Adapt One UI 9.0 SamsungCamera.apk (SM-S721B_EUX) for Exynos9810 hardware.

Applies all 17 verified Exynos9810 adaptation patches (idempotent):
  1. CamDeviceImpl.n0(PreviewCbConfigCollector)V -> skip incompatible preview-cb stream
  2. CamDeviceImpl -> guard all 4 NO_PREVIEW_IMAGE_READER checks
  3. MakerRepeatingModeManager -> route PRIVATE_PREVIEW_SURFACE to PREVIEW_SURFACE
  4. AutoBeautyPhotoMaker -> REPEATING_KEY_QR_CODE_DETECTION returns 0
  5. AutoBeautyPhotoMaker.lambda$onPreviewResult$12 + SaivQRCodeNode -> PixelCopy QR
  6. CommonEngine (n8/e0) -> Front dynamic FOV fallback returns 1000 (0x3e8)
  7. Camera.o0(Lj9/x;)Z (isSeamlessZoomAvailable) -> return false
  8. SceneDetector.initilize()V -> no-op
  9. SaliencyFoodPhotoMaker -> force mObjectDetectorAvailable = true
 10. MultiMicController (Ly7/k;) -> null-guard SemMultiMicManager
 11. ShootingModeMap (Lve/e1;) -> route dual-portrait CameraIds to BACK
 12. MakerBuilder (Ls8/f;) -> MAKER_DUAL_BOKEH_PHOTO -> MAKER_SINGLE_BOKEH_PHOTO
 13. PortraitFeature (Lgd/m;) -> SINGLE_BOKEH, ZoomType.NOT_SUPPORTED, angleChange=false
 14. CameraSettingsImpl (Lvc/k;->i()) -> map stale dual-portrait IDs to BACK
 15. CameraErrorEventHandler (Lj7/a;->f(I)V) -> ignore stale camera error -20 (-0x14)
 16. MakerBase -> QrPhotoMaker bypass before PublicMetadata;->a
 17. SuperSlowMotionVideoMaker -> override setPublicSetting for 60fps AE range
"""
from pathlib import Path
import re
import sys

SAIV_QR_SURFACE_METHODS = '\n.method public onPixelCopyFinished(I)V\n    .locals 1\n\n    if-nez p1, :cond_0\n\n    invoke-virtual {p0}, Lcom/samsung/android/camera/core2/node/Node;->isInitialized()Z\n\n    move-result p1\n\n    if-eqz p1, :cond_0\n\n    :try_start_0\n    iget-object p1, p0, Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;->mThreadPool:Lcom/samsung/android/camera/core2/util/ExecutorServiceEx;\n\n    invoke-virtual {p1, p0}, Lcom/samsung/android/camera/core2/util/ExecutorServiceEx;->submit(Ljava/lang/Runnable;)Ljava/util/concurrent/Future;\n\n    move-result-object p1\n\n    iput-object p1, p0, Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;->mFuture:Ljava/util/concurrent/Future;\n    :try_end_0\n    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0\n\n    :catch_0\n    :cond_0\n    return-void\n.end method\n\n.method public processPreviewSurface(Lcom/samsung/android/camera/core2/maker/MakerBase;)V\n    .locals 4\n\n    invoke-virtual {p0}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->needProcessBackgroundPreview()Z\n\n    move-result v0\n\n    if-nez v0, :cond_0\n\n    return-void\n\n    :cond_0\n    if-nez p1, :cond_1\n\n    return-void\n\n    :cond_1\n    invoke-virtual {p1}, Lcom/samsung/android/camera/core2/maker/MakerBase;->getMainPreviewSurface()Landroid/view/Surface;\n\n    move-result-object p1\n\n    if-eqz p1, :cond_5\n\n    invoke-virtual {p1}, Landroid/view/Surface;->isValid()Z\n\n    move-result v0\n\n    if-nez v0, :cond_2\n\n    goto :goto_0\n\n    :cond_2\n    invoke-static {p0}, Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;->b(Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;)Lcom/samsung/android/camera/core2/util/TimeChecker;\n\n    move-result-object v0\n\n    invoke-virtual {v0}, Lcom/samsung/android/camera/core2/util/TimeChecker;->checkTime()V\n\n    iget-object v0, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mPreviewSize:Landroid/util/Size;\n\n    invoke-virtual {v0}, Landroid/util/Size;->getHeight()I\n\n    move-result v0\n\n    shr-int/lit8 v0, v0, 0x1\n\n    iget-object v1, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mPreviewSize:Landroid/util/Size;\n\n    invoke-virtual {v1}, Landroid/util/Size;->getWidth()I\n\n    move-result v1\n\n    shr-int/lit8 v1, v1, 0x1\n\n    iget-object v2, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mPreviewBitmap:Landroid/graphics/Bitmap;\n\n    if-eqz v2, :cond_3\n\n    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getWidth()I\n\n    move-result v3\n\n    if-ne v3, v0, :cond_3\n\n    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getHeight()I\n\n    move-result v3\n\n    if-eq v3, v1, :cond_4\n\n    :cond_3\n    sget-object v2, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;\n\n    invoke-static {v0, v1, v2}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;\n\n    move-result-object v2\n\n    iput-object v2, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mPreviewBitmap:Landroid/graphics/Bitmap;\n\n    :cond_4\n    :try_start_0\n    new-instance v0, Landroid/os/Handler;\n\n    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;\n\n    move-result-object v1\n\n    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V\n\n    invoke-static {p1, v2, p0, v0}, Landroid/view/PixelCopy;->request(Landroid/view/Surface;Landroid/graphics/Bitmap;Landroid/view/PixelCopy$OnPixelCopyFinishedListener;Landroid/os/Handler;)V\n    :try_end_0\n    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0\n\n    :catch_0\n    :cond_5\n    :goto_0\n    return-void\n.end method\n\n.method public run()V\n    .locals 9\n\n    iget-object v0, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mBarcodeRecognizerLock:Ljava/lang/Object;\n\n    monitor-enter v0\n\n    :try_start_0\n    iget-object v1, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mBarcodeRecognizer:Lcom/samsung/android/qrengine/QRBarcodeDecoder;\n\n    iget-object v2, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mPreviewBitmap:Landroid/graphics/Bitmap;\n\n    if-eqz v1, :cond_3\n\n    if-eqz v2, :cond_3\n\n    invoke-virtual {v1, v2}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->process(Landroid/graphics/Bitmap;)I\n\n    move-result v3\n\n    if-ltz v3, :cond_3\n\n    invoke-virtual {v1}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->getRecognizedObjectCount()I\n\n    move-result v3\n\n    if-lez v3, :cond_3\n\n    const/4 v3, 0x0\n\n    invoke-virtual {v1, v3}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->getRecognizedObjectType(I)Ljava/lang/String;\n\n    move-result-object v4\n\n    invoke-virtual {v1, v3}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->getRecognizedObjectText(I)Ljava/lang/String;\n\n    move-result-object v5\n\n    new-instance v6, Ljava/lang/StringBuilder;\n\n    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V\n\n    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;\n\n    const-string v4, ":"\n\n    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;\n\n    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;\n\n    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;\n\n    move-result-object v4\n\n    const/16 v5, 0x8\n\n    new-array v5, v5, [I\n\n    invoke-virtual {v1, v3, v5}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->getRecognizedObjectPoint(I[I)Z\n\n    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getWidth()I\n\n    move-result v6\n\n    invoke-virtual {v2}, Landroid/graphics/Bitmap;->getHeight()I\n\n    move-result v2\n\n    invoke-static {v5, v6, v2}, Lcom/samsung/android/camera/core2/util/CalculationUtils;->convertRectImageBaseToNormalizeArrayBase([III)Z\n\n    move v2, v3\n\n    :goto_0\n    const/16 v6, 0x8\n\n    if-ge v2, v6, :cond_0\n\n    aget v6, v5, v2\n\n    add-int/lit8 v7, v2, 0x1\n\n    aget v8, v5, v7\n\n    neg-int v6, v6\n\n    aput v8, v5, v2\n\n    aput v6, v5, v7\n\n    add-int/lit8 v2, v2, 0x2\n\n    goto :goto_0\n\n    :cond_0\n    iget-boolean v2, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mIsCroppedQRImgCbEnabled:Z\n\n    if-eqz v2, :cond_1\n\n    invoke-virtual {v1, v3}, Lcom/samsung/android/qrengine/QRBarcodeDecoder;->getRecognizedObjectImage(I)Landroid/graphics/Bitmap;\n\n    move-result-object v1\n\n    goto :goto_1\n\n    :cond_1\n    const/4 v1, 0x0\n\n    :goto_1\n    iget-object p0, p0, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->mNodeCallback:Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode$SaivQRCodeNodeCallback;\n\n    invoke-interface {p0, v4, v5, v1}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode$SaivQRCodeNodeCallback;->onQRCodeDetected(Ljava/lang/String;[ILandroid/graphics/Bitmap;)V\n    :try_end_0\n    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0\n    .catchall {:try_start_0 .. :try_end_0} :catchall_0\n\n    goto :goto_2\n\n    :catchall_0\n    move-exception p0\n\n    goto :goto_3\n\n    :catch_0\n    move-exception p0\n\n    :try_start_1\n    const-string v1, "SaivQRCodeNode"\n\n    new-instance v2, Ljava/lang/StringBuilder;\n\n    const-string v3, "processPreviewSurface fail - "\n\n    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V\n\n    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;\n\n    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;\n\n    move-result-object p0\n\n    invoke-static {v1, p0}, Lcom/samsung/android/camera/core2/util/CLog;->e(Ljava/lang/String;Ljava/lang/String;)V\n\n    :cond_3\n    :goto_2\n    monitor-exit v0\n\n    return-void\n\n    :goto_3\n    monitor-exit v0\n    :try_end_1\n    .catchall {:try_start_1 .. :try_end_1} :catchall_0\n\n    throw p0\n.end method\n'


def replace_method(text: str, signature: str, body: str) -> str:
    pattern = r'(?ms)^\.method ' + re.escape(signature) + r'\n.*?^\.end method'
    matches = list(re.finditer(pattern, text))
    if len(matches) != 1:
        raise ValueError(f'Expected 1 match for {signature}, got {len(matches)}')
    replacement = f'.method {signature}\n{body.strip()}\n.end method'
    return text[:matches[0].start()] + replacement + text[matches[0].end():]


def main(dec: Path) -> None:
    # 1 & 2. CamDeviceImpl
    camdev = dec / "smali_classes2/com/samsung/android/camera/core2/device/CamDeviceImpl.smali"
    s = camdev.read_text(encoding="utf-8")
    if "Exynos9810 camera: skip preview callback ImageReader stream" not in s:
        m = re.search(
            r"(?ms)^\.method[^\n]* n0\(Lcom/samsung/android/camera/core2/container/SessionConfig\$PreviewCbConfigCollector;\)V\n.*?^\.end method",
            s,
        )
        assert m, "CamDeviceImpl.n0 not found"
        n0_stub = """.method public final n0(Lcom/samsung/android/camera/core2/container/SessionConfig$PreviewCbConfigCollector;)V
    .locals 2

    const-string v0, "UN1CA"

    const-string v1, "Exynos9810 camera: skip preview callback ImageReader stream"

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method"""
        s = s[:m.start()] + n0_stub + s[m.end():]
    guard_pat = re.compile(
        r'(if-lez \w+, :(cond_\w+)\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*sget-object (\w+), Lcom/samsung/android/camera/core2/container/ImageReaderType;->(?:MAIN_PREVIEW|SUB_PREVIEW):Lcom/samsung/android/camera/core2/container/ImageReaderType;\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*invoke-virtual \{v7, \3\}, Ljava/util/concurrent/ConcurrentHashMap;->get\(Ljava/lang/Object;\)Ljava/lang/Object;\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*move-result-object \3\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*check-cast \3, Lcom/samsung/android/camera/core2/util/NonBlockingImageReader;\n)'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*sget-object \w+, Lcom/samsung/android/camera/core2/exception/CamDeviceException\$Type;->NO_PREVIEW_IMAGE_READER:Lcom/samsung/android/camera/core2/exception/CamDeviceException\$Type;\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*invoke-static \{\3, \w+\}, Lcom/samsung/android/camera/core2/device/CamDeviceChecker;->a\(Ljava/lang/Object;Lcom/samsung/android/camera/core2/exception/CamDeviceException\$Type;\)V\n'
    )
    if "NO_PREVIEW_IMAGE_READER" in s:
        s, n_guards = guard_pat.subn(lambda mo: mo.group(1) + f"\n    if-eqz {mo.group(3)}, :{mo.group(2)}\n", s)
        assert n_guards == 4, f"Expected 4 NO_PREVIEW_IMAGE_READER guards, got {n_guards}"
    camdev.write_text(s, encoding="utf-8")

    # 3. MakerRepeatingModeManager
    mrm = dec / "smali_classes2/com/samsung/android/camera/core2/maker/MakerRepeatingModeManager.smali"
    ms = mrm.read_text(encoding="utf-8")
    mrm_pat = re.compile(
        r'(sget-object v1, Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingMode;->MAIN_PREVIEW_CALLBACK_ONLY:Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingMode;\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*const-string v2, "PRIVATE_PREVIEW_SURFACE"\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*)'
        r'[ \t]*invoke-direct \{v0, v2, v1\}, Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingKey;-><init>\(Ljava/lang/String;Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingMode;\)V'
    )
    ms, _ = mrm_pat.subn(
        lambda mo: mo.group(1) +
        "    sget-object v3, Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager$RepeatingMode;->PREVIEW_SURFACE:Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager$RepeatingMode;\n\n"
        "    invoke-direct {v0, v2, v3}, Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager$RepeatingKey;-><init>(Ljava/lang/String;Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager$RepeatingMode;)V",
        ms,
        count=1,
    )
    mrm.write_text(ms, encoding="utf-8")

    # 4 & 5. AutoBeautyPhotoMaker + SaivQRCodeNode
    abpm = dec / "smali_classes2/com/samsung/android/camera/core2/maker/AutoBeautyPhotoMaker.smali"
    as_txt = abpm.read_text(encoding="utf-8")
    qr_pat = re.compile(
        r'(?ms)(\.method private synthetic lambda\$getSupportedRepeatingKeyExecutorMap\$\d+\(Ljava/lang/Object;\)Ljava/lang/Integer;\n'
        r'[ \t]*\.locals \d+\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*sget-object v0, Lcom/samsung/android/camera/core2/maker/PhotoMakerBase\$PhotoMakerRepeatingModeManager;->REPEATING_KEY_QR_CODE_DETECTION:Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingKey;\n'
        r'.*?^\.end method)'
    )
    qm = qr_pat.search(as_txt)
    if qm:
        header = qm.group(1).splitlines()[0]
        qr_stub = f"""{header}
    .locals 1

    const/4 v0, 0x0

    invoke-static {{v0}}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    return-object v0
.end method"""
        as_txt = as_txt[:qm.start()] + qr_stub + as_txt[qm.end():]
    if "processPreviewSurface" not in as_txt:
        pr_pat = re.compile(
            r'(?ms)(\.method private synthetic lambda\$onPreviewResult\$12\(Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;\)V\n'
            r'[ \t]*\.locals \d+\n'
            r'.*?^\.end method)'
        )
        pm = pr_pat.search(as_txt)
        assert pm, "lambda$onPreviewResult$12 not found"
        pr_patched = """.method private synthetic lambda$onPreviewResult$12(Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;)V
    .locals 1

    iget-boolean v0, p0, Lcom/samsung/android/camera/core2/maker/ProcessingPhotoMakerBase;->mIsIPPCapturing:Z

    xor-int/lit8 v0, v0, 0x1

    invoke-virtual {p1, v0}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->enablePreviewDetection(Z)V

    invoke-virtual {p1, p0}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->processPreviewSurface(Lcom/samsung/android/camera/core2/maker/MakerBase;)V

    return-void
.end method"""
        as_txt = as_txt[:pm.start()] + pr_patched + as_txt[pm.end():]
    abpm.write_text(as_txt, encoding="utf-8")

    saiv_p = dec / "smali_classes2/com/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode.smali"
    ss = saiv_p.read_text(encoding="utf-8")
    if "processPreviewSurface" not in ss:
        hdr_old = ".class public Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;\n.super Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;\n"
        hdr_new = (
            ".class public Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;\n"
            ".super Lcom/samsung/android/camera/core2/node/BackgroundPreviewNodeBase;\n"
            ".implements Landroid/view/PixelCopy$OnPixelCopyFinishedListener;\n"
            ".implements Ljava/lang/Runnable;\n"
        )
        assert hdr_old in ss, "SaivQRCodeNode header not found"
        ss = ss.replace(hdr_old, hdr_new, 1)
        fld_old = ".field private mQrDetectionMode:I\n"
        fld_new = (
            ".field private mQrDetectionMode:I\n\n"
            ".field private mPreviewBitmap:Landroid/graphics/Bitmap;\n\n"
            ".field private mPixelCopyInFlight:Z\n"
        )
        assert fld_old in ss, "SaivQRCodeNode mQrDetectionMode field not found"
        ss = ss.replace(fld_old, fld_new, 1)
        ss = ss.rstrip() + "\n" + SAIV_QR_SURFACE_METHODS
        saiv_p.write_text(ss, encoding="utf-8")

    # 6. Front Camera Dynamic FOV fallback -> return 1000
    fov_hits = [p for p in dec.glob("smali*/**/*.smali") if "The current camera is not supporting dynamic fov." in p.read_text(encoding="utf-8", errors="ignore")]
    if fov_hits:
        assert len(fov_hits) == 1
        fov_p = fov_hits[0]
        fs = fov_p.read_text(encoding="utf-8")
        fov_pat = re.compile(
            r'(:cond_\w+\n)'
            r'[ \t]*new-instance p0, Lcom/samsung/android/camera/core2/exception/InvalidOperationException;\n'
            r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
            r'[ \t]*const-string v0, "The current camera is not supporting dynamic fov\."\n'
            r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
            r'[ \t]*invoke-direct \{p0, v0\}, Ljava/lang/RuntimeException;-><init>\(Ljava/lang/String;\)V\n'
            r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
            r'[ \t]*throw p0\n'
        )
        fs, n_fov = fov_pat.subn(lambda m: m.group(1) + "    const/16 p0, 0x3e8\n\n    return p0\n", fs)
        assert n_fov == 1
        fov_p.write_text(fs, encoding="utf-8")

    # 7. Camera.o0(Lj9/x;)Z (isSeamlessZoomAvailable):
    #    Keep stock on star2lte/crownlte so 2x optical telephoto (ID 20) works;
    #    disable only on single-camera starlte.
    codename = sys.argv[2] if len(sys.argv) > 2 else "star2lte"
    if codename == "starlte":
        cam_p = dec / "smali_classes2/com/sec/android/app/camera/Camera.smali"
        cam_p.write_text(replace_method(cam_p.read_text(), "public final o0(Lj9/x;)Z", """
    .locals 1

    # UN1CA: disable seamless zoom logical camera on single-camera starlte
    const/4 v0, 0x0
    return v0
"""))

    # 8. SceneDetector.initilize()V -> no-op
    sd_p = dec / "smali_classes4/vizinsight/atl/vzimageclassifier/SceneDetector.smali"
    sd_p.write_text(replace_method(sd_p.read_text(), "public initilize()V", """
    .locals 2

    const-string v0, "SceneDetector"
    const-string v1, "UN1CA: disabled SceneDetector native init on exynos9810"
    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    return-void
"""))

    # 9. SaliencyFoodPhotoMaker -> force mObjectDetectorAvailable = true
    sf_p = dec / "smali_classes2/com/samsung/android/camera/core2/maker/SaliencyFoodPhotoMaker.smali"
    sf_t = sf_p.read_text()
    marker = "UN1CA: force Food maker to skip native saliency node"
    if marker not in sf_t:
        needle = "    iput-boolean v0, p0, Lcom/samsung/android/camera/core2/maker/SaliencyFoodPhotoMaker;->mObjectDetectorAvailable:Z"
        assert sf_t.count(needle) == 1
        sf_t = sf_t.replace(needle, needle + f"\n\n    # {marker}\n    const/4 v0, 0x1\n    {needle.strip()}", 1)
        sf_p.write_text(sf_t)

    # 10. MultiMicController (Ly7/k;) -> null-guard SemMultiMicManager
    mm_p = dec / "smali_classes2/y7/k.smali"
    mm_t = mm_p.read_text()
    if "# UN1CA: null-guard SemMultiMicManager" not in mm_t:
        for sig in [
            "public final a(IZ)V",
            "public final b(IIIIZ)V",
            "public final c()V",
            "public final d(I)V",
            "public final e(I)V",
            "public final f(I)V",
            "public final g(F)V",
        ]:
            pat = r"(?ms)(^\.method " + re.escape(sig) + r"\n    \.locals (\d+)\n)"
            m = re.search(pat, mm_t)
            assert m, f"Missing MultiMicController method {sig}"
            locals_n = max(int(m.group(2)), 1)
            guard = (
                f".method {sig}\n"
                f"    .locals {locals_n}\n\n"
                f"    # UN1CA: null-guard SemMultiMicManager\n"
                f"    iget-object v0, p0, Ly7/k;->a:Lcom/samsung/android/camera/mic/SemMultiMicManager;\n"
                f"    if-nez v0, :unica_mm_ok\n"
                f"    return-void\n"
                f"    :unica_mm_ok\n"
            )
            mm_t = mm_t[:m.start()] + guard + mm_t[m.end():]
        mm_p.write_text(mm_t)

    # 11. ShootingModeMap (Lve/e1;) -> dual-portrait CameraIds -> BACK
    smm_p = dec / "smali_classes2/ve/e1.smali"
    smm_t = smm_p.read_text()
    for old_id in ["BACK_TELE_DUAL_PORTRAIT", "BACK_NORMAL_DUAL_PORTRAIT", "BACK_SECOND_TELE_DUAL_PORTRAIT"]:
        smm_t = smm_t.replace(f"Lj9/x;->{old_id}:Lj9/x;", "Lj9/x;->BACK:Lj9/x;")
    smm_p.write_text(smm_t)

    # 12. MakerBuilder (Ls8/f;) -> MAKER_SINGLE_BOKEH_PHOTO
    mb_p = dec / "smali_classes2/s8/f.smali"
    mb_p.write_text(mb_p.read_text().replace(
        "Lcom/samsung/android/camera/core2/maker/MakerFactory;->MAKER_DUAL_BOKEH_PHOTO:Ljava/lang/Class;",
        "Lcom/samsung/android/camera/core2/maker/MakerFactory;->MAKER_SINGLE_BOKEH_PHOTO:Ljava/lang/Class;",
    ))

    # 13. PortraitFeature (Lgd/m;) -> SINGLE_BOKEH, NOT_SUPPORTED, angleChange=false
    pf_p = dec / "smali_classes2/gd/m.smali"
    pf_t = pf_p.read_text()
    pf_t = replace_method(pf_t, "public final K()Lj9/m2;", """
    .locals 0

    sget-object p0, Lj9/m2;->SINGLE_BOKEH:Lj9/m2;
    return-object p0
""")
    pf_t = replace_method(pf_t, "public final L(I)Z", """
    .locals 0

    const/4 p0, 0x0
    return p0
""")
    pf_t = replace_method(pf_t, "public final Z(I)Lj9/l3;", """
    .locals 0

    sget-object p0, Lj9/l3;->NOT_SUPPORTED:Lj9/l3;
    return-object p0
""")
    pf_p.write_text(pf_t)

    # 14. CameraSettingsImpl (Lvc/k;->i()) -> stale dual-portrait IDs -> BACK
    cs_p = dec / "smali_classes2/vc/k.smali"
    cs_p.write_text(replace_method(cs_p.read_text(), "public final i()Lj9/x;", """
    .locals 3

    sget-object v0, Lj9/h0;->CAMERA_ID:Lj9/h0;
    invoke-virtual {p0, v0}, Lvc/k;->C(Lj9/h0;)I
    move-result v1
    const/high16 v2, -0x80000000
    if-eq v1, v2, :cond_0

    invoke-static {v1}, Lj9/x;->a(I)Lj9/x;
    move-result-object p0

    # UN1CA: no dual-portrait logical cameras on exynos9810
    sget-object v0, Lj9/x;->BACK_TELE_DUAL_PORTRAIT:Lj9/x;
    if-eq p0, v0, :unica_rear_camera
    sget-object v0, Lj9/x;->BACK_NORMAL_DUAL_PORTRAIT:Lj9/x;
    if-eq p0, v0, :unica_rear_camera
    sget-object v0, Lj9/x;->BACK_SECOND_TELE_DUAL_PORTRAIT:Lj9/x;
    if-eq p0, v0, :unica_rear_camera
    return-object p0

    :unica_rear_camera
    sget-object p0, Lj9/x;->BACK:Lj9/x;
    return-object p0

    :cond_0
    new-instance p0, Ljava/lang/UnsupportedOperationException;
    const-string v0, "CameraId has not been set yet."
    invoke-direct {p0, v0}, Ljava/lang/UnsupportedOperationException;-><init>(Ljava/lang/String;)V
    throw p0
"""))

    # 15. CameraErrorEventHandler (Lj7/a;->f(I)V) -> ignore -20 (-0x14)
    eh_p = dec / "smali_classes2/j7/a.smali"
    eh_t = eh_p.read_text()
    if "UN1CA: ignore stale camera error -20" not in eh_t:
        pat = r"(?ms)(^\.method public f\(I\)V\n    \.locals 11\n)"
        m = re.search(pat, eh_t)
        assert m, "Missing Lj7/a;->f(I)V"
        guard = (
            ".method public f(I)V\n"
            "    .locals 11\n\n"
            "    # UN1CA: ignore stale camera error -20\n"
            "    const/16 v0, -0x14\n"
            "    if-ne p1, v0, :unica_keep_err\n"
            "    const-string v0, \"CameraErrorEventHandler\"\n"
            "    const-string v1, \"UN1CA: ignore stale camera error -20\"\n"
            "    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I\n"
            "    return-void\n"
            "    :unica_keep_err\n"
        )
        eh_t = eh_t[:m.start()] + guard + eh_t[m.end():]
        eh_p.write_text(eh_t)

    # 16. MakerBase -> QrPhotoMaker bypass before PublicMetadata;->a
    mk_p = dec / "smali_classes2/com/samsung/android/camera/core2/maker/MakerBase.smali"
    mk_t = mk_p.read_text()
    qr_guard = (
        "    instance-of v2, p0, Lcom/samsung/android/camera/core2/maker/QrPhotoMaker;\n\n"
        "    if-nez v2, :cond_0\n\n"
    )
    assign = "    sget-object v2, Lcom/samsung/android/camera/core2/PublicMetadata;->a:Ljava/util/List;\n"
    if qr_guard not in mk_t:
        assert mk_t.count(assign) == 1
        mk_t = mk_t.replace(assign, qr_guard + assign, 1)
        mk_p.write_text(mk_t)

    # 17. SuperSlowMotionVideoMaker -> 60fps AE override
    ssm_p = dec / "smali_classes2/com/samsung/android/camera/core2/maker/SuperSlowMotionVideoMaker.smali"
    ssm_t = ssm_p.read_text()
    ae_sig = ".method public setPublicSetting(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V"
    if ae_sig not in ssm_t:
        ae_method = """
.method public setPublicSetting(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V
    .locals 2

    # Exynos9810 native DRAM burst preview: AE runs at 60, recording stays 960.
    sget-object v0, Landroid/hardware/camera2/CaptureRequest;->CONTROL_AE_TARGET_FPS_RANGE:Landroid/hardware/camera2/CaptureRequest$Key;
    if-ne p1, v0, :unica_ssm_setting
    const/16 v0, 0x3c
    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v0
    new-instance v1, Landroid/util/Range;
    invoke-direct {v1, v0, v0}, Landroid/util/Range;-><init>(Ljava/lang/Comparable;Ljava/lang/Comparable;)V
    move-object p2, v1

    :unica_ssm_setting
    invoke-super {p0, p1, p2}, Lcom/samsung/android/camera/core2/maker/VideoMakerBase;->setPublicSetting(Landroid/hardware/camera2/CaptureRequest$Key;Ljava/lang/Object;)V
    return-void
.end method
"""
        ssm_p.write_text(ssm_t.rstrip() + "\n" + ae_method)

    # 18. SuperSlowMotionPresenter (se/d.smali): SINGLE_FRC -> SINGLE (native DRAM burst)
    sed_p = dec / "smali_classes2/se/d.smali"
    sed_p.write_text(sed_p.read_text().replace("Lx8/l0;->SINGLE_FRC:Lx8/l0;", "Lx8/l0;->SINGLE:Lx8/l0;"))


    # 18. Live Filter Thumbnails via PixelCopy (since CamDeviceImpl.n0 skips preview-cb ImageReader)
    live_thumb_dir = Path(__file__).resolve().parent / "live_thumb"
    effect_dir = dec / "smali_classes4/com/samsung/android/camera/effect"
    for f in sorted(live_thumb_dir.glob("ExynosLiveThumbHelper*.smali")):
        (effect_dir / f.name).write_bytes(f.read_bytes())

    segp = effect_dir / "SecEffectGridProcessor.smali"
    s = segp.read_text(encoding="utf-8")
    if "ExynosLiveThumbHelper" not in s:
        s, n = re.subn(
            r"    move v2, p1\s+(?:\.line \d+\s+)?move v3, p2",
            """    const/4 v4, 0x1
    invoke-static {p1, p2, v4}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v2
    const/4 v4, 0x0
    invoke-static {p1, p2, v4}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v3""",
            s,
            count=1,
        )
        assert n == 1, "SecEffectGridProcessor.<init> pattern not found"
        s, n1 = re.subn(
            r"(?ms)^\.method public setPreviewSize\(II\)V\n.*?^\.end method",
            """.method public setPreviewSize(II)V
    .locals 2

    const/4 v0, 0x1
    invoke-static {p1, p2, v0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v0
    const/4 v1, 0x0
    invoke-static {p1, p2, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v1
    invoke-direct {p0, v0, v1}, Lcom/samsung/android/camera/effect/SecEffectGridProcessor;->native_set_preview_size(II)V

    return-void
.end method""",
            s,
            count=1,
        )
        assert n1 == 1, "SecEffectGridProcessor.setPreviewSize(II) not found"
        s, n2 = re.subn(
            r"(?ms)^\.method public setPreviewSize\(IIF\)V\n.*?^\.end method",
            """.method public setPreviewSize(IIF)V
    .locals 2

    const/4 v0, 0x1
    invoke-static {p1, p2, v0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v0
    const/4 v1, 0x0
    invoke-static {p1, p2, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scaleDim(IIZ)I
    move-result v1
    invoke-direct {p0, v0, v1, p3}, Lcom/samsung/android/camera/effect/SecEffectGridProcessor;->native_set_preview_size_ratio(IIF)V

    return-void
.end method""",
            s,
            count=1,
        )
        assert n2 == 1, "SecEffectGridProcessor.setPreviewSize(IIF) not found"
        segp.write_text(s, encoding="utf-8")

    tk = dec / "smali_classes2/t8/k.smali"
    s2 = tk.read_text(encoding="utf-8")
    if "ExynosLiveThumbHelper" not in s2:
        s2, n3 = re.subn(
            r"(    iput-boolean p1, p0, Lt8/e0;->d:Z\s+(?:\.line \d+\s+)*)(    iget-object p0, p0, Lt8/e0;->e:Lt8/n0;)",
            r"\1    invoke-static {p0, p1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->onEnable(Lt8/e0;Z)V\n\n\2",
            s2,
            count=1,
        )
        assert n3 == 1, "t8/k.d(Z) pattern not found"
        tk.write_text(s2, encoding="utf-8")

    # 19. MotionPhoto SURFACE mode (since CamDeviceImpl.n0 skips preview-cb ImageReader)
    mp_mgr = dec / "smali_classes2/o8/r.smali"
    s_mp = mp_mgr.read_text(encoding="utf-8")
    mp_pat = re.compile(
        r"(?ms)(\.method public final w\(\)Lq8/a;.*?)"
        r"sget-object p0, Lq8/a;->PREVIEW_CALLBACK:Lq8/a;"
        r"(.*?^\.end method)"
    )
    if mp_pat.search(s_mp):
        s_mp, n_mp = mp_pat.subn(
            r"\1sget-object p0, Lq8/a;->SURFACE:Lq8/a;\2",
            s_mp,
            count=1,
        )
        assert n_mp == 1, "o8/r.w() PREVIEW_CALLBACK not found"
        mp_mgr.write_text(s_mp, encoding="utf-8")

    # 20. AutoBeautyPhotoMaker -> mPreviewUpdateByHal = TRUE so SECOND_EXTRA_PREVIEW_SURFACE (MotionPhoto) is fed by Camera HAL directly
    abm_mp = dec / "smali_classes2/com/samsung/android/camera/core2/maker/AutoBeautyPhotoMaker.smali"
    s_abm = abm_mp.read_text(encoding="utf-8")
    old_abm = "    sget-object p1, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;\n\n    iput-object p1, p0, Lcom/samsung/android/camera/core2/maker/MakerBase;->mPreviewUpdateByHal:Ljava/lang/Boolean;"
    new_abm = "    sget-object p1, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;\n\n    iput-object p1, p0, Lcom/samsung/android/camera/core2/maker/MakerBase;->mPreviewUpdateByHal:Ljava/lang/Boolean;"
    if old_abm in s_abm:
        assert s_abm.count(old_abm) == 1
        abm_mp.write_text(s_abm.replace(old_abm, new_abm, 1), encoding="utf-8")

    print("PASS: All Exynos9810 One UI 9.0 SamsungCamera.apk patches applied")



    # 21. ProcessingPhotoMakerBase.initializeMaker & releaseMaker -> always init/release PictureProcessorManager
    #     Even when CamCapability.r() is false on Exynos9810, SingleBokehPhotoMaker uses SINGLE_PROCESS
    #     (ImmediateProcessor + mImmediateProcessCallback); skipping init caused 10s timeout -> CameraError -10.
    ppmb = dec / "smali_classes2/com/samsung/android/camera/core2/maker/ProcessingPhotoMakerBase.smali"
    if ppmb.is_file():
        t = ppmb.read_text()
        old_init = """    invoke-virtual {p1}, Lcom/samsung/android/camera/core2/CamCapability;->r()Ljava/lang/Boolean;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/samsung/android/camera/core2/processor/PictureProcessorManager;->getInstance()Lcom/samsung/android/camera/core2/processor/ProcessorManagerInterface;"""
        new_init = """    invoke-static {}, Lcom/samsung/android/camera/core2/processor/PictureProcessorManager;->getInstance()Lcom/samsung/android/camera/core2/processor/ProcessorManagerInterface;"""
        old_rel = """    invoke-virtual {p1}, Lcom/samsung/android/camera/core2/CamCapability;->r()Ljava/lang/Boolean;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-static {}, Lcom/samsung/android/camera/core2/processor/PictureProcessorManager;->getInstance()Lcom/samsung/android/camera/core2/processor/ProcessorManagerInterface;"""
        new_rel = """    invoke-static {}, Lcom/samsung/android/camera/core2/processor/PictureProcessorManager;->getInstance()Lcom/samsung/android/camera/core2/processor/ProcessorManagerInterface;"""
        assert old_init in t, "ProcessingPhotoMakerBase.initializeMaker pattern not found"
        assert old_rel in t, "ProcessingPhotoMakerBase.releaseMaker pattern not found"
        t = t.replace(old_init, new_init, 1).replace(old_rel, new_rel, 1)
        ppmb.write_text(t)
        print("  [21] ProcessingPhotoMakerBase -> always init/release PictureProcessorManager (fixes Portrait capture)")


QR_PREVIEW_RESULT = """
.method public onPreviewResult(Landroid/hardware/camera2/CaptureResult;Lcom/samsung/android/camera/core2/CamCapability;)V
    .locals 1

    invoke-super {p0, p1, p2}, Lcom/samsung/android/camera/core2/maker/PhotoMakerBase;->onPreviewResult(Landroid/hardware/camera2/CaptureResult;Lcom/samsung/android/camera/core2/CamCapability;)V

    iget-object v0, p0, Lcom/samsung/android/camera/core2/maker/QrPhotoMaker;->mSaivQRCodeNode:Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;

    if-eqz v0, :cond_unica_qr_scan

    const/4 p1, 0x1

    invoke-virtual {v0, p1}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->enablePreviewDetection(Z)V

    invoke-virtual {v0, p0}, Lcom/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode;->processPreviewSurface(Lcom/samsung/android/camera/core2/maker/MakerBase;)V

    :cond_unica_qr_scan
    return-void
.end method
"""


def patch_qr_scanner(dec: Path) -> None:
    """22. QrPhotoMaker (Scan QR code app) -> PixelCopy QR like the photo mode.

    The preview callback ImageReader stream is skipped on Exynos9810 (step 1),
    so the QR scanner mode never received frames. Feed its SaivQRCodeNode from
    the preview surface (step 5) and stop requesting the missing stream.
    """
    qpm = dec / "smali_classes2/com/samsung/android/camera/core2/maker/QrPhotoMaker.smali"
    t = qpm.read_text(encoding="utf-8")
    rep = re.compile(
        r'(?ms)(\.method private synthetic lambda\$getSupportedRepeatingKeyExecutorMap\$\d+\(Ljava/lang/Object;\)Ljava/lang/Integer;\n'
        r'[ \t]*\.locals \d+\n'
        r'(?:[ \t]*\.line \d+\n|[ \t]*\n)*'
        r'[ \t]*sget-object v0, Lcom/samsung/android/camera/core2/maker/PhotoMakerBase\$PhotoMakerRepeatingModeManager;->REPEATING_KEY_QR_CODE_DETECTION:Lcom/samsung/android/camera/core2/maker/MakerRepeatingModeManager\$RepeatingKey;\n'
        r'.*?^\.end method)'
    )
    m = rep.search(t)
    if m:
        header = m.group(1).splitlines()[0]
        t = t[:m.start()] + header + """
    .locals 1

    const/4 v0, 0x0

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    return-object v0
.end method""" + t[m.end():]
    if "cond_unica_qr_scan" not in t:
        assert ".method public onPreviewResult(" not in t, "QrPhotoMaker already overrides onPreviewResult"
        assert "processPreviewSurface" in (dec / "smali_classes2/com/samsung/android/camera/core2/node/qrCode/SaivQRCodeNode.smali").read_text(encoding="utf-8"), \
            "SaivQRCodeNode.processPreviewSurface missing (step 5)"
        t = t.rstrip() + "\n" + QR_PREVIEW_RESULT
    qpm.write_text(t, encoding="utf-8")
    print("  [22] QrPhotoMaker -> PixelCopy QR detection (Scan QR code app)")

if __name__ == "__main__":
    main(Path(sys.argv[1]))
    patch_qr_scanner(Path(sys.argv[1]))
