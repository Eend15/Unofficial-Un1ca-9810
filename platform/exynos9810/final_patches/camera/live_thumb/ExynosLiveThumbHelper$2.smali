.class Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$2;
.super Ljava/lang/Object;
.source "ExynosLiveThumbHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->scheduleNext(Lt8/e0;J)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$cb:Lt8/e0;


# direct methods
.method constructor <init>(Lt8/e0;)V
    .registers 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 67
    iput-object p1, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$2;->val$cb:Lt8/e0;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 2

    .line 70
    iget-object v0, p0, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper$2;->val$cb:Lt8/e0;

    invoke-static {v0}, Lcom/samsung/android/camera/effect/ExynosLiveThumbHelper;->-$$Nest$smcaptureOnce(Lt8/e0;)V

    .line 71
    return-void
.end method
