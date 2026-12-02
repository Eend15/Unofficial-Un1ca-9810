.class final Lio/mesalabs/unica/camera/QuickApertureControl$Session;
.super Ljava/lang/Object;
.source "QuickApertureControl.java"

# interfaces
.implements Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lio/mesalabs/unica/camera/QuickApertureControl;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Session"
.end annotation


# instance fields
.field autoBaseline:Ljava/lang/Object;

.field autoBaselineSaved:Z

.field baselineMaker:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field bound:Z

.field volatile cameraId:Ljava/lang/String;

.field engine:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field final indicators:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/view/ViewGroup;",
            ">;"
        }
    .end annotation
.end field

.field maker:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field makerHolder:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field mode:I

.field ownedCallback:Z

.field pending:Z

.field final pin:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/widget/TextView;",
            ">;"
        }
    .end annotation
.end field

.field volatile reported:Ljava/lang/Float;

.field final root:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/view/View;",
            ">;"
        }
    .end annotation
.end field

.field final timeout:Ljava/lang/Runnable;


# direct methods
.method public static synthetic $r8$lambda$axiPJT7AH-ejpR2AuqITsaU_Wrg(Lio/mesalabs/unica/camera/QuickApertureControl$Session;)V
    .registers 1

    invoke-direct {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->lambda$new$0()V

    return-void
.end method

.method constructor <init>(Landroid/view/View;)V
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 202
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 191
    new-instance v0, Ljava/lang/ref/WeakReference;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    .line 192
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->makerHolder:Ljava/lang/ref/WeakReference;

    .line 193
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->maker:Ljava/lang/ref/WeakReference;

    .line 194
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->baselineMaker:Ljava/lang/ref/WeakReference;

    .line 198
    const/4 v0, 0x0

    iput v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    .line 200
    new-instance v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session$$ExternalSyntheticLambda0;-><init>(Lio/mesalabs/unica/camera/QuickApertureControl$Session;)V

    iput-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->timeout:Ljava/lang/Runnable;

    .line 203
    new-instance v1, Ljava/lang/ref/WeakReference;

    invoke-direct {v1, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->root:Ljava/lang/ref/WeakReference;

    .line 204
    const-string v1, "quick_setting_indicator_list_area"

    invoke-static {p1, v1}, Lio/mesalabs/unica/camera/QuickApertureControl;->named(Landroid/view/View;Ljava/lang/String;)Landroid/view/View;

    move-result-object v1

    check-cast v1, Landroid/view/ViewGroup;

    .line 205
    const-string v2, "quick_setting_indicator_list"

    invoke-static {p1, v2}, Lio/mesalabs/unica/camera/QuickApertureControl;->named(Landroid/view/View;Ljava/lang/String;)Landroid/view/View;

    move-result-object v2

    check-cast v2, Landroid/view/ViewGroup;

    .line 206
    if-eqz v1, :cond_c1

    if-eqz v2, :cond_c1

    .line 207
    new-instance v3, Ljava/lang/ref/WeakReference;

    invoke-direct {v3, v2}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->indicators:Ljava/lang/ref/WeakReference;

    .line 208
    new-instance v2, Landroid/widget/TextView;

    invoke-virtual {p1}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v3

    invoke-direct {v2, v3}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 209
    const/16 v3, 0x11

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setGravity(I)V

    .line 210
    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setVisibility(I)V

    .line 211
    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setClickable(Z)V

    .line 212
    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setFocusable(Z)V

    .line 213
    invoke-virtual {v2, p0}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 214
    invoke-static {v2}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$sminstallStockFeedback(Landroid/widget/TextView;)V

    .line 215
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object v4

    const-string v5, "androidx.constraintlayout.widget.ConstraintLayout$LayoutParams"

    invoke-static {v5, v3, v4}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v4

    .line 216
    sget-object v5, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    sget-object v6, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    filled-new-array {v5, v6}, [Ljava/lang/Class;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/Class;->getConstructor([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;

    move-result-object v5

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    filled-new-array {v6, v3}, [Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v5, v3}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/view/ViewGroup$LayoutParams;

    .line 217
    const-string v5, "leftToLeft"

    invoke-virtual {v4, v5}, Ljava/lang/Class;->getField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v5

    invoke-virtual {v5, v3, v0}, Ljava/lang/reflect/Field;->setInt(Ljava/lang/Object;I)V

    .line 218
    const-string v5, "topToTop"

    invoke-virtual {v4, v5}, Ljava/lang/Class;->getField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v4

    invoke-virtual {v4, v3, v0}, Ljava/lang/reflect/Field;->setInt(Ljava/lang/Object;I)V

    .line 219
    invoke-virtual {v1, v2, v3}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 220
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, v2}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pin:Ljava/lang/ref/WeakReference;

    .line 221
    invoke-virtual {p1}, Landroid/view/View;->getViewTreeObserver()Landroid/view/ViewTreeObserver;

    move-result-object p1

    new-instance v0, Lio/mesalabs/unica/camera/QuickApertureControl$Session$$ExternalSyntheticLambda1;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session$$ExternalSyntheticLambda1;-><init>(Lio/mesalabs/unica/camera/QuickApertureControl$Session;)V

    invoke-virtual {p1, v0}, Landroid/view/ViewTreeObserver;->addOnGlobalLayoutListener(Landroid/view/ViewTreeObserver$OnGlobalLayoutListener;)V

    .line 222
    return-void

    .line 206
    :cond_c1
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "Missing Camera indicator area"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private synthetic lambda$new$0()V
    .registers 2

    .line 200
    const/4 v0, 0x0

    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    return-void
.end method


# virtual methods
.method public available()Z
    .registers 2

    .line 251
    iget-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    return v0
.end method

.method clearPressed()V
    .registers 3

    .line 282
    iget-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pin:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/widget/TextView;

    .line 283
    if-eqz v0, :cond_e

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setPressed(Z)V

    .line 284
    :cond_e
    return-void
.end method

.method close()V
    .registers 5

    .line 287
    const/4 v0, 0x0

    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    .line 288
    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    .line 289
    invoke-static {}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$sfgetmain()Landroid/os/Handler;

    move-result-object v1

    iget-object v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->timeout:Ljava/lang/Runnable;

    invoke-virtual {v1, v2}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 290
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->clearPressed()V

    .line 291
    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->root:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/View;

    .line 292
    if-eqz v1, :cond_1e

    invoke-static {v1}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->detach(Landroid/view/View;)V

    .line 293
    :cond_1e
    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pin:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/widget/TextView;

    .line 294
    if-eqz v1, :cond_2d

    const/16 v2, 0x8

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setVisibility(I)V

    .line 296
    :cond_2d
    :try_start_2d
    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    .line 297
    iget-object v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->makerHolder:Ljava/lang/ref/WeakReference;

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    .line 298
    iget-boolean v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->ownedCallback:Z

    if-eqz v3, :cond_5f

    if-eqz v1, :cond_5f

    if-eqz v2, :cond_5f

    .line 299
    const-string v3, "d"

    invoke-static {v1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    .line 300
    const-string v3, "v"

    invoke-static {v1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    .line 301
    const-string v3, "c"

    invoke-static {v1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_5f

    .line 302
    const/4 v1, 0x0

    invoke-static {v2, v1}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$smsetLensInfoCallback(Ljava/lang/Object;Ljava/lang/Object;)V
    :try_end_5f
    .catch Ljava/lang/Exception; {:try_start_2d .. :try_end_5f} :catch_60

    .line 307
    :cond_5f
    goto :goto_68

    .line 305
    :catch_60
    move-exception v1

    .line 306
    const-string v2, "UnicaAperture"

    const-string v3, "Aperture callback cleanup"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 308
    :goto_68
    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->ownedCallback:Z

    .line 309
    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 9

    .line 337
    const-string p1, "restartPreviewRepeating"

    const-string v0, "UnicaAperture"

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->root:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/View;

    .line 338
    iget-object v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->maker:Ljava/lang/ref/WeakReference;

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    .line 339
    if-eqz v1, :cond_fb

    if-eqz v2, :cond_fb

    iget-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    if-eqz v3, :cond_fb

    iget-boolean v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    if-nez v3, :cond_fb

    iget-boolean v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    if-nez v3, :cond_24

    goto/16 :goto_fb

    .line 341
    :cond_24
    :try_start_24
    iget-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    invoke-virtual {v3}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v3

    .line 342
    if-eqz v3, :cond_45

    .line 343
    const-string v4, "C"

    invoke-static {v3, v4}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    .line 344
    instance-of v4, v3, Ljava/lang/Enum;

    if-eqz v4, :cond_45

    const-string v4, "PREVIEWING"

    check-cast v3, Ljava/lang/Enum;

    invoke-virtual {v3}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_45

    return-void

    .line 346
    :cond_45
    invoke-virtual {v1}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-static {v1, v2}, Lio/mesalabs/unica/camera/ApertureControl;->dualAperture(Landroid/content/Context;Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_ed

    iget-boolean v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaselineSaved:Z

    if-eqz v1, :cond_ed

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->baselineMaker:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    if-eq v1, v2, :cond_5d

    goto/16 :goto_ed

    .line 347
    :cond_5d
    iget v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    invoke-static {v1}, Lio/mesalabs/unica/camera/ApertureMode;->next(I)I

    move-result v1

    .line 348
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "setPublicSetting"

    const-class v5, Landroid/hardware/camera2/CaptureRequest$Key;

    const-class v6, Ljava/lang/Object;

    filled-new-array {v5, v6}, [Ljava/lang/Class;

    move-result-object v5

    invoke-virtual {v3, v4, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    .line 349
    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->LENS_APERTURE:Landroid/hardware/camera2/CaptureRequest$Key;

    iget-object v5, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaseline:Ljava/lang/Object;

    invoke-static {v1, v5}, Lio/mesalabs/unica/camera/ApertureMode;->request(ILjava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    filled-new-array {v4, v5}, [Ljava/lang/Object;

    move-result-object v4

    invoke-virtual {v3, v2, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_84
    .catch Ljava/lang/Exception; {:try_start_24 .. :try_end_84} :catch_ee

    .line 351
    :try_start_84
    invoke-static {v2, p1}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;
    :try_end_87
    .catch Ljava/lang/Exception; {:try_start_84 .. :try_end_87} :catch_d7

    .line 356
    nop

    .line 357
    :try_start_88
    iput v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    .line 358
    const/4 p1, 0x1

    iput-boolean p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    .line 359
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    .line 360
    invoke-static {}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$sfgetmain()Landroid/os/Handler;

    move-result-object p1

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->timeout:Ljava/lang/Runnable;

    invoke-virtual {p1, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 361
    invoke-static {}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$sfgetmain()Landroid/os/Handler;

    move-result-object p1

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->timeout:Ljava/lang/Runnable;

    const-wide/16 v2, 0x5dc

    invoke-virtual {p1, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 362
    iget p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    invoke-static {p1}, Lio/mesalabs/unica/camera/ApertureMode;->name(I)Ljava/lang/String;

    move-result-object p1

    iget v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    iget-object v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaseline:Ljava/lang/Object;

    invoke-static {v1, v2}, Lio/mesalabs/unica/camera/ApertureMode;->request(ILjava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Aperture mode="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, " request="

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 367
    goto :goto_fa

    .line 352
    :catch_d7
    move-exception v1

    .line 353
    sget-object v4, Landroid/hardware/camera2/CaptureRequest;->LENS_APERTURE:Landroid/hardware/camera2/CaptureRequest$Key;

    iget v5, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    iget-object v6, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaseline:Ljava/lang/Object;

    invoke-static {v5, v6}, Lio/mesalabs/unica/camera/ApertureMode;->request(ILjava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    filled-new-array {v4, v5}, [Ljava/lang/Object;

    move-result-object v4

    invoke-virtual {v3, v2, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 354
    invoke-static {v2, p1}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    .line 355
    throw v1
    :try_end_ed
    .catch Ljava/lang/Exception; {:try_start_88 .. :try_end_ed} :catch_ee

    .line 346
    :cond_ed
    :goto_ed
    return-void

    .line 363
    :catch_ee
    move-exception p1

    .line 364
    const/4 v1, 0x0

    iput-boolean v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    .line 365
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    .line 366
    const-string v1, "Aperture request failed"

    invoke-static {v0, v1, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 368
    :goto_fa
    return-void

    .line 339
    :cond_fb
    :goto_fb
    return-void
.end method

.method open(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 225
    iget-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->maker:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    const/4 v1, 0x0

    const/4 v2, 0x1

    if-eq v0, p3, :cond_c

    move v0, v2

    goto :goto_d

    :cond_c
    move v0, v1

    .line 226
    :goto_d
    new-instance v3, Ljava/lang/ref/WeakReference;

    invoke-direct {v3, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    .line 227
    new-instance v3, Ljava/lang/ref/WeakReference;

    invoke-direct {v3, p2}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->makerHolder:Ljava/lang/ref/WeakReference;

    .line 228
    new-instance v3, Ljava/lang/ref/WeakReference;

    invoke-direct {v3, p3}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->maker:Ljava/lang/ref/WeakReference;

    .line 229
    const-string v3, "mCamDevice"

    invoke-static {p3, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    const-string v4, "p"

    invoke-static {v3, v4}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    iput-object v3, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->cameraId:Ljava/lang/String;

    .line 230
    const-string v3, "d"

    invoke-static {p1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    .line 231
    const-string v4, "v"

    invoke-static {p1, v4}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    .line 232
    iget-boolean v4, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    if-eqz v4, :cond_44

    if-eqz v0, :cond_58

    .line 233
    :cond_44
    iget-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->ownedCallback:Z

    const-string v4, "c"

    invoke-static {p1, v4}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/List;

    invoke-interface {v4}, Ljava/util/List;->isEmpty()Z

    move-result v4

    or-int/2addr v0, v4

    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->ownedCallback:Z

    .line 234
    invoke-static {p2, p1}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$smsetLensInfoCallback(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 236
    :cond_58
    invoke-static {p1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Float;

    iput-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    .line 237
    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    if-eqz p1, :cond_8d

    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    const/high16 p2, 0x3fc00000    # 1.5f

    sub-float/2addr p1, p2

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p1

    const p2, 0x3c23d70a    # 0.01f

    cmpl-float p1, p1, p2

    if-lez p1, :cond_8d

    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    const v0, 0x4019999a    # 2.4f

    sub-float/2addr p1, v0

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p1

    cmpl-float p1, p1, p2

    if-lez p1, :cond_8d

    const/4 p1, 0x0

    iput-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    .line 238
    :cond_8d
    iget-boolean p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaselineSaved:Z

    if-eqz p1, :cond_99

    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->baselineMaker:Ljava/lang/ref/WeakReference;

    invoke-virtual {p1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object p1

    if-eq p1, p3, :cond_de

    .line 239
    :cond_99
    invoke-virtual {p3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    const-class p2, Landroid/hardware/camera2/CaptureRequest$Key;

    filled-new-array {p2}, [Ljava/lang/Class;

    move-result-object p2

    const-string v0, "getPublicSetting"

    invoke-virtual {p1, v0, p2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object p1

    sget-object p2, Landroid/hardware/camera2/CaptureRequest;->LENS_APERTURE:Landroid/hardware/camera2/CaptureRequest$Key;

    filled-new-array {p2}, [Ljava/lang/Object;

    move-result-object p2

    invoke-virtual {p1, p3, p2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    iput-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaseline:Ljava/lang/Object;

    .line 240
    iput-boolean v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaselineSaved:Z

    .line 241
    new-instance p1, Ljava/lang/ref/WeakReference;

    invoke-direct {p1, p3}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->baselineMaker:Ljava/lang/ref/WeakReference;

    .line 242
    iput v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    .line 243
    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->autoBaseline:Ljava/lang/Object;

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "Native automatic aperture baseline="

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "UnicaAperture"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 245
    :cond_de
    iput-boolean v2, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    .line 246
    iget-object p1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->root:Ljava/lang/ref/WeakReference;

    invoke-virtual {p1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/view/View;

    .line 247
    if-eqz p1, :cond_ed

    invoke-static {p1, p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->attach(Landroid/view/View;Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;)V

    .line 248
    :cond_ed
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    .line 249
    return-void
.end method

.method public paint(Landroid/widget/TextView;Landroid/view/View;)V
    .registers 11

    .line 254
    iget v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    invoke-static {p1, v0}, Lio/mesalabs/unica/camera/QuickApertureControl;->-$$Nest$smapplyTypography(Landroid/widget/TextView;I)V

    .line 255
    iget v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    invoke-static {v0, v1}, Lio/mesalabs/unica/camera/ApertureMode;->label(ILjava/lang/Float;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 256
    iget-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_20

    iget-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    if-eqz v0, :cond_20

    iget-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    if-nez v0, :cond_20

    move v0, v1

    goto :goto_21

    :cond_20
    move v0, v2

    .line 257
    :goto_21
    invoke-virtual {p1}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v3

    invoke-virtual {p1}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v4

    invoke-virtual {v4}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v4

    const-string v5, "quick_setting_indicator_ev_text_color"

    const-string v6, "color"

    invoke-virtual {v3, v5, v6, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v3

    .line 258
    iget v4, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    if-eqz v4, :cond_44

    if-eqz v3, :cond_44

    invoke-virtual {p1}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v4

    invoke-virtual {v4, v3}, Landroid/content/Context;->getColor(I)I

    move-result v3

    goto :goto_45

    :cond_44
    const/4 v3, -0x1

    .line 259
    :goto_45
    invoke-virtual {p1}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v4

    if-eqz v0, :cond_4e

    const-string v5, "default_enable_alpha"

    goto :goto_50

    :cond_4e
    const-string v5, "default_disable_alpha"

    :goto_50
    invoke-virtual {p1}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v6

    invoke-virtual {v6}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v6

    const-string v7, "integer"

    invoke-virtual {v4, v5, v7, v6}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v4

    .line 260
    if-eqz v4, :cond_7f

    invoke-static {v3}, Landroid/graphics/Color;->alpha(I)I

    move-result v5

    invoke-virtual {p1}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v6

    invoke-virtual {v6, v4}, Landroid/content/res/Resources;->getInteger(I)I

    move-result v4

    mul-int/2addr v5, v4

    div-int/lit16 v5, v5, 0xff

    invoke-static {v3}, Landroid/graphics/Color;->red(I)I

    move-result v4

    invoke-static {v3}, Landroid/graphics/Color;->green(I)I

    move-result v6

    invoke-static {v3}, Landroid/graphics/Color;->blue(I)I

    move-result v3

    invoke-static {v5, v4, v6, v3}, Landroid/graphics/Color;->argb(IIII)I

    move-result v3

    .line 261
    :cond_7f
    invoke-virtual {p1, v3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 262
    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setEnabled(Z)V

    .line 263
    invoke-virtual {p1}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v3

    invoke-static {v3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    iget v4, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    invoke-static {v4}, Lio/mesalabs/unica/camera/ApertureMode;->next(I)I

    move-result v4

    invoke-static {v4}, Lio/mesalabs/unica/camera/ApertureMode;->name(I)Ljava/lang/String;

    move-result-object v4

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Aperture "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, ". Tap for "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 264
    invoke-virtual {p2, v3}, Landroid/view/View;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 265
    invoke-virtual {p2, v0}, Landroid/view/View;->setEnabled(Z)V

    .line 266
    iget v4, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->mode:I

    if-eqz v4, :cond_bf

    goto :goto_c0

    :cond_bf
    move v1, v2

    :goto_c0
    invoke-virtual {p2, v1}, Landroid/view/View;->setSelected(Z)V

    .line 267
    if-eq p2, p1, :cond_cc

    invoke-virtual {p2, v3}, Landroid/view/View;->setTooltipText(Ljava/lang/CharSequence;)V

    const/4 v1, 0x0

    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 268
    :cond_cc
    if-nez v0, :cond_d1

    invoke-virtual {p2, v2}, Landroid/view/View;->setPressed(Z)V

    .line 269
    :cond_d1
    return-void
.end method

.method positionPin()V
    .registers 9

    .line 312
    iget-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pin:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/widget/TextView;

    .line 313
    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->indicators:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/ViewGroup;

    .line 314
    if-eqz v0, :cond_95

    if-eqz v1, :cond_95

    invoke-virtual {v0}, Landroid/widget/TextView;->getVisibility()I

    move-result v2

    if-eqz v2, :cond_1c

    goto/16 :goto_95

    .line 315
    :cond_1c
    nop

    .line 316
    const/4 v2, 0x0

    const/4 v3, 0x0

    move v4, v2

    :goto_20
    invoke-virtual {v1}, Landroid/view/ViewGroup;->getChildCount()I

    move-result v5

    if-ge v4, v5, :cond_40

    .line 317
    invoke-virtual {v1, v4}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v5

    .line 318
    invoke-virtual {v5}, Landroid/view/View;->getVisibility()I

    move-result v6

    if-nez v6, :cond_3d

    if-eqz v3, :cond_3c

    invoke-virtual {v5}, Landroid/view/View;->getLeft()I

    move-result v6

    invoke-virtual {v3}, Landroid/view/View;->getLeft()I

    move-result v7

    if-ge v6, v7, :cond_3d

    :cond_3c
    move-object v3, v5

    .line 316
    :cond_3d
    add-int/lit8 v4, v4, 0x1

    goto :goto_20

    .line 320
    :cond_40
    if-eqz v3, :cond_94

    invoke-virtual {v3}, Landroid/view/View;->getWidth()I

    move-result v1

    if-nez v1, :cond_49

    goto :goto_94

    .line 321
    :cond_49
    const/4 v1, 0x2

    new-array v4, v1, [I

    new-array v1, v1, [I

    .line 322
    invoke-virtual {v3, v4}, Landroid/view/View;->getLocationOnScreen([I)V

    .line 323
    invoke-virtual {v0}, Landroid/widget/TextView;->getParent()Landroid/view/ViewParent;

    move-result-object v5

    check-cast v5, Landroid/view/View;

    invoke-virtual {v5, v1}, Landroid/view/View;->getLocationOnScreen([I)V

    .line 324
    invoke-virtual {v3}, Landroid/view/View;->getWidth()I

    move-result v5

    invoke-virtual {v3}, Landroid/view/View;->getHeight()I

    move-result v3

    .line 325
    aget v6, v4, v2

    aget v7, v1, v2

    sub-int/2addr v6, v7

    sub-int/2addr v6, v5

    invoke-static {v2, v6}, Ljava/lang/Math;->max(II)I

    move-result v2

    const/4 v6, 0x1

    aget v4, v4, v6

    aget v1, v1, v6

    sub-int/2addr v4, v1

    .line 326
    invoke-virtual {v0}, Landroid/widget/TextView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v1

    check-cast v1, Landroid/view/ViewGroup$MarginLayoutParams;

    .line 327
    iget v6, v1, Landroid/view/ViewGroup$MarginLayoutParams;->width:I

    if-ne v6, v5, :cond_88

    iget v6, v1, Landroid/view/ViewGroup$MarginLayoutParams;->height:I

    if-ne v6, v3, :cond_88

    iget v6, v1, Landroid/view/ViewGroup$MarginLayoutParams;->leftMargin:I

    if-ne v6, v2, :cond_88

    iget v6, v1, Landroid/view/ViewGroup$MarginLayoutParams;->topMargin:I

    if-eq v6, v4, :cond_93

    .line 328
    :cond_88
    iput v5, v1, Landroid/view/ViewGroup$MarginLayoutParams;->width:I

    .line 329
    iput v3, v1, Landroid/view/ViewGroup$MarginLayoutParams;->height:I

    .line 330
    iput v2, v1, Landroid/view/ViewGroup$MarginLayoutParams;->leftMargin:I

    .line 331
    iput v4, v1, Landroid/view/ViewGroup$MarginLayoutParams;->topMargin:I

    .line 332
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 334
    :cond_93
    return-void

    .line 320
    :cond_94
    :goto_94
    return-void

    .line 314
    :cond_95
    :goto_95
    return-void
.end method

.method update()V
    .registers 3

    .line 272
    iget-object v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pin:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/widget/TextView;

    .line 273
    if-eqz v0, :cond_1f

    .line 274
    invoke-virtual {p0, v0, v0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->paint(Landroid/widget/TextView;Landroid/view/View;)V

    .line 275
    iget-boolean v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    if-eqz v1, :cond_17

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    if-eqz v1, :cond_17

    const/4 v1, 0x0

    goto :goto_19

    :cond_17
    const/16 v1, 0x8

    :goto_19
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 276
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->positionPin()V

    .line 278
    :cond_1f
    invoke-static {p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->repaint(Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;)V

    .line 279
    return-void
.end method
