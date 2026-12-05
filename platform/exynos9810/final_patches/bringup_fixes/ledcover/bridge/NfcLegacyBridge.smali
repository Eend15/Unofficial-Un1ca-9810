.class public final Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;
.super Ljava/lang/Object;
.source "NfcLegacyBridge.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;
    }
.end annotation


# static fields
.field private static final CB_CLOSED:I = 0x5

.field private static final CB_STARTED:I = 0x1

.field private static final CB_START_FAILED:I = 0x2

.field private static final CB_TRANSCEIVED:I = 0x3

.field private static final CB_TRANSCEIVE_FAILED:I = 0x4

.field private static final COVER_ADAPTER:Ljava/lang/String; = "com.samsung.android.nfc.adapter.cover.INfcCoverAdapter"

.field private static final COVER_CALLBACKS:Ljava/lang/String; = "com.samsung.android.nfc.adapter.cover.INfcCoverCallbacks"

.field private static final COVER_TYPE_LED:I = 0x0

.field private static final NFC_ADAPTER:Ljava/lang/String; = "com.samsung.android.nfc.adapter.ISamsungNfcAdapter"

.field private static final START_TIMEOUT_MS:J = 0xbb8L

.field private static final STOP_TIMEOUT_MS:J = 0x5dcL

.field private static final TAG:Ljava/lang/String; = "LedCoverNfcBridge"

.field private static final TRANSCEIVE_TIMEOUT_MS:J = 0xbb8L

.field private static final TX_GET_COVER_SERVICE:I = 0x1b

.field private static final TX_START_COVER:I = 0x1

.field private static final TX_STOP_COVER:I = 0x3

.field private static final TX_TRANSCEIVE_COVER:I = 0x2

.field private static final TX_WIRELESS_CHARGE:I = 0x7

.field private static final sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

.field private static final sLock:Ljava/lang/Object;

.field private static sSessionOpen:Z

.field private static final sToken:Landroid/os/Binder;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 47
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sLock:Ljava/lang/Object;

    .line 48
    new-instance v0, Landroid/os/Binder;

    invoke-direct {v0}, Landroid/os/Binder;-><init>()V

    sput-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sToken:Landroid/os/Binder;

    .line 49
    new-instance v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;-><init>(Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$1;)V

    sput-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 52
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static call(Landroid/os/IBinder;I[BZ)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 150
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v0

    .line 151
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v1

    .line 153
    :try_start_0
    const-string v2, "com.samsung.android.nfc.adapter.cover.INfcCoverAdapter"

    invoke-virtual {v0, v2}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    const/4 v2, 0x0

    if-eqz p3, :cond_0

    .line 155
    invoke-virtual {v0, v2}, Landroid/os/Parcel;->writeInt(I)V

    .line 156
    sget-object p2, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sToken:Landroid/os/Binder;

    invoke-virtual {v0, p2}, Landroid/os/Parcel;->writeStrongBinder(Landroid/os/IBinder;)V

    .line 157
    sget-object p2, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    invoke-virtual {v0, p2}, Landroid/os/Parcel;->writeStrongBinder(Landroid/os/IBinder;)V

    goto :goto_0

    .line 159
    :cond_0
    invoke-virtual {v0, p2}, Landroid/os/Parcel;->writeByteArray([B)V

    .line 161
    :goto_0
    invoke-interface {p0, p1, v0, v1, v2}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z

    .line 162
    invoke-virtual {v1}, Landroid/os/Parcel;->readException()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 164
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    .line 165
    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    return-void

    :catchall_0
    move-exception p0

    .line 164
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    .line 165
    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    .line 166
    throw p0
.end method

.method private static coverService()Landroid/os/IBinder;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 132
    invoke-static {}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->nfcService()Landroid/os/IBinder;

    move-result-object v0

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return-object v0

    .line 136
    :cond_0
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v1

    .line 137
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v2

    .line 139
    :try_start_0
    const-string v3, "com.samsung.android.nfc.adapter.ISamsungNfcAdapter"

    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    const/16 v3, 0x1b

    const/4 v4, 0x0

    .line 140
    invoke-interface {v0, v3, v1, v2, v4}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z

    .line 141
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V

    .line 142
    invoke-virtual {v2}, Landroid/os/Parcel;->readStrongBinder()Landroid/os/IBinder;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 144
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 145
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    return-object v0

    :catchall_0
    move-exception v0

    .line 144
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 145
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    .line 146
    throw v0
.end method

.method private static nfcService()Landroid/os/IBinder;
    .locals 1

    .line 128
    const-string v0, "samsungnfc"

    invoke-static {v0}, Landroid/os/ServiceManager;->getService(Ljava/lang/String;)Landroid/os/IBinder;

    move-result-object v0

    return-object v0
.end method

.method public static restore(Landroid/nfc/NfcAdapter;)Z
    .locals 0

    const/4 p0, 0x1

    return p0
.end method

.method public static start(Landroid/nfc/NfcAdapter;)[B
    .locals 7

    const-string p0, "start: failed, event="

    .line 178
    sget-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sLock:Ljava/lang/Object;

    monitor-enter v0

    const/4 v1, 0x0

    .line 180
    :try_start_0
    invoke-static {}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->coverService()Landroid/os/IBinder;

    move-result-object v2

    if-nez v2, :cond_0

    .line 182
    const-string p0, "LedCoverNfcBridge"

    const-string v2, "start: cover service unavailable"

    invoke-static {p0, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 183
    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    return-object v1

    .line 185
    :cond_0
    :try_start_2
    sget-boolean v3, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sSessionOpen:Z

    if-eqz v3, :cond_1

    .line 186
    invoke-static {v2}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->stopLocked(Landroid/os/IBinder;)Z

    .line 188
    :cond_1
    sget-object v3, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    invoke-virtual {v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->reset()V

    const/4 v4, 0x1

    .line 189
    invoke-static {v2, v4, v1, v4}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->call(Landroid/os/IBinder;I[BZ)V

    const-wide/16 v5, 0xbb8

    .line 190
    invoke-virtual {v3, v5, v6}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->await(J)I

    move-result v5

    if-ne v5, v4, :cond_2

    .line 192
    sput-boolean v4, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sSessionOpen:Z

    .line 193
    invoke-virtual {v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->data()[B

    move-result-object p0
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :try_start_3
    monitor-exit v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    return-object p0

    .line 195
    :cond_2
    :try_start_4
    const-string v3, "LedCoverNfcBridge"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v3, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    if-nez v5, :cond_3

    .line 198
    invoke-static {v2}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->stopLocked(Landroid/os/IBinder;)Z
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p0

    goto :goto_1

    :catch_0
    move-exception p0

    .line 201
    :try_start_5
    const-string v2, "LedCoverNfcBridge"

    const-string v3, "start"

    invoke-static {v2, v3, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 203
    :cond_3
    :goto_0
    monitor-exit v0

    return-object v1

    .line 204
    :goto_1
    monitor-exit v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    throw p0
.end method

.method public static stop(Landroid/nfc/NfcAdapter;)Z
    .locals 4

    .line 208
    sget-object p0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sLock:Ljava/lang/Object;

    monitor-enter p0

    const/4 v0, 0x0

    .line 210
    :try_start_0
    invoke-static {}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->coverService()Landroid/os/IBinder;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v1, :cond_0

    .line 212
    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    return v0

    .line 214
    :cond_0
    :try_start_2
    invoke-static {v1}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->stopLocked(Landroid/os/IBinder;)Z

    move-result v0
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :try_start_3
    monitor-exit p0

    return v0

    :catchall_0
    move-exception v0

    goto :goto_0

    :catch_0
    move-exception v1

    .line 216
    const-string v2, "LedCoverNfcBridge"

    const-string v3, "stop"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 217
    sput-boolean v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sSessionOpen:Z

    .line 218
    monitor-exit p0

    return v0

    .line 220
    :goto_0
    monitor-exit p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    throw v0
.end method

.method private static stopLocked(Landroid/os/IBinder;)Z
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 170
    sget-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    invoke-virtual {v0}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->reset()V

    const/4 v1, 0x3

    const/4 v2, 0x0

    const/4 v3, 0x0

    .line 171
    invoke-static {p0, v1, v2, v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->call(Landroid/os/IBinder;I[BZ)V

    const-wide/16 v1, 0x5dc

    .line 172
    invoke-virtual {v0, v1, v2}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->await(J)I

    move-result p0

    const/4 v0, 0x5

    if-ne p0, v0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    move p0, v3

    .line 173
    :goto_0
    sput-boolean v3, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sSessionOpen:Z

    return p0
.end method

.method public static transceive(Landroid/nfc/NfcAdapter;[B)[B
    .locals 6

    const-string p0, "transceive: failed, event="

    .line 224
    sget-object v0, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sLock:Ljava/lang/Object;

    monitor-enter v0

    const/4 v1, 0x0

    .line 226
    :try_start_0
    invoke-static {}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->coverService()Landroid/os/IBinder;

    move-result-object v2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v2, :cond_0

    .line 228
    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    return-object v1

    .line 230
    :cond_0
    :try_start_2
    sget-object v3, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->sCallbacks:Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;

    invoke-virtual {v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->reset()V

    const/4 v4, 0x2

    const/4 v5, 0x0

    .line 231
    invoke-static {v2, v4, p1, v5}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->call(Landroid/os/IBinder;I[BZ)V

    const-wide/16 v4, 0xbb8

    .line 232
    invoke-virtual {v3, v4, v5}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->await(J)I

    move-result p1

    const/4 v2, 0x3

    if-ne p1, v2, :cond_1

    .line 234
    invoke-virtual {v3}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge$Callbacks;->data()[B

    move-result-object p0
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :try_start_3
    monitor-exit v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    return-object p0

    .line 236
    :cond_1
    :try_start_4
    const-string v2, "LedCoverNfcBridge"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v2, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p0

    goto :goto_1

    :catch_0
    move-exception p0

    .line 238
    :try_start_5
    const-string p1, "LedCoverNfcBridge"

    const-string v2, "transceive"

    invoke-static {p1, v2, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 240
    :goto_0
    monitor-exit v0

    return-object v1

    .line 241
    :goto_1
    monitor-exit v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    throw p0
.end method

.method public static wirelessCharge(Landroid/nfc/NfcAdapter;Z)Z
    .locals 4

    .line 246
    invoke-static {}, Lcom/samsung/android/app/ledcover/common/NfcLegacyBridge;->nfcService()Landroid/os/IBinder;

    move-result-object p0

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    .line 250
    :cond_0
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v1

    .line 251
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v2

    .line 253
    :try_start_0
    const-string v3, "com.samsung.android.nfc.adapter.ISamsungNfcAdapter"

    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    const/4 v3, 0x1

    .line 254
    invoke-virtual {v1, p1}, Landroid/os/Parcel;->writeInt(I)V

    const/4 p1, 0x7

    .line 255
    invoke-interface {p0, p1, v1, v2, v0}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z

    .line 256
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V

    .line 257
    invoke-virtual {v2}, Landroid/os/Parcel;->readInt()I

    move-result p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_1

    move v0, v3

    .line 262
    :cond_1
    :goto_0
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 263
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    return v0

    :catchall_0
    move-exception p0

    goto :goto_1

    :catch_0
    move-exception p0

    .line 259
    :try_start_1
    const-string p1, "LedCoverNfcBridge"

    const-string v3, "wirelessCharge"

    invoke-static {p1, v3, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    .line 262
    :goto_1
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 263
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    .line 264
    throw p0
.end method
