.class public final Lio/mesalabs/unica/camera/QuickApertureControl;
.super Ljava/lang/Object;
.source "QuickApertureControl.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lio/mesalabs/unica/camera/QuickApertureControl$Session;
    }
.end annotation


# static fields
.field static final TAG:Ljava/lang/String; = "UnicaAperture"

.field private static volatile active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

.field private static final engines:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Landroid/view/View;",
            "Ljava/lang/ref/WeakReference<",
            "Ljava/lang/Object;",
            ">;>;"
        }
    .end annotation
.end field

.field private static final main:Landroid/os/Handler;

.field private static final sessions:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Landroid/view/View;",
            "Lio/mesalabs/unica/camera/QuickApertureControl$Session;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static bridge synthetic -$$Nest$sfgetmain()Landroid/os/Handler;
    .registers 1

    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$smapplyTypography(Landroid/widget/TextView;I)V
    .registers 2

    invoke-static {p0, p1}, Lio/mesalabs/unica/camera/QuickApertureControl;->applyTypography(Landroid/widget/TextView;I)V

    return-void
.end method

.method static bridge synthetic -$$Nest$sminstallStockFeedback(Landroid/widget/TextView;)V
    .registers 1

    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->installStockFeedback(Landroid/widget/TextView;)V

    return-void
.end method

.method static bridge synthetic -$$Nest$smsetLensInfoCallback(Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 2

    invoke-static {p0, p1}, Lio/mesalabs/unica/camera/QuickApertureControl;->setLensInfoCallback(Ljava/lang/Object;Ljava/lang/Object;)V

    return-void
.end method

.method static constructor <clinit>()V
    .registers 2

    .line 23
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    .line 24
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    .line 25
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->engines:Ljava/util/WeakHashMap;

    return-void
.end method

.method public constructor <init>()V
    .registers 1

    .line 21
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static applyTypography(Landroid/widget/TextView;I)V
    .registers 6

    .line 158
    invoke-virtual {p0}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {p0}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "SecNumFixedSemiBold"

    const-string v3, "style"

    invoke-virtual {v0, v2, v3, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    .line 159
    if-eqz v0, :cond_19

    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setTextAppearance(I)V

    .line 160
    :cond_19
    invoke-virtual {p0}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {p0}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "quick_setting_indicator_ev_text_size"

    const-string v3, "dimen"

    invoke-virtual {v0, v2, v3, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    .line 161
    const/4 v1, 0x1

    if-nez p1, :cond_36

    const/high16 p1, 0x41300000    # 11.0f

    invoke-virtual {p0, v1, p1}, Landroid/widget/TextView;->setTextSize(IF)V

    goto :goto_4b

    .line 162
    :cond_36
    if-eqz v0, :cond_45

    invoke-virtual {p0}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object p1

    invoke-virtual {p1, v0}, Landroid/content/res/Resources;->getDimension(I)F

    move-result p1

    const/4 v0, 0x0

    invoke-virtual {p0, v0, p1}, Landroid/widget/TextView;->setTextSize(IF)V

    goto :goto_4b

    .line 163
    :cond_45
    const p1, 0x413b3333    # 11.7f

    invoke-virtual {p0, v1, p1}, Landroid/widget/TextView;->setTextSize(IF)V

    .line 164
    :goto_4b
    return-void
.end method

.method static bind(Landroid/view/View;)V
    .registers 6

    .line 51
    if-nez p0, :cond_3

    return-void

    .line 52
    :cond_3
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->engines:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/ref/WeakReference;

    .line 53
    const/4 v1, 0x0

    if-nez v0, :cond_10

    move-object v0, v1

    goto :goto_14

    :cond_10
    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    .line 54
    :goto_14
    if-nez v0, :cond_17

    return-void

    .line 56
    :cond_17
    :try_start_17
    const-string v2, "b"

    invoke-static {v0, v2}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    .line 57
    if-nez v2, :cond_21

    move-object v3, v1

    goto :goto_27

    :cond_21
    const-string v3, "f"

    invoke-static {v2, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    .line 58
    :goto_27
    if-eqz v3, :cond_4e

    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v4

    invoke-static {v4, v3}, Lio/mesalabs/unica/camera/ApertureControl;->dualAperture(Landroid/content/Context;Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_34

    goto :goto_4e

    .line 64
    :cond_34
    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v1, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 65
    if-nez v1, :cond_48

    .line 66
    new-instance v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;-><init>(Landroid/view/View;)V

    .line 67
    sget-object v4, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v4, p0, v1}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 69
    :cond_48
    sput-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 70
    invoke-virtual {v1, v0, v2, v3}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->open(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V

    .line 73
    goto :goto_6a

    .line 59
    :cond_4e
    :goto_4e
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 60
    if-eqz p0, :cond_5b

    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->close()V

    .line 61
    :cond_5b
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    if-ne v0, p0, :cond_61

    sput-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;
    :try_end_61
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_61} :catch_62

    .line 62
    :cond_61
    return-void

    .line 71
    :catch_62
    move-exception p0

    .line 72
    const-string v0, "UnicaAperture"

    const-string v1, "Aperture native item unavailable; stock controls retained"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 74
    :goto_6a
    return-void
.end method

.method public static hide(Ljava/lang/Object;)V
    .registers 2

    .line 88
    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resolve(Ljava/lang/Object;)Landroid/view/View;

    move-result-object p0

    .line 89
    if-nez p0, :cond_8

    const/4 p0, 0x0

    goto :goto_10

    :cond_8
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 90
    :goto_10
    if-eqz p0, :cond_15

    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->clearPressed()V

    .line 91
    :cond_15
    return-void
.end method

.method private static installStockFeedback(Landroid/widget/TextView;)V
    .registers 5

    .line 167
    invoke-virtual {p0}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {p0}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "default_ripple_effect"

    const-string v3, "drawable"

    invoke-virtual {v0, v2, v3, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    .line 168
    if-nez v0, :cond_17

    return-void

    .line 169
    :cond_17
    invoke-virtual {p0}, Landroid/widget/TextView;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v1

    iget v1, v1, Landroid/util/DisplayMetrics;->density:F

    const/high16 v2, 0x42200000    # 40.0f

    mul-float/2addr v1, v2

    invoke-static {v1}, Ljava/lang/Math;->round(F)I

    move-result v1

    .line 170
    new-instance v2, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda3;

    invoke-direct {v2, v1, p0, v0}, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda3;-><init>(ILandroid/widget/TextView;I)V

    invoke-virtual {p0, v2}, Landroid/widget/TextView;->addOnLayoutChangeListener(Landroid/view/View$OnLayoutChangeListener;)V

    .line 176
    return-void
.end method

.method static synthetic lambda$installStockFeedback$3(ILandroid/widget/TextView;ILandroid/view/View;IIIIIIII)V
    .registers 18

    .line 171
    sub-int/2addr p6, p4

    if-lez p6, :cond_30

    sub-int/2addr p7, p5

    if-lez p7, :cond_30

    sub-int p3, p10, p8

    if-ne p6, p3, :cond_f

    sub-int p3, p11, p9

    if-ne p7, p3, :cond_f

    goto :goto_30

    .line 172
    :cond_f
    invoke-static {p6, p7}, Ljava/lang/Math;->min(II)I

    move-result p3

    invoke-static {p0, p3}, Ljava/lang/Math;->min(II)I

    move-result p0

    .line 173
    new-instance v0, Landroid/graphics/drawable/InsetDrawable;

    invoke-virtual {p1}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object p3

    invoke-virtual {p3, p2}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v1

    sub-int/2addr p6, p0

    div-int/lit8 v2, p6, 0x2

    sub-int/2addr p7, p0

    div-int/lit8 v3, p7, 0x2

    move v4, v2

    move v5, v3

    invoke-direct/range {v0 .. v5}, Landroid/graphics/drawable/InsetDrawable;-><init>(Landroid/graphics/drawable/Drawable;IIII)V

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 175
    return-void

    .line 171
    :cond_30
    :goto_30
    return-void
.end method

.method static synthetic lambda$onEngineState$1(Ljava/lang/Object;)V
    .registers 4

    .line 120
    new-instance v0, Ljava/util/ArrayList;

    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v1}, Ljava/util/WeakHashMap;->values()Ljava/util/Collection;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_f
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_2f

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 121
    iget-object v2, v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    if-ne v2, p0, :cond_2e

    iget-object v1, v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->root:Ljava/lang/ref/WeakReference;

    invoke-virtual {v1}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/View;

    invoke-static {v1}, Lio/mesalabs/unica/camera/QuickApertureControl;->bind(Landroid/view/View;)V

    .line 122
    :cond_2e
    goto :goto_f

    .line 123
    :cond_2f
    new-instance v0, Ljava/util/ArrayList;

    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->engines:Ljava/util/WeakHashMap;

    invoke-virtual {v1}, Ljava/util/WeakHashMap;->keySet()Ljava/util/Set;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_3e
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_66

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/View;

    .line 124
    sget-object v2, Lio/mesalabs/unica/camera/QuickApertureControl;->engines:Ljava/util/WeakHashMap;

    invoke-virtual {v2, v1}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/ref/WeakReference;

    .line 125
    if-eqz v2, :cond_65

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    if-ne v2, p0, :cond_65

    sget-object v2, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v2, v1}, Ljava/util/WeakHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_65

    invoke-static {v1}, Lio/mesalabs/unica/camera/QuickApertureControl;->bind(Landroid/view/View;)V

    .line 126
    :cond_65
    goto :goto_3e

    .line 127
    :cond_66
    return-void
.end method

.method static synthetic lambda$onLensInfo$2(Lio/mesalabs/unica/camera/QuickApertureControl$Session;)V
    .registers 3

    .line 142
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    if-ne v0, p0, :cond_11

    .line 143
    const/4 v0, 0x0

    iput-boolean v0, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->pending:Z

    .line 144
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    iget-object v1, p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->timeout:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 145
    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    .line 147
    :cond_11
    return-void
.end method

.method static synthetic lambda$resetEngine$0(Ljava/lang/Object;)V
    .registers 1

    .line 106
    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resetEngine(Ljava/lang/Object;)V

    return-void
.end method

.method static named(Landroid/view/View;Ljava/lang/String;)Landroid/view/View;
    .registers 5

    .line 154
    invoke-virtual {p0}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "id"

    invoke-virtual {v0, p1, v2, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    invoke-virtual {p0, p1}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object p0

    return-object p0
.end method

.method public static onEngineState(Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 3

    .line 118
    instance-of v0, p1, Ljava/lang/Enum;

    if-eqz v0, :cond_1e

    check-cast p1, Ljava/lang/Enum;

    invoke-virtual {p1}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object p1

    const-string v0, "PREVIEWING"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_13

    goto :goto_1e

    .line 119
    :cond_13
    sget-object p1, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    new-instance v0, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda2;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda2;-><init>(Ljava/lang/Object;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 128
    return-void

    .line 118
    :cond_1e
    :goto_1e
    return-void
.end method

.method public static onLensInfo(Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 5

    .line 131
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 132
    if-eqz v0, :cond_77

    iget-boolean v1, v0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->bound:Z

    if-nez v1, :cond_9

    goto :goto_77

    .line 134
    :cond_9
    :try_start_9
    const-string v1, "p"

    invoke-static {p1, v1}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    .line 135
    iget-object v1, v0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->cameraId:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_1a

    return-void

    .line 136
    :cond_1a
    const-string p1, "a"

    invoke-static {p0, p1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Float;

    .line 137
    if-eqz p0, :cond_6d

    invoke-virtual {p0}, Ljava/lang/Float;->floatValue()F

    move-result p1

    const/high16 v1, 0x3fc00000    # 1.5f

    sub-float/2addr p1, v1

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p1

    const v1, 0x3c23d70a    # 0.01f

    cmpl-float p1, p1, v1

    if-lez p1, :cond_47

    invoke-virtual {p0}, Ljava/lang/Float;->floatValue()F

    move-result p1

    const v2, 0x4019999a    # 2.4f

    sub-float/2addr p1, v2

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p1

    cmpl-float p1, p1, v1

    if-lez p1, :cond_47

    goto :goto_6d

    .line 138
    :cond_47
    iget-object p1, v0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    .line 139
    if-eqz p1, :cond_60

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    invoke-virtual {p0}, Ljava/lang/Float;->floatValue()F

    move-result v1

    sub-float/2addr p1, v1

    invoke-static {p1}, Ljava/lang/Math;->abs(F)F

    move-result p1

    const v1, 0x3a83126f    # 0.001f

    cmpg-float p1, p1, v1

    if-gez p1, :cond_60

    return-void

    .line 140
    :cond_60
    iput-object p0, v0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->reported:Ljava/lang/Float;

    .line 141
    sget-object p0, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    new-instance p1, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda1;

    invoke-direct {p1, v0}, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda1;-><init>(Lio/mesalabs/unica/camera/QuickApertureControl$Session;)V

    invoke-virtual {p0, p1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_6c
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_6c} :catch_6e

    .line 150
    goto :goto_76

    .line 137
    :cond_6d
    :goto_6d
    return-void

    .line 148
    :catch_6e
    move-exception p0

    .line 149
    const-string p1, "UnicaAperture"

    const-string v0, "Lens result unavailable"

    invoke-static {p1, v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 151
    :goto_76
    return-void

    .line 132
    :cond_77
    :goto_77
    return-void
.end method

.method public static prepare(Ljava/lang/Object;)V
    .registers 4

    .line 40
    :try_start_0
    const-string v0, "e"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/View;

    .line 41
    const-string v1, "d"

    invoke-static {p0, v1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    .line 42
    if-eqz v0, :cond_21

    if-nez p0, :cond_13

    goto :goto_21

    .line 43
    :cond_13
    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->engines:Ljava/util/WeakHashMap;

    new-instance v2, Ljava/lang/ref/WeakReference;

    invoke-direct {v2, p0}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    invoke-virtual {v1, v0, v2}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 44
    invoke-static {v0}, Lio/mesalabs/unica/camera/QuickApertureControl;->bind(Landroid/view/View;)V
    :try_end_20
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_20} :catch_22

    .line 47
    goto :goto_2a

    .line 42
    :cond_21
    :goto_21
    return-void

    .line 45
    :catch_22
    move-exception p0

    .line 46
    const-string v0, "UnicaAperture"

    const-string v1, "Aperture prepare"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 48
    :goto_2a
    return-void
.end method

.method public static resetEngine(Ljava/lang/Object;)V
    .registers 4

    .line 105
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_15

    .line 106
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->main:Landroid/os/Handler;

    new-instance v1, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/camera/QuickApertureControl$$ExternalSyntheticLambda0;-><init>(Ljava/lang/Object;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 107
    return-void

    .line 109
    :cond_15
    new-instance v0, Ljava/util/ArrayList;

    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v1}, Ljava/util/WeakHashMap;->values()Ljava/util/Collection;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_24
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_43

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 110
    iget-object v2, v1, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->engine:Ljava/lang/ref/WeakReference;

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    if-ne v2, p0, :cond_42

    .line 111
    invoke-virtual {v1}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->close()V

    .line 112
    sget-object v2, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    if-ne v2, v1, :cond_42

    const/4 v1, 0x0

    sput-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 114
    :cond_42
    goto :goto_24

    .line 115
    :cond_43
    return-void
.end method

.method private static resolve(Ljava/lang/Object;)Landroid/view/View;
    .registers 2

    .line 29
    instance-of v0, p0, Landroid/view/View;

    if-eqz v0, :cond_7

    check-cast p0, Landroid/view/View;

    return-object p0

    .line 31
    :cond_7
    :try_start_7
    const-string v0, "this$0"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    .line 32
    instance-of v0, p0, Landroid/view/View;

    if-eqz v0, :cond_14

    check-cast p0, Landroid/view/View;
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_13} :catch_15

    return-object p0

    .line 34
    :cond_14
    goto :goto_16

    .line 33
    :catch_15
    move-exception p0

    .line 35
    :goto_16
    const/4 p0, 0x0

    return-object p0
.end method

.method private static setLensInfoCallback(Ljava/lang/Object;Ljava/lang/Object;)V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 179
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object v0

    .line 180
    const-string v1, "u8.q"

    const/4 v2, 0x1

    invoke-static {v1, v2, v0}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v1

    .line 181
    const-string v3, "LENS_INFO"

    invoke-virtual {v1, v3}, Ljava/lang/Class;->getField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v3

    const/4 v4, 0x0

    invoke-virtual {v3, v4}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    .line 182
    const-string v4, "com.samsung.android.camera.core2.callback.MakerCallback"

    invoke-static {v4, v2, v0}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v0

    .line 183
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    const-string v4, "h"

    filled-new-array {v1, v0}, [Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v2, v4, v0}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 184
    filled-new-array {v3, p1}, [Ljava/lang/Object;

    move-result-object p1

    invoke-virtual {v0, p0, p1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 185
    return-void
.end method

.method public static settle(Ljava/lang/Object;)V
    .registers 2

    .line 82
    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resolve(Ljava/lang/Object;)Landroid/view/View;

    move-result-object p0

    .line 83
    if-nez p0, :cond_8

    const/4 p0, 0x0

    goto :goto_10

    :cond_8
    sget-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 84
    :goto_10
    if-eqz p0, :cond_15

    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->update()V

    .line 85
    :cond_15
    return-void
.end method

.method public static show(Ljava/lang/Object;)V
    .registers 1

    .line 77
    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->resolve(Ljava/lang/Object;)Landroid/view/View;

    move-result-object p0

    .line 78
    if-eqz p0, :cond_9

    invoke-static {p0}, Lio/mesalabs/unica/camera/QuickApertureControl;->bind(Landroid/view/View;)V

    .line 79
    :cond_9
    return-void
.end method

.method public static stop(Ljava/lang/Object;)V
    .registers 3

    .line 95
    :try_start_0
    const-string v0, "e"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/view/View;

    .line 96
    const/4 v0, 0x0

    if-nez p0, :cond_d

    move-object p0, v0

    goto :goto_15

    :cond_d
    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->sessions:Ljava/util/WeakHashMap;

    invoke-virtual {v1, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    .line 97
    :goto_15
    if-eqz p0, :cond_1a

    invoke-virtual {p0}, Lio/mesalabs/unica/camera/QuickApertureControl$Session;->close()V

    .line 98
    :cond_1a
    sget-object v1, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;

    if-ne v1, p0, :cond_20

    sput-object v0, Lio/mesalabs/unica/camera/QuickApertureControl;->active:Lio/mesalabs/unica/camera/QuickApertureControl$Session;
    :try_end_20
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_20} :catch_21

    .line 101
    :cond_20
    goto :goto_29

    .line 99
    :catch_21
    move-exception p0

    .line 100
    const-string v0, "UnicaAperture"

    const-string v1, "Aperture stop"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 102
    :goto_29
    return-void
.end method
