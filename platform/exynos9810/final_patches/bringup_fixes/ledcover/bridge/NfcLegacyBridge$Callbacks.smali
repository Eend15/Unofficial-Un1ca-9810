.class final Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;
.super Landroid/os/Binder;
.source "NfcLegacyBridge.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Callbacks"
.end annotation


# instance fields
.field private mData:[B

.field private mEvent:I


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 54
    invoke-direct {p0}, Landroid/os/Binder;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$1;)V
    .locals 0

    .line 54
    invoke-direct {p0}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;-><init>()V

    return-void
.end method

.method private declared-synchronized post(I[B)V
    .locals 0

    monitor-enter p0

    .line 64
    :try_start_0
    iput p1, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mEvent:I

    .line 65
    iput-object p2, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mData:[B

    .line 66
    invoke-virtual {p0}, Ljava/lang/Object;->notifyAll()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 67
    monitor-exit p0

    return-void

    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method


# virtual methods
.method declared-synchronized await(J)I
    .locals 4

    monitor-enter p0

    .line 70
    :try_start_0
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v0

    add-long/2addr v0, p1

    .line 71
    :goto_0
    iget p1, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mEvent:I

    if-nez p1, :cond_1

    .line 72
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    sub-long p1, v0, p1

    const-wide/16 v2, 0x0

    cmp-long v2, p1, v2

    if-gtz v2, :cond_0

    goto :goto_1

    .line 77
    :cond_0
    :try_start_1
    invoke-virtual {p0, p1, p2}, Ljava/lang/Object;->wait(J)V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    .line 79
    :catch_0
    :try_start_2
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Thread;->interrupt()V

    .line 83
    :cond_1
    :goto_1
    iget p1, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mEvent:I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    monitor-exit p0

    return p1

    :catchall_0
    move-exception p1

    :try_start_3
    monitor-exit p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    throw p1
.end method

.method declared-synchronized data()[B
    .locals 1

    monitor-enter p0

    .line 87
    :try_start_0
    iget-object v0, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mData:[B
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return-object v0

    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method protected onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    .locals 4

    const/4 v0, 0x0

    const/4 v1, 0x1

    if-lt p1, v1, :cond_6

    const/4 v2, 0x5

    if-le p1, v2, :cond_0

    goto :goto_1

    .line 99
    :cond_0
    const-string p4, "com.samsung.android.nfc.adapter.cover.INfcCoverCallbacks"

    invoke-virtual {p2, p4}, Landroid/os/Parcel;->enforceInterface(Ljava/lang/String;)V

    const/4 p4, 0x3

    if-eq p1, v1, :cond_3

    const/4 v3, 0x2

    if-eq p1, v3, :cond_2

    if-eq p1, p4, :cond_3

    const/4 v3, 0x4

    if-eq p1, v3, :cond_2

    const/4 v3, 0x0

    if-eq p1, v2, :cond_1

    goto :goto_0

    .line 113
    :cond_1
    invoke-virtual {p2}, Landroid/os/Parcel;->readInt()I

    move-result v0

    goto :goto_0

    .line 109
    :cond_2
    invoke-virtual {p2}, Landroid/os/Parcel;->readInt()I

    move-result v0

    .line 110
    invoke-virtual {p2}, Landroid/os/Parcel;->createByteArray()[B

    move-result-object v3

    goto :goto_0

    .line 105
    :cond_3
    invoke-virtual {p2}, Landroid/os/Parcel;->createByteArray()[B

    move-result-object v3

    :goto_0
    if-eq p1, p4, :cond_4

    .line 117
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p4, "cover callback "

    invoke-direct {p2, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p4, " reason="

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string p4, "LedCoverNfcBridge"

    invoke-static {p4, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 119
    :cond_4
    invoke-direct {p0, p1, v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->post(I[B)V

    if-eqz p3, :cond_5

    .line 121
    invoke-virtual {p3}, Landroid/os/Parcel;->writeNoException()V

    :cond_5
    return v1

    .line 94
    :cond_6
    :goto_1
    :try_start_0
    invoke-super {p0, p1, p2, p3, p4}, Landroid/os/Binder;->onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z

    move-result p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return p1

    :catch_0
    return v0
.end method

.method declared-synchronized reset()V
    .locals 1

    monitor-enter p0

    const/4 v0, 0x0

    .line 59
    :try_start_0
    iput v0, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mEvent:I

    const/4 v0, 0x0

    .line 60
    iput-object v0, p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->mData:[B
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 61
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method
