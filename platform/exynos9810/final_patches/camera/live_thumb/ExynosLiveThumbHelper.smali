.class public final Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;
.super Ljava/lang/Object;
.source "ExynosLiveThumbHelper.java"


# static fields
.field private static final TAG:Ljava/lang/String; = "ExynosLiveThumb"

.field private static volatile sActiveCb:Lt8/e0;

.field private static sBitmap:Landroid/graphics/Bitmap;

.field private static volatile sH:I

.field private static sHandler:Landroid/os/Handler;

.field private static volatile sInFlight:Z

.field private static sNv21:[B

.field private static sPixels:[I

.field private static sThread:Landroid/os/HandlerThread;

.field private static volatile sW:I


# direct methods
.method static bridge synthetic -$$Nest$sfgetsActiveCb()Lt8/e0;
    .registers 1

    sget-object v0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfputsInFlight(Z)V
    .registers 1

    sput-boolean p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sInFlight:Z

    return-void
.end method

.method static bridge synthetic -$$Nest$smcaptureOnce(Lt8/e0;)V
    .registers 1

    invoke-static {p0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->captureOnce(Lt8/e0;)V

    return-void
.end method

.method static bridge synthetic -$$Nest$smdispatchBitmap(Lt8/e0;Landroid/graphics/Bitmap;II)V
    .registers 4

    invoke-static {p0, p1, p2, p3}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->dispatchBitmap(Lt8/e0;Landroid/graphics/Bitmap;II)V

    return-void
.end method

.method static bridge synthetic -$$Nest$smscheduleNext(Lt8/e0;J)V
    .registers 3

    invoke-static {p0, p1, p2}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scheduleNext(Lt8/e0;J)V

    return-void
.end method

.method static constructor <clinit>()V
    .registers 1

    .line 15
    const/16 v0, 0x168

    sput v0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sW:I

    .line 16
    const/16 v0, 0x10e

    sput v0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sH:I

    return-void
.end method

.method public constructor <init>()V
    .registers 1

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static captureOnce(Lt8/e0;)V
    .registers 7

    .line 76
    const-string v0, "ExynosLiveThumb"

    sget-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    if-ne v1, p0, :cond_91

    iget-boolean v1, p0, Lt8/e0;->d:Z

    if-nez v1, :cond_c

    goto/16 :goto_91

    .line 77
    :cond_c
    sget-boolean v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sInFlight:Z

    if-eqz v1, :cond_16

    .line 78
    const-wide/16 v0, 0x50

    invoke-static {p0, v0, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scheduleNext(Lt8/e0;J)V

    .line 79
    return-void

    .line 81
    :cond_16
    nop

    .line 83
    const/4 v1, 0x0

    :try_start_18
    iget-object v2, p0, Lt8/e0;->b:Ls8/m;

    if-eqz v2, :cond_2c

    .line 84
    iget-object v2, p0, Lt8/e0;->b:Ls8/m;

    invoke-virtual {v2}, Ls8/m;->a()Lcom/samsung/android/camera/core2/MakerInterface;

    move-result-object v2

    .line 85
    instance-of v3, v2, Lcom/samsung/android/camera/core2/maker/MakerBase;

    if-eqz v3, :cond_2c

    .line 86
    check-cast v2, Lcom/samsung/android/camera/core2/maker/MakerBase;

    invoke-virtual {v2}, Lcom/samsung/android/camera/core2/maker/MakerBase;->getMainPreviewSurface()Landroid/view/Surface;

    move-result-object v1
    :try_end_2c
    .catchall {:try_start_18 .. :try_end_2c} :catchall_2d

    .line 91
    :cond_2c
    goto :goto_33

    .line 89
    :catchall_2d
    move-exception v2

    .line 90
    const-string v3, "getMainPreviewSurface failed"

    invoke-static {v0, v3, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 92
    :goto_33
    if-eqz v1, :cond_8b

    invoke-virtual {v1}, Landroid/view/Surface;->isValid()Z

    move-result v2

    if-nez v2, :cond_3c

    goto :goto_8b

    .line 96
    :cond_3c
    sget v2, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sW:I

    .line 97
    sget v3, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sH:I

    .line 98
    sget-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sBitmap:Landroid/graphics/Bitmap;

    if-eqz v4, :cond_54

    sget-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sBitmap:Landroid/graphics/Bitmap;

    invoke-virtual {v4}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v4

    if-ne v4, v2, :cond_54

    sget-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sBitmap:Landroid/graphics/Bitmap;

    invoke-virtual {v4}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v4

    if-eq v4, v3, :cond_6a

    .line 99
    :cond_54
    sget-object v4, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    invoke-static {v2, v3, v4}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v4

    sput-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sBitmap:Landroid/graphics/Bitmap;

    .line 100
    mul-int v4, v2, v3

    new-array v5, v4, [I

    sput-object v5, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sPixels:[I

    .line 101
    mul-int/lit8 v4, v4, 0x3

    div-int/lit8 v4, v4, 0x2

    new-array v4, v4, [B

    sput-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sNv21:[B

    .line 103
    :cond_6a
    const/4 v4, 0x1

    sput-boolean v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sInFlight:Z

    .line 104
    sget-object v4, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sBitmap:Landroid/graphics/Bitmap;

    .line 106
    :try_start_6f
    new-instance v5, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;

    invoke-direct {v5, p0, v4, v2, v3}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;-><init>(Lt8/e0;Landroid/graphics/Bitmap;II)V

    .line 119
    invoke-static {}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->ensureHandler()Landroid/os/Handler;

    move-result-object v2

    .line 106
    invoke-static {v1, v4, v5, v2}, Landroid/view/PixelCopy;->request(Landroid/view/Surface;Landroid/graphics/Bitmap;Landroid/view/PixelCopy$OnPixelCopyFinishedListener;Landroid/os/Handler;)V
    :try_end_7b
    .catchall {:try_start_6f .. :try_end_7b} :catchall_7c

    .line 124
    goto :goto_8a

    .line 120
    :catchall_7c
    move-exception v1

    .line 121
    const/4 v2, 0x0

    sput-boolean v2, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sInFlight:Z

    .line 122
    const-string v2, "PixelCopy.request failed"

    invoke-static {v0, v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 123
    const-wide/16 v0, 0xc8

    invoke-static {p0, v0, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scheduleNext(Lt8/e0;J)V

    .line 125
    :goto_8a
    return-void

    .line 93
    :cond_8b
    :goto_8b
    const-wide/16 v0, 0x96

    invoke-static {p0, v0, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scheduleNext(Lt8/e0;J)V

    .line 94
    return-void

    .line 76
    :cond_91
    :goto_91
    return-void
.end method

.method private static dispatchBitmap(Lt8/e0;Landroid/graphics/Bitmap;II)V
    .registers 16

    .line 128
    sget-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sPixels:[I

    .line 129
    sget-object v8, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sNv21:[B

    .line 130
    if-eqz v1, :cond_b3

    if-eqz v8, :cond_b3

    array-length v0, v1

    mul-int v9, p2, p3

    if-eq v0, v9, :cond_f

    goto/16 :goto_b3

    .line 131
    :cond_f
    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v2, 0x0

    move v6, p2

    move-object v0, p1

    move v3, p2

    move v7, p3

    invoke-virtual/range {v0 .. v7}, Landroid/graphics/Bitmap;->getPixels([IIIIIII)V

    .line 132
    nop

    .line 133
    nop

    .line 134
    nop

    .line 135
    const/4 p1, 0x0

    move p2, p1

    move p3, p2

    :goto_1f
    if-ge p2, v7, :cond_90

    .line 136
    move v0, p1

    :goto_22
    if-ge v0, v3, :cond_8d

    .line 137
    mul-int v2, p2, v3

    add-int/2addr v2, v0

    aget v2, v1, v2

    .line 138
    shr-int/lit8 v4, v2, 0x10

    const/16 v5, 0xff

    and-int/2addr v4, v5

    .line 139
    shr-int/lit8 v6, v2, 0x8

    and-int/2addr v6, v5

    .line 140
    and-int/2addr v2, v5

    .line 141
    mul-int/lit8 v10, v4, 0x42

    mul-int/lit16 v11, v6, 0x81

    add-int/2addr v10, v11

    mul-int/lit8 v11, v2, 0x19

    add-int/2addr v10, v11

    add-int/lit16 v10, v10, 0x80

    shr-int/lit8 v10, v10, 0x8

    add-int/lit8 v10, v10, 0x10

    .line 142
    add-int/lit8 v11, p3, 0x1

    if-gez v10, :cond_46

    move v10, p1

    goto :goto_49

    :cond_46
    if-le v10, v5, :cond_49

    move v10, v5

    :cond_49
    :goto_49
    int-to-byte v10, v10

    aput-byte v10, v8, p3

    .line 143
    and-int/lit8 p3, p2, 0x1

    if-nez p3, :cond_89

    and-int/lit8 p3, v0, 0x1

    if-nez p3, :cond_89

    .line 144
    mul-int/lit8 p3, v4, 0x70

    mul-int/lit8 v10, v6, 0x5e

    sub-int/2addr p3, v10

    mul-int/lit8 v10, v2, 0x12

    sub-int/2addr p3, v10

    add-int/lit16 p3, p3, 0x80

    shr-int/lit8 p3, p3, 0x8

    add-int/lit16 p3, p3, 0x80

    .line 145
    mul-int/lit8 v4, v4, -0x26

    mul-int/lit8 v6, v6, 0x4a

    sub-int/2addr v4, v6

    mul-int/lit8 v2, v2, 0x70

    add-int/2addr v4, v2

    add-int/lit16 v4, v4, 0x80

    shr-int/lit8 v2, v4, 0x8

    add-int/lit16 v2, v2, 0x80

    .line 146
    add-int/lit8 v4, v9, 0x1

    if-gez p3, :cond_76

    move p3, p1

    goto :goto_79

    :cond_76
    if-le p3, v5, :cond_79

    move p3, v5

    :cond_79
    :goto_79
    int-to-byte p3, p3

    aput-byte p3, v8, v9

    .line 147
    add-int/lit8 v9, v4, 0x1

    if-gez v2, :cond_82

    move v5, p1

    goto :goto_86

    :cond_82
    if-le v2, v5, :cond_85

    goto :goto_86

    :cond_85
    move v5, v2

    :goto_86
    int-to-byte p3, v5

    aput-byte p3, v8, v4

    .line 136
    :cond_89
    add-int/lit8 v0, v0, 0x1

    move p3, v11

    goto :goto_22

    .line 135
    :cond_8d
    add-int/lit8 p2, p2, 0x1

    goto :goto_1f

    .line 151
    :cond_90
    iget-object p0, p0, Lt8/e0;->c:Ljava/util/concurrent/CopyOnWriteArrayList;

    .line 152
    if-eqz p0, :cond_b2

    .line 153
    move p2, p1

    :goto_95
    invoke-virtual {p0}, Ljava/util/concurrent/CopyOnWriteArrayList;->size()I

    move-result p3

    if-ge p2, p3, :cond_b2

    .line 154
    invoke-virtual {p0, p2}, Ljava/util/concurrent/CopyOnWriteArrayList;->get(I)Ljava/lang/Object;

    move-result-object p3

    .line 155
    instance-of v0, p3, Lma/a;

    if-eqz v0, :cond_af

    .line 156
    array-length v0, v8

    new-array v0, v0, [B

    .line 157
    array-length v1, v8

    invoke-static {v8, p1, v0, p1, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 158
    check-cast p3, Lma/a;

    invoke-virtual {p3, v0, v3, v7, p1}, Lma/a;->b([BIIZ)V

    .line 153
    :cond_af
    add-int/lit8 p2, p2, 0x1

    goto :goto_95

    .line 162
    :cond_b2
    return-void

    .line 130
    :cond_b3
    :goto_b3
    return-void
.end method

.method private static declared-synchronized ensureHandler()Landroid/os/Handler;
    .registers 3

    const-class v0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;

    monitor-enter v0

    .line 38
    :try_start_3
    sget-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sHandler:Landroid/os/Handler;

    if-nez v1, :cond_22

    .line 39
    new-instance v1, Landroid/os/HandlerThread;

    const-string v2, "ExynosLiveThumbThread"

    invoke-direct {v1, v2}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;)V

    sput-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sThread:Landroid/os/HandlerThread;

    .line 40
    sget-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sThread:Landroid/os/HandlerThread;

    invoke-virtual {v1}, Landroid/os/HandlerThread;->start()V

    .line 41
    new-instance v1, Landroid/os/Handler;

    sget-object v2, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sThread:Landroid/os/HandlerThread;

    invoke-virtual {v2}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sHandler:Landroid/os/Handler;

    .line 43
    :cond_22
    sget-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sHandler:Landroid/os/Handler;
    :try_end_24
    .catchall {:try_start_3 .. :try_end_24} :catchall_26

    monitor-exit v0

    return-object v1

    .line 37
    :catchall_26
    move-exception v1

    :try_start_27
    monitor-exit v0
    :try_end_28
    .catchall {:try_start_27 .. :try_end_28} :catchall_26

    throw v1
.end method

.method public static onEnable(Lt8/e0;Z)V
    .registers 4

    .line 47
    invoke-static {}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->ensureHandler()Landroid/os/Handler;

    move-result-object v0

    .line 48
    const/4 v1, 0x0

    if-nez p1, :cond_11

    .line 49
    sget-object p1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    if-ne p1, p0, :cond_d

    .line 50
    sput-object v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    .line 52
    :cond_d
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    .line 53
    return-void

    .line 55
    :cond_11
    sput-object p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    .line 56
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    .line 57
    new-instance p1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$1;

    invoke-direct {p1, p0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$1;-><init>(Lt8/e0;)V

    invoke-virtual {v0, p1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 63
    return-void
.end method

.method public static scaleDim(IIZ)I
    .registers 4

    .line 26
    nop

    :goto_1
    const/16 v0, 0x168

    if-gt p0, v0, :cond_19

    if-le p1, v0, :cond_8

    goto :goto_19

    .line 30
    :cond_8
    const/16 v0, 0x40

    if-ge p0, v0, :cond_d

    move p0, v0

    .line 31
    :cond_d
    if-ge p1, v0, :cond_10

    move p1, v0

    .line 32
    :cond_10
    sput p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sW:I

    .line 33
    sput p1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sH:I

    .line 34
    if-eqz p2, :cond_17

    goto :goto_18

    :cond_17
    move p0, p1

    :goto_18
    return p0

    .line 27
    :cond_19
    :goto_19
    shr-int/lit8 p0, p0, 0x1

    and-int/lit8 p0, p0, -0x2

    .line 28
    shr-int/lit8 p1, p1, 0x1

    and-int/lit8 p1, p1, -0x2

    goto :goto_1
.end method

.method private static scheduleNext(Lt8/e0;J)V
    .registers 5

    .line 66
    sget-object v0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->sActiveCb:Lt8/e0;

    if-ne v0, p0, :cond_16

    iget-boolean v0, p0, Lt8/e0;->d:Z

    if-nez v0, :cond_9

    goto :goto_16

    .line 67
    :cond_9
    invoke-static {}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->ensureHandler()Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$2;

    invoke-direct {v1, p0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$2;-><init>(Lt8/e0;)V

    invoke-virtual {v0, v1, p1, p2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 73
    return-void

    .line 66
    :cond_16
    :goto_16
    return-void
.end method
