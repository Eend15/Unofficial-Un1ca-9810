.class Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;
.super Ljava/lang/Object;
.source "ExynosLiveThumbHelper.java"

# interfaces
.implements Landroid/view/PixelCopy$OnPixelCopyFinishedListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->captureOnce(Lt8/e0;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$bmp:Landroid/graphics/Bitmap;

.field final synthetic val$cb:Lt8/e0;

.field final synthetic val$h:I

.field final synthetic val$w:I


# direct methods
.method constructor <init>(Lt8/e0;Landroid/graphics/Bitmap;II)V
    .registers 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 106
    iput-object p1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$cb:Lt8/e0;

    iput-object p2, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$bmp:Landroid/graphics/Bitmap;

    iput p3, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$w:I

    iput p4, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$h:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onPixelCopyFinished(I)V
    .registers 5

    .line 109
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->-$$Nest$sfputsInFlight(Z)V

    .line 110
    if-nez p1, :cond_28

    invoke-static {}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->-$$Nest$sfgetsActiveCb()Lt8/e0;

    move-result-object p1

    iget-object v0, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$cb:Lt8/e0;

    if-ne p1, v0, :cond_28

    iget-object p1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$cb:Lt8/e0;

    iget-boolean p1, p1, Lt8/e0;->d:Z

    if-eqz p1, :cond_28

    .line 112
    :try_start_14
    iget-object p1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$cb:Lt8/e0;

    iget-object v0, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$bmp:Landroid/graphics/Bitmap;

    iget v1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$w:I

    iget v2, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$h:I

    invoke-static {p1, v0, v1, v2}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->-$$Nest$smdispatchBitmap(Lt8/e0;Landroid/graphics/Bitmap;II)V
    :try_end_1f
    .catchall {:try_start_14 .. :try_end_1f} :catchall_20

    .line 115
    goto :goto_28

    .line 113
    :catchall_20
    move-exception p1

    .line 114
    const-string v0, "ExynosLiveThumb"

    const-string v1, "dispatchBitmap failed"

    invoke-static {v0, v1, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 117
    :cond_28
    :goto_28
    iget-object p1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$3;->val$cb:Lt8/e0;

    const-wide/16 v0, 0x78

    invoke-static {p1, v0, v1}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->-$$Nest$smscheduleNext(Lt8/e0;J)V

    .line 118
    return-void
.end method
