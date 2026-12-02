.class public Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;
.super Landroidx/preference/Preference;
.source "NavigationBarPressureGaugePreference.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;,
        Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$onPressureButtonChangedListener;
    }
.end annotation


# static fields
.field private static final sPressureLevel:[F

.field private static final sScale:[F


# instance fields
.field private mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

.field private mContainerTopPadding:I

.field private mContext:Landroid/content/Context;

.field private mDescription:Landroid/widget/TextView;

.field private mHomePressureUserLevelObserver:Landroid/database/ContentObserver;

.field private mIsBlockVibrationOfSamePressureLevel:Z

.field private mMaxPressureLevel:I

.field private mOnTouchListener:Landroid/view/View$OnTouchListener;

.field private mPreferenceImageContainer:Landroid/widget/LinearLayout;

.field private mUserPressureLevel:I

.field private mVibrator:Landroid/os/Vibrator;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/4 v0, 0x6

    new-array v1, v0, [F

    fill-array-data v1, :array_0

    sput-object v1, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sScale:[F

    new-array v0, v0, [F

    fill-array-data v0, :array_1

    sput-object v0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sPressureLevel:[F

    return-void

    :array_0
    .array-data 4
        0x3e408312    # 0.188f
        0x3eb33333    # 0.35f
        0x3f03126f    # 0.512f
        0x3f2ccccd    # 0.675f
        0x3f5645a2    # 0.837f
        0x3f800000    # 1.0f
    .end array-data

    :array_1
    .array-data 4
        0x42f60000    # 123.0f
        0x43040000    # 132.0f
        0x431b0000    # 155.0f
        0x43260000    # 166.0f
        0x433a0000    # 186.0f
        0x461c4000    # 10000.0f
    .end array-data
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    invoke-direct {p0, p1}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;)V

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    new-instance v0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;

    invoke-direct {v0, p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;-><init>(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;)V

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mOnTouchListener:Landroid/view/View$OnTouchListener;

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCustomView()V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    const/4 p2, 0x0

    iput-object p2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    new-instance p2, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;

    invoke-direct {p2, p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;-><init>(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;)V

    iput-object p2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mOnTouchListener:Landroid/view/View$OnTouchListener;

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCustomView()V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;II)V
    .locals 0

    invoke-direct {p0, p1, p2, p3, p4}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;II)V

    const/4 p2, 0x0

    iput-object p2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    new-instance p2, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;

    invoke-direct {p2, p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;-><init>(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;)V

    iput-object p2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mOnTouchListener:Landroid/view/View$OnTouchListener;

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCustomView()V

    return-void
.end method

.method static synthetic access$000(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;F)I
    .locals 0

    invoke-direct {p0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->getCurrentPressureLevel(F)I

    move-result p0

    return p0
.end method

.method static synthetic access$100(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;I)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->updatePressureLevel(I)V

    return-void
.end method

.method private getCurrentPressureLevel(F)I
    .locals 3

    const/4 p0, 0x0

    move v0, p0

    :goto_0
    sget-object v1, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sPressureLevel:[F

    array-length v2, v1

    if-ge v0, v2, :cond_1

    aget v1, v1, v0

    cmpg-float v1, p1, v1

    if-gtz v1, :cond_0

    return v0

    :cond_0
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_1
    return p0
.end method

.method private getMaxPressureLevel()I
    .locals 2

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "navigationbar_pressure_user_level"

    const/4 v1, 0x3

    invoke-static {p0, v0, v1}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result p0

    if-gez p0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    :cond_0
    const/4 v0, 0x4

    if-le p0, v0, :cond_1

    sget-object p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sScale:[F

    array-length p0, p0

    add-int/lit8 p0, p0, -0x1

    :cond_1
    :goto_0
    return p0
.end method

.method private initButtonView()V
    .locals 2

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;->access$200(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;)Landroid/widget/ImageView;

    move-result-object v0

    iget-object v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mOnTouchListener:Landroid/view/View$OnTouchListener;

    invoke-virtual {v0, v1}, Landroid/widget/ImageView;->setOnTouchListener(Landroid/view/View$OnTouchListener;)V

    check-cast v1, Landroid/view/View$OnKeyListener;

    invoke-virtual {v0, v1}, Landroid/widget/ImageView;->setOnKeyListener(Landroid/view/View$OnKeyListener;)V

    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->updatePressureCircle(I)V

    invoke-virtual {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setMaxPressureLevel()V

    return-void
.end method

.method private initPreference(Landroidx/preference/PreferenceViewHolder;)V
    .locals 4

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mDescription:Landroid/widget/TextView;

    if-nez v0, :cond_0

    const-string v0, "id/description"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/TextView;

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mDescription:Landroid/widget/TextView;

    :cond_0
    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const/4 v1, 0x2

    const-string v2, "font_size"

    invoke-static {v0, v2, v1}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result v0

    const/4 v1, 0x4

    if-le v0, v1, :cond_1

    const/high16 v0, 0x3f800000    # 1.0f

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    const-string v2, "integer/navigationbar_pressure_test_description_size"

    invoke-static {v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v1, v2}, Landroid/content/res/Resources;->getInteger(I)I

    move-result v1

    int-to-float v1, v1

    iget-object v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mDescription:Landroid/widget/TextView;

    const/4 v3, 0x1

    mul-float/2addr v1, v0

    invoke-virtual {v2, v3, v1}, Landroid/widget/TextView;->setTextSize(IF)V

    :cond_1
    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mPreferenceImageContainer:Landroid/widget/LinearLayout;

    if-nez v0, :cond_2

    const-string v0, "id/pressure_test_image_container"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/LinearLayout;

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mPreferenceImageContainer:Landroid/widget/LinearLayout;

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mPreferenceImageContainer:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    check-cast v0, Landroid/widget/LinearLayout$LayoutParams;

    iget v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContainerTopPadding:I

    const/4 v2, 0x0

    invoke-virtual {v0, v2, v1, v2, v2}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    iget-object v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mPreferenceImageContainer:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    :cond_2
    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    if-nez v0, :cond_3

    new-instance v0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    invoke-direct {v0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;-><init>(Landroidx/preference/PreferenceViewHolder;)V

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    :cond_3
    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->initButtonView()V

    invoke-virtual {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->registerUserLevelChangeObserver()V

    iget-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    if-nez p1, :cond_4

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object p1

    const-string v0, "vibrator"

    invoke-virtual {p1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/os/Vibrator;

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    :cond_4
    return-void
.end method

.method private runVibratorIfNeed(I)V
    .locals 3

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "runVibrator() pressureLevel : "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, " / mIsBlockVibrationOfSamePressureLevel : "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-boolean v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mIsBlockVibrationOfSamePressureLevel:Z

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "NavigationBarPressureGaugePreference"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    iget v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mMaxPressureLevel:I

    if-ne v0, p1, :cond_2

    iget-boolean p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mIsBlockVibrationOfSamePressureLevel:Z

    if-eqz p1, :cond_0

    return-void

    :cond_0
    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mIsBlockVibrationOfSamePressureLevel:Z

    const-string p1, "runVibrator() run"

    invoke-static {v1, p1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    :try_start_0
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v0, 0x1a

    if-lt p1, v0, :cond_1

    const p1, 0xc376

    const/4 v0, -0x1

    sget-object v2, Landroid/os/VibrationEffect$SemMagnitudeType;->TYPE_FORCE:Landroid/os/VibrationEffect$SemMagnitudeType;

    invoke-static {p1, v0, v2}, Landroid/os/VibrationEffect;->semCreateHaptic(IILandroid/os/VibrationEffect$SemMagnitudeType;)Landroid/os/VibrationEffect;

    move-result-object p1

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mVibrator:Landroid/os/Vibrator;

    invoke-virtual {p0, p1}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "runVibrator() Exception : "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    :cond_1
    :goto_0
    return-void

    :cond_2
    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mIsBlockVibrationOfSamePressureLevel:Z

    return-void
.end method

.method private setCircleScale(Landroid/widget/ImageView;F)V
    .locals 0

    invoke-virtual {p1, p2}, Landroid/widget/ImageView;->setScaleX(F)V

    invoke-virtual {p1, p2}, Landroid/widget/ImageView;->setScaleY(F)V

    return-void
.end method

.method private setCustomView()V
    .locals 1

    const-string v0, "layout/sec_navigationbar_pressure_test_view"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setLayoutResource(I)V

    return-void
.end method

.method private updatePressureCircle(I)V
    .locals 2

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;->access$400(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;)Landroid/widget/ImageView;

    move-result-object v0

    sget-object v1, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sScale:[F

    aget v1, v1, p1

    invoke-direct {p0, v0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCircleScale(Landroid/widget/ImageView;F)V

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;->access$200(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;)Landroid/widget/ImageView;

    move-result-object v0

    sget-object v1, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sScale:[F

    aget p1, v1, p1

    invoke-direct {p0, v0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCircleScale(Landroid/widget/ImageView;F)V

    return-void
.end method

.method private updatePressureLevel(I)V
    .locals 2

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "updatePressureLevel : "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, " / mIsBlockVibrationOfSamePressureLevel : "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-boolean v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mIsBlockVibrationOfSamePressureLevel:Z

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "NavigationBarPressureGaugePreference"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mDescription:Landroid/widget/TextView;

    if-nez p1, :cond_0

    const/4 v1, 0x0

    goto :goto_0

    :cond_0
    const/4 v1, 0x4

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    iget v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mMaxPressureLevel:I

    if-ge v0, p1, :cond_1

    move p1, v0

    :cond_1
    invoke-direct {p0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->runVibratorIfNeed(I)V

    invoke-direct {p0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->updatePressureCircle(I)V

    return-void
.end method


# virtual methods
.method public getRealScreenHeight()I
    .locals 1

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    const-string v0, "window"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/view/WindowManager;

    invoke-interface {p0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object p0

    new-instance v0, Landroid/graphics/Point;

    invoke-direct {v0}, Landroid/graphics/Point;-><init>()V

    invoke-virtual {p0, v0}, Landroid/view/Display;->getRealSize(Landroid/graphics/Point;)V

    iget p0, v0, Landroid/graphics/Point;->y:I

    return p0
.end method

.method public onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V
    .locals 2

    invoke-super {p0, p1}, Landroidx/preference/Preference;->onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V

    iget-object v0, p1, Landroidx/recyclerview/widget/RecyclerView$ViewHolder;->itemView:Landroid/view/View;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/view/View;->setSoundEffectsEnabled(Z)V

    invoke-direct {p0, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->initPreference(Landroidx/preference/PreferenceViewHolder;)V

    return-void
.end method

.method public registerUserLevelChangeObserver()V
    .locals 3

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mHomePressureUserLevelObserver:Landroid/database/ContentObserver;

    if-nez v0, :cond_0

    new-instance v0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$2;

    new-instance v1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    invoke-direct {v0, p0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$2;-><init>(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;Landroid/os/Handler;)V

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mHomePressureUserLevelObserver:Landroid/database/ContentObserver;

    :cond_0
    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContext:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "navigationbar_pressure_user_level"

    invoke-static {v1}, Landroid/provider/Settings$Global;->getUriFor(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v1

    const/4 v2, 0x1

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mHomePressureUserLevelObserver:Landroid/database/ContentObserver;

    invoke-virtual {v0, v1, v2, p0}, Landroid/content/ContentResolver;->registerContentObserver(Landroid/net/Uri;ZLandroid/database/ContentObserver;)V

    return-void
.end method

.method public onHardPress()V
    .locals 1

    iget v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mMaxPressureLevel:I

    invoke-direct {p0, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->updatePressureLevel(I)V

    return-void
.end method

.method public setContainerTopPadding(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mContainerTopPadding:I

    return-void
.end method

.method public setMaxPressureLevel()V
    .locals 3

    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->getMaxPressureLevel()I

    move-result v0

    iput v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mMaxPressureLevel:I

    iget v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mUserPressureLevel:I

    iget v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mMaxPressureLevel:I

    if-le v1, v2, :cond_0

    invoke-direct {p0, v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->updatePressureLevel(I)V

    :cond_0
    iget-object v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->mButtonViewHolder:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;

    invoke-static {v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;->access$300(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$ButtonViewHolder;)Landroid/widget/ImageView;

    move-result-object v1

    sget-object v2, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->sScale:[F

    aget v0, v2, v0

    invoke-direct {p0, v1, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->setCircleScale(Landroid/widget/ImageView;F)V

    return-void
.end method
