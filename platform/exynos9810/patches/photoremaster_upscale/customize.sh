# AIupscale_1x::Init in libmidas_DNNInterface fails on Exynos 9810 and its cleanup frees
# an invalid pointer, so Scudo aborts photoremasterservice and Photo Editor crashes with it.
# UpscaleProcessor already returns null when it cannot upscale, return that right away.
SMALI_PATCH "system" "system/priv-app/PhotoRemasterService/PhotoRemasterService.apk" \
    "smali/com/samsung/android/photoremaster/postprocessor/UpscaleProcessor.smali" "replace" \
    "enhance(Landroid/content/Context;Lcom/samsung/android/photoremaster/sdk/ip/BgrBuffer;Lcom/samsung/android/photoremaster/sdk/ip/BgrBuffer;DLjava/util/List;Lcom/samsung/android/photoremaster/sdk/enhancer_v2/ExtraData;Lcom/samsung/android/photoremaster/sdk/ip/IRequestCancelledChecker;)Lcom/samsung/android/photoremaster/sdk/enhancer/EnhanceResult;" \
    'const-string v0, "process - E"' \
    '    const/4 v0, 0x0\n\n    return-object v0' \
    || ABORT "Failed to skip the Photo Remaster AI upscale step"
