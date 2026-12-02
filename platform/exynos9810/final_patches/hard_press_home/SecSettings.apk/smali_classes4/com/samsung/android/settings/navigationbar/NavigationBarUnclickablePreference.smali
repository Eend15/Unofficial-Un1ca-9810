.class public Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;
.super Lcom/samsung/android/settings/widget/SecUnclickablePreference;
.source "NavigationBarUnclickablePreference.java"


# instance fields
.field private mMaxFontSizeIndex:I

.field private mTextSize:I


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V
    .locals 0

    invoke-direct {p0, p1, p2, p3}, Lcom/samsung/android/settings/widget/SecUnclickablePreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    const/4 p1, 0x0

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mMaxFontSizeIndex:I

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mTextSize:I

    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->init()V

    return-void
.end method

.method private init()V
    .locals 1

    const-string v0, "layout/sec_widget_preference_unclickable"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setLayoutResource(I)V

    return-void
.end method


# virtual methods
.method public onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V
    .locals 3

    invoke-super {p0, p1}, Lcom/samsung/android/settings/widget/SecUnclickablePreference;->onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V

    const-string v0, "id/title"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/TextView;

    invoke-virtual {p0}, Landroidx/preference/Preference;->getTitle()Ljava/lang/CharSequence;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setVisibility(I)V

    iget v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mTextSize:I

    if-eqz v0, :cond_0

    int-to-float v0, v0

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setTextSize(F)V

    :cond_0
    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const/4 v1, 0x2

    const-string v2, "font_size"

    invoke-static {v0, v2, v1}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result v0

    iget v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mMaxFontSizeIndex:I

    if-le v0, v1, :cond_1

    const/high16 v0, 0x3f800000    # 1.0f

    iget p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mTextSize:I

    int-to-float p0, p0

    const/4 v1, 0x1

    mul-float/2addr p0, v0

    invoke-virtual {p1, v1, p0}, Landroid/widget/TextView;->setTextSize(IF)V

    :cond_1
    return-void
.end method

.method public setMaxTitleFontSizeIndex(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mMaxFontSizeIndex:I

    return-void
.end method

.method public setTextSize(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnclickablePreference;->mTextSize:I

    return-void
.end method
