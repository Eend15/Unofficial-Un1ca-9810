# Smart View and wireless DeX connect, but the TV shows "problem sharing the screen" and the phone loads forever.
# The 64-bit WFD source (libremotedisplay_wfd) takes the first video/avc encoder whose name starts with "OMX",
# which is OMX.Exynos.AVC.Encoder on Exynos9810. It feeds that encoder 64-bit VideoNativeMetadata (24 bytes),
# but the Android 17 libstagefright is built with OMX_ANDROID_COMPILE_AS_32BIT_ON_64BIT_PLATFORMS: ACodec gives
# kPortModeDynamicANWBuffer inputs 12-byte buffers and cannot marshal graphic buffers to OMX at all, so every
# frame fails with "buffer offset and size goes beyond the capacity: offset=0, size=24, cap=12".
# Codec2 accepts ANWBuffer metadata on 64-bit, so prefer "c2." encoders for WFD only. Camera and other apps
# keep the hardware OMX encoder.
HEX_PATCH "$WORK_DIR/system/system/lib64/libremotedisplay_wfd.so" \
    "004f4d580076656e646f722f73616d73756e67" \
    "0063322e0076656e646f722f73616d73756e67"

# c2.android.avc.encoder has no C2_PARAMKEY_PREPEND_HEADER_MODE, so CCodec rejects the
# "prepend-sps-pps-to-idr-frames" key WFD sets ("Failed to set KEY_PREPEND_HEADER_TO_SYNC_FRAMES")
# and configure() fails with BAD_VALUE. Rename the key so CCodec ignores it; the WFD TS packetizer
# extracts the SPS/PPS (csd-0) itself.
HEX_PATCH "$WORK_DIR/system/system/lib64/libremotedisplay_wfd.so" \
    "70726570656e642d7370732d7070732d746f2d6964722d6672616d65730076656e646f72" \
    "7766646e6f70722d7370732d7070732d746f2d6964722d6672616d65730076656e646f72"
