.class public final Lio/mesalabs/unica/camera/ApertureAdapterItems;
.super Ljava/lang/Object;
.source "ApertureAdapterItems.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;,
        Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;
    }
.end annotation


# static fields
.field static final ITEM_ID:I = -0x554e

.field static final MARKER:Ljava/lang/String; = "UN1CA_NATIVE_APERTURE_ITEM"

.field private static final customized:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Landroid/view/View;",
            "Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;",
            ">;"
        }
    .end annotation
.end field

.field private static final owners:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Ljava/lang/Object;",
            "Ljava/lang/ref/WeakReference<",
            "Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;",
            ">;>;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 29
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owners:Ljava/util/WeakHashMap;

    .line 30
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    return-void
.end method

.method public constructor <init>()V
    .registers 1

    .line 20
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static attach(Landroid/view/View;Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;)V
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 66
    const-string v0, "i"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    .line 67
    if-nez v0, :cond_9

    return-void

    .line 68
    :cond_9
    sget-object v1, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owners:Ljava/util/WeakHashMap;

    new-instance v2, Ljava/lang/ref/WeakReference;

    invoke-direct {v2, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    invoke-virtual {v1, v0, v2}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 69
    invoke-static {v0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->refresh(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1c

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->notifyLater(Landroid/view/View;Ljava/lang/Object;)V

    .line 70
    :cond_1c
    return-void
.end method

.method public static bind(Ljava/lang/Object;Ljava/lang/Object;I)Z
    .registers 16

    .line 139
    const-string v0, "a"

    const/4 v1, 0x0

    :try_start_3
    const-string v2, "f"

    invoke-static {p0, v2}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/List;

    .line 140
    if-eqz v2, :cond_15a

    if-ltz p2, :cond_15a

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v3

    if-lt p2, v3, :cond_17

    goto/16 :goto_15a

    .line 141
    :cond_17
    invoke-interface {v2, p2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p2

    .line 142
    invoke-static {p1, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/view/View;

    .line 143
    const-string v3, "b"

    invoke-static {p1, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Landroid/widget/ImageView;

    .line 144
    const-string v4, "c"

    invoke-static {p1, v4}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroid/widget/TextView;

    .line 145
    invoke-static {p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owner(Ljava/lang/Object;)Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;

    move-result-object v5

    .line 146
    invoke-static {p2}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->marker(Ljava/lang/Object;)Z

    move-result v6

    const/4 v7, 0x1

    if-eqz v6, :cond_44

    if-nez v5, :cond_44

    .line 147
    const/16 p0, 0x8

    invoke-virtual {v2, p0}, Landroid/view/View;->setVisibility(I)V

    .line 148
    return v7

    .line 150
    :cond_44
    invoke-static {p2}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->marker(Ljava/lang/Object;)Z

    move-result v6

    const/4 v8, 0x4

    const/4 v9, 0x0

    if-nez v6, :cond_8b

    .line 151
    sget-object p0, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    invoke-virtual {p0, v2}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;

    .line 152
    if-eqz p0, :cond_8a

    .line 153
    move-object p2, p1

    check-cast p2, Landroid/view/View$OnClickListener;

    invoke-virtual {v2, p2}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 154
    check-cast p1, Landroid/view/View$OnKeyListener;

    invoke-virtual {v2, p1}, Landroid/view/View;->setOnKeyListener(Landroid/view/View$OnKeyListener;)V

    .line 155
    invoke-virtual {v2, v9}, Landroid/view/View;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 156
    invoke-virtual {v2, v9}, Landroid/view/View;->setTooltipText(Ljava/lang/CharSequence;)V

    .line 157
    invoke-virtual {v2, v9}, Landroid/view/View;->setStateDescription(Ljava/lang/CharSequence;)V

    .line 158
    invoke-virtual {v2, v1}, Landroid/view/View;->setVisibility(I)V

    .line 159
    invoke-virtual {v2, v7}, Landroid/view/View;->setEnabled(Z)V

    .line 160
    invoke-virtual {v2, v1}, Landroid/view/View;->setSelected(Z)V

    .line 161
    invoke-virtual {v2, v1}, Landroid/view/View;->setPressed(Z)V

    .line 162
    iget-object p0, p0, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;->textParams:Landroid/widget/FrameLayout$LayoutParams;

    invoke-virtual {v4, p0}, Landroid/widget/TextView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 163
    invoke-virtual {v4, v9}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 164
    invoke-virtual {v4, v8}, Landroid/widget/TextView;->setVisibility(I)V

    .line 165
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setPressed(Z)V

    .line 166
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setDuplicateParentStateEnabled(Z)V

    .line 167
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setVisibility(I)V

    .line 169
    :cond_8a
    return v1

    .line 171
    :cond_8b
    sget-object v6, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    invoke-virtual {v6, v2}, Ljava/util/WeakHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_9d

    sget-object v6, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    new-instance v10, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;

    invoke-direct {v10, p1, v4}, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;-><init>(Ljava/lang/Object;Landroid/widget/TextView;)V

    invoke-virtual {v6, v2, v10}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 172
    :cond_9d
    const-string v6, "g"

    invoke-static {p1, v6, p2}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 173
    invoke-virtual {v2}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    move-result-object p2

    .line 174
    invoke-virtual {v2}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    move-result-object v6

    const-string v10, "quick_setting_item_size"

    const-string v11, "dimen"

    invoke-virtual {v2}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v12

    invoke-virtual {v12}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v6, v10, v11, v12}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v6

    .line 173
    invoke-virtual {p2, v6}, Landroid/content/res/Resources;->getDimensionPixelSize(I)I

    move-result p2

    .line 175
    new-instance v6, Landroid/widget/FrameLayout$LayoutParams;

    const/16 v10, 0x11

    invoke-direct {v6, p2, p2, v10}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 176
    invoke-virtual {v4, v6}, Landroid/widget/TextView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 177
    invoke-virtual {v4, v10}, Landroid/widget/TextView;->setGravity(I)V

    .line 178
    invoke-virtual {v4, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 179
    invoke-virtual {v4, v1}, Landroid/widget/TextView;->setClickable(Z)V

    .line 180
    invoke-virtual {v4, v1}, Landroid/widget/TextView;->setFocusable(Z)V

    .line 181
    const/4 p2, 0x2

    invoke-virtual {v4, p2}, Landroid/widget/TextView;->setImportantForAccessibility(I)V

    .line 182
    invoke-virtual {v3, v9}, Landroid/widget/ImageView;->setImageDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 183
    const/high16 p2, 0x3f800000    # 1.0f

    invoke-virtual {v3, p2}, Landroid/widget/ImageView;->setAlpha(F)V

    .line 184
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setDuplicateParentStateEnabled(Z)V

    .line 185
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setFocusable(Z)V

    .line 186
    invoke-virtual {v3, v1}, Landroid/widget/ImageView;->setPressed(Z)V

    .line 187
    invoke-virtual {v2}, Landroid/view/View;->getResources()Landroid/content/res/Resources;

    move-result-object p2

    const-string v6, "default_ripple_effect"

    const-string v9, "drawable"

    invoke-virtual {v2}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v10

    invoke-virtual {v10}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {p2, v6, v9, v10}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p2

    .line 188
    if-eqz p2, :cond_10a

    invoke-virtual {v2}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v6

    invoke-virtual {v6, p2}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object p2

    invoke-virtual {v3, p2}, Landroid/widget/ImageView;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 189
    :cond_10a
    const-string p2, "d"

    invoke-static {p1, p2}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Landroid/view/View;

    .line 190
    if-eqz p2, :cond_117

    invoke-virtual {p2, v8}, Landroid/view/View;->setVisibility(I)V

    .line 191
    :cond_117
    invoke-virtual {v4}, Landroid/widget/TextView;->bringToFront()V

    .line 192
    invoke-virtual {v2, v1}, Landroid/view/View;->setVisibility(I)V

    .line 193
    invoke-virtual {v2, v7}, Landroid/view/View;->setClickable(Z)V

    .line 194
    invoke-virtual {v2, v7}, Landroid/view/View;->setFocusable(Z)V

    .line 195
    invoke-virtual {v2, v5}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 196
    new-instance p2, Lio/mesalabs/unica/camera/ApertureAdapterItems$$ExternalSyntheticLambda1;

    invoke-direct {p2, v3}, Lio/mesalabs/unica/camera/ApertureAdapterItems$$ExternalSyntheticLambda1;-><init>(Landroid/widget/ImageView;)V

    invoke-virtual {v2, p2}, Landroid/view/View;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    .line 203
    invoke-interface {v5, v4, v2}, Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;->paint(Landroid/widget/TextView;Landroid/view/View;)V

    .line 204
    const-string p2, "h"

    invoke-static {p0, p2}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Integer;

    invoke-virtual {p0}, Ljava/lang/Integer;->intValue()I

    move-result p0

    .line 205
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p2

    sget-object v2, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    filled-new-array {v2}, [Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {p2, v0, v2}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object p2

    .line 206
    invoke-virtual {p2, v7}, Ljava/lang/reflect/Method;->setAccessible(Z)V

    .line 207
    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    invoke-virtual {p2, p1, p0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_159
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_159} :catch_15b

    .line 208
    return v7

    .line 140
    :cond_15a
    :goto_15a
    return v1

    .line 209
    :catch_15b
    move-exception p0

    .line 210
    const-string p1, "UnicaAperture"

    const-string p2, "Native aperture binder"

    invoke-static {p1, p2, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 211
    return v1
.end method

.method public static detach(Landroid/view/View;)V
    .registers 3

    .line 74
    :try_start_0
    const-string v0, "i"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    .line 75
    if-nez v0, :cond_9

    return-void

    .line 76
    :cond_9
    sget-object v1, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owners:Ljava/util/WeakHashMap;

    invoke-virtual {v1, v0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 77
    invoke-static {v0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->refresh(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_17

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->notifyLater(Landroid/view/View;Ljava/lang/Object;)V
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_17} :catch_18

    .line 80
    :cond_17
    goto :goto_20

    .line 78
    :catch_18
    move-exception p0

    .line 79
    const-string v0, "UnicaAperture"

    const-string v1, "Native item detach"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 81
    :goto_20
    return-void
.end method

.method static synthetic lambda$bind$1(Landroid/widget/ImageView;Landroid/view/View;Landroid/view/MotionEvent;)Z
    .registers 8

    .line 197
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getActionMasked()I

    move-result v0

    .line 198
    const/4 v1, 0x0

    const/4 v2, 0x1

    if-nez v0, :cond_c

    invoke-virtual {p0, v2}, Landroid/widget/ImageView;->setPressed(Z)V

    goto :goto_49

    .line 199
    :cond_c
    if-eq v0, v2, :cond_46

    const/4 v3, 0x3

    if-ne v0, v3, :cond_12

    goto :goto_46

    .line 200
    :cond_12
    const/4 v3, 0x2

    if-ne v0, v3, :cond_49

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F

    move-result v0

    const/4 v3, 0x0

    cmpl-float v0, v0, v3

    if-ltz v0, :cond_41

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F

    move-result v0

    invoke-virtual {p1}, Landroid/view/View;->getWidth()I

    move-result v4

    int-to-float v4, v4

    cmpg-float v0, v0, v4

    if-gez v0, :cond_41

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F

    move-result v0

    cmpl-float v0, v0, v3

    if-ltz v0, :cond_41

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F

    move-result p2

    invoke-virtual {p1}, Landroid/view/View;->getHeight()I

    move-result p1

    int-to-float p1, p1

    cmpg-float p1, p2, p1

    if-gez p1, :cond_41

    goto :goto_42

    :cond_41
    move v2, v1

    :goto_42
    invoke-virtual {p0, v2}, Landroid/widget/ImageView;->setPressed(Z)V

    goto :goto_49

    .line 199
    :cond_46
    :goto_46
    invoke-virtual {p0, v1}, Landroid/widget/ImageView;->setPressed(Z)V

    .line 201
    :cond_49
    :goto_49
    return v1
.end method

.method static synthetic lambda$notifyLater$0(Ljava/lang/Object;)V
    .registers 3

    .line 85
    :try_start_0
    const-string v0, "notifyDataSetChanged"

    invoke-static {p0, v0}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_5} :catch_6

    .line 86
    goto :goto_e

    :catch_6
    move-exception p0

    const-string v0, "UnicaAperture"

    const-string v1, "Native adapter refresh"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 87
    :goto_e
    return-void
.end method

.method static marker(Ljava/lang/Object;)Z
    .registers 3

    .line 55
    :try_start_0
    const-string v0, "UN1CA_NATIVE_APERTURE_ITEM"

    const-string v1, "f"

    invoke-static {p0, v1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_c} :catch_d

    return p0

    .line 56
    :catch_d
    move-exception p0

    const/4 p0, 0x0

    return p0
.end method

.method static notifyLater(Landroid/view/View;Ljava/lang/Object;)V
    .registers 3

    .line 84
    new-instance v0, Lio/mesalabs/unica/camera/ApertureAdapterItems$$ExternalSyntheticLambda0;

    invoke-direct {v0, p1}, Lio/mesalabs/unica/camera/ApertureAdapterItems$$ExternalSyntheticLambda0;-><init>(Ljava/lang/Object;)V

    invoke-virtual {p0, v0}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z

    .line 88
    return-void
.end method

.method static owner(Ljava/lang/Object;)Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;
    .registers 3

    .line 60
    sget-object v0, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owners:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/ref/WeakReference;

    .line 61
    const/4 v0, 0x0

    if-nez p0, :cond_d

    move-object p0, v0

    goto :goto_13

    :cond_d
    invoke-virtual {p0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;

    .line 62
    :goto_13
    if-eqz p0, :cond_1c

    invoke-interface {p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;->available()Z

    move-result v1

    if-eqz v1, :cond_1c

    move-object v0, p0

    :cond_1c
    return-object v0
.end method

.method public static refresh(Ljava/lang/Object;)Z
    .registers 15

    .line 92
    const-string v0, "UnicaAperture"

    const-string v1, "b"

    const-string v2, "f"

    const/4 v3, 0x0

    :try_start_7
    const-string v4, "MAIN"

    invoke-static {p0, v1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Enum;

    invoke-virtual {v5}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_1a

    return v3

    .line 93
    :cond_1a
    invoke-static {p0, v2}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/List;

    .line 94
    if-nez v4, :cond_23

    return v3

    .line 95
    :cond_23
    new-instance v5, Ljava/util/ArrayList;

    invoke-direct {v5}, Ljava/util/ArrayList;-><init>()V

    .line 96
    nop

    .line 97
    invoke-interface {v4}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v6

    const/4 v7, 0x0

    move-object v8, v7

    move-object v9, v8

    :goto_30
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v10
    :try_end_34
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_34} :catch_132

    const-string v11, "a"

    if-eqz v10, :cond_6b

    :try_start_38
    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v10

    .line 98
    invoke-static {v10}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->marker(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_44

    move-object v9, v10

    goto :goto_30

    .line 99
    :cond_44
    invoke-virtual {v5, v10}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 100
    invoke-static {v10, v11}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Ljava/lang/Enum;

    invoke-virtual {v11}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object v11

    .line 101
    const-string v12, "MOTION_PHOTO_MENU"

    invoke-virtual {v12, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_69

    const-string v12, "MOTION_PHOTO_TOGGLE_MENU"

    invoke-virtual {v12, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_69

    const-string v12, "MOTION_PHOTO_SELECT_MENU"

    invoke-virtual {v12, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v11

    if-eqz v11, :cond_6a

    :cond_69
    move-object v8, v10

    .line 102
    :cond_6a
    goto :goto_30

    .line 103
    :cond_6b
    invoke-static {p0}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->owner(Ljava/lang/Object;)Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;

    move-result-object v6

    .line 104
    const/4 v10, 0x1

    if-eqz v6, :cond_db

    if-eqz v8, :cond_db

    .line 105
    if-nez v9, :cond_d3

    .line 106
    const-string v9, "clone"

    invoke-static {v8, v9}, Lio/mesalabs/unica/camera/ApertureControl;->call(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v9

    .line 107
    if-eq v9, v8, :cond_cb

    .line 108
    invoke-static {v8, v11}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v12

    .line 109
    invoke-virtual {v12}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v12

    const-string v13, "QUICK_SETTING_INDICATOR_DIVIDER"

    invoke-virtual {v12, v13}, Ljava/lang/Class;->getField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v12

    invoke-virtual {v12, v7}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v12

    .line 110
    invoke-static {v9, v11, v12}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 111
    invoke-static {v9, v1, v7}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 112
    const-string v1, "c"

    const/16 v7, -0x554e

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v11

    invoke-static {v9, v1, v11}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 113
    const-string v1, "d"

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-static {v9, v1, v7}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 114
    const-string v1, "UN1CA_NATIVE_APERTURE_ITEM"

    invoke-static {v9, v2, v1}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 115
    const-string v1, "g"

    invoke-static {v3}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v7

    invoke-static {v9, v1, v7}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 116
    const-string v1, "h"

    invoke-static {v10}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v7

    invoke-static {v9, v1, v7}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 117
    const-string v1, "i"

    invoke-static {v3}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v7

    invoke-static {v9, v1, v7}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    goto :goto_d3

    .line 107
    :cond_cb
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v1, "Camera item clone failed"

    invoke-direct {p0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 119
    :cond_d3
    :goto_d3
    invoke-virtual {v5, v8}, Ljava/util/ArrayList;->indexOf(Ljava/lang/Object;)I

    move-result v1

    add-int/2addr v1, v10

    invoke-virtual {v5, v1, v9}, Ljava/util/ArrayList;->add(ILjava/lang/Object;)V

    .line 121
    :cond_db
    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v1

    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result v7

    if-ne v1, v7, :cond_e7

    move v1, v10

    goto :goto_e8

    :cond_e7
    move v1, v3

    .line 122
    :goto_e8
    if-eqz v1, :cond_100

    .line 123
    move v7, v3

    :goto_eb
    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v9

    if-ge v7, v9, :cond_100

    .line 124
    invoke-virtual {v5, v7}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v9

    invoke-interface {v4, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v11

    if-eq v9, v11, :cond_fd

    move v1, v3

    goto :goto_100

    .line 123
    :cond_fd
    add-int/lit8 v7, v7, 0x1

    goto :goto_eb

    .line 127
    :cond_100
    :goto_100
    if-eqz v1, :cond_103

    return v3

    .line 128
    :cond_103
    invoke-static {p0, v2, v5}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V

    .line 129
    if-eqz v6, :cond_10c

    if-eqz v8, :cond_10c

    move p0, v10

    goto :goto_10d

    :cond_10c
    move p0, v3

    :goto_10d
    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Native adapter aperture item="

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v2, " count="

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_131
    .catch Ljava/lang/Exception; {:try_start_38 .. :try_end_131} :catch_132

    .line 130
    return v10

    .line 131
    :catch_132
    move-exception p0

    .line 132
    const-string v1, "Native model insertion rejected"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 133
    return v3
.end method

.method public static repaint(Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;)V
    .registers 5

    .line 230
    new-instance v0, Ljava/util/ArrayList;

    sget-object v1, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    invoke-virtual {v1}, Ljava/util/WeakHashMap;->entrySet()Ljava/util/Set;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_f
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_5b

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/Map$Entry;

    .line 232
    :try_start_1b
    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;

    iget-object v2, v2, Lio/mesalabs/unica/camera/ApertureAdapterItems$Saved;->holder:Ljava/lang/ref/WeakReference;

    invoke-virtual {v2}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v2

    .line 233
    if-nez v2, :cond_33

    sget-object v2, Lio/mesalabs/unica/camera/ApertureAdapterItems;->customized:Ljava/util/WeakHashMap;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_f

    .line 234
    :cond_33
    const-string v3, "g"

    invoke-static {v2, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    .line 235
    invoke-static {v3}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->marker(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_40

    goto :goto_f

    .line 236
    :cond_40
    const-string v3, "c"

    invoke-static {v2, v3}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/widget/TextView;

    .line 237
    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/View;

    invoke-interface {p0, v2, v1}, Lio/mesalabs/unica/camera/ApertureAdapterItems$Controller;->paint(Landroid/widget/TextView;Landroid/view/View;)V
    :try_end_51
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_51} :catch_52

    .line 240
    goto :goto_5a

    .line 238
    :catch_52
    move-exception v1

    .line 239
    const-string v2, "UnicaAperture"

    const-string v3, "Native aperture paint"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 241
    :goto_5a
    goto :goto_f

    .line 242
    :cond_5b
    return-void
.end method

.method public static rotate(Ljava/lang/Object;I)Z
    .registers 9

    .line 217
    const/4 v0, 0x0

    :try_start_1
    const-string v1, "g"

    invoke-static {p0, v1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    invoke-static {v1}, Lio/mesalabs/unica/camera/ApertureAdapterItems;->marker(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_e

    return v0

    .line 218
    :cond_e
    const-string v1, "a"

    invoke-static {p0, v1}, Lio/mesalabs/unica/camera/ApertureControl;->field(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/view/View;

    .line 219
    const-string v1, "ve.b0"

    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object v2

    const/4 v3, 0x1

    invoke-static {v1, v3, v2}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v1

    .line 220
    const-string v2, "M1"

    const-class v4, Landroid/view/View;

    sget-object v5, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    const-class v6, Landroid/animation/AnimatorListenerAdapter;

    filled-new-array {v4, v5, v6}, [Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v1, v2, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    int-to-float p1, p1

    .line 221
    invoke-static {p1}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object p1

    const/4 v2, 0x0

    filled-new-array {p0, p1, v2}, [Ljava/lang/Object;

    move-result-object p0

    invoke-virtual {v1, v2, p0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_42
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_42} :catch_43

    .line 222
    return v3

    .line 223
    :catch_43
    move-exception p0

    .line 224
    const-string p1, "UnicaAperture"

    const-string v1, "Native item rotation"

    invoke-static {p1, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 225
    return v0
.end method

.method static set(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/Object;)V
    .registers 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 42
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    :goto_4
    if-eqz v0, :cond_18

    .line 44
    :try_start_6
    invoke-virtual {v0, p1}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v1

    .line 45
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 46
    invoke-virtual {v1, p0, p2}, Ljava/lang/reflect/Field;->set(Ljava/lang/Object;Ljava/lang/Object;)V
    :try_end_11
    .catch Ljava/lang/NoSuchFieldException; {:try_start_6 .. :try_end_11} :catch_12

    .line 47
    return-void

    .line 48
    :catch_12
    move-exception v1

    .line 42
    invoke-virtual {v0}, Ljava/lang/Class;->getSuperclass()Ljava/lang/Class;

    move-result-object v0

    goto :goto_4

    .line 51
    :cond_18
    new-instance p0, Ljava/lang/NoSuchFieldException;

    invoke-direct {p0, p1}, Ljava/lang/NoSuchFieldException;-><init>(Ljava/lang/String;)V

    throw p0
.end method
