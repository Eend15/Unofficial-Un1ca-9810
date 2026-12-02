.class public Lcom/samsung/android/settings/display/widget/ButtonPreference;
.super Landroidx/preference/Preference;
.source "ButtonPreference.java"


# instance fields
.field private mButton:Landroid/widget/Button;

.field private mButtonBackGroundRes:I

.field private mButtonContainer:Landroid/widget/LinearLayout;

.field private mButtonTextColor:I

.field private mContext:Landroid/content/Context;

.field private mOnClickListener:Landroid/view/View$OnClickListener;

.field private mTitle:Ljava/lang/String;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/samsung/android/settings/display/widget/ButtonPreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lcom/samsung/android/settings/display/widget/ButtonPreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, p3, v0}, Lcom/samsung/android/settings/display/widget/ButtonPreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;II)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;II)V
    .locals 1

    invoke-direct {p0, p1, p2, p3, p4}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;II)V

    iput-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mContext:Landroid/content/Context;

    invoke-direct {p0}, Lcom/samsung/android/settings/display/widget/ButtonPreference;->initButtonLayout()V

    sget-object p4, Lcom/android/settings/R$styleable;->SecButtonPreferenceStyle:[I

    const-string v0, "style/ColorRoundButtonStyle"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, p2, p4, p3, v0}, Landroid/content/Context;->obtainStyledAttributes(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;

    move-result-object p2

    const/4 p3, 0x0

    const-string p4, "drawable/sec_color_round_button_bg"

    invoke-static {p4}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result p4

    invoke-virtual {p2, p3, p4}, Landroid/content/res/TypedArray;->getResourceId(II)I

    move-result p3

    iput p3, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonBackGroundRes:I

    const-string p3, "color/sec_widget_round_button_text_color"

    invoke-static {p3}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result p3

    invoke-virtual {p1, p3}, Landroid/content/Context;->getColor(I)I

    move-result p1

    const/4 p3, 0x1

    invoke-virtual {p2, p3, p1}, Landroid/content/res/TypedArray;->getColor(II)I

    move-result p1

    iput p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonTextColor:I

    invoke-virtual {p2}, Landroid/content/res/TypedArray;->recycle()V

    const-string p1, "layout/sec_button_preference_layout"

    invoke-static {p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result p1

    invoke-virtual {p0, p1}, Landroidx/preference/Preference;->setLayoutResource(I)V

    return-void
.end method

.method private initButtonLayout()V
    .locals 1

    const/16 v0, 0xf

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->seslSetSubheaderRoundedBackground(I)V

    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setSelectable(Z)V

    return-void
.end method


# virtual methods
.method public getContainerView()Landroid/view/View;
    .locals 0

    iget-object p0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonContainer:Landroid/widget/LinearLayout;

    return-object p0
.end method

.method public onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V
    .locals 2

    invoke-super {p0, p1}, Landroidx/preference/Preference;->onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V

    iget-object v0, p1, Landroidx/recyclerview/widget/RecyclerView$ViewHolder;->itemView:Landroid/view/View;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/view/View;->setSoundEffectsEnabled(Z)V

    iput-boolean v1, p1, Landroidx/preference/PreferenceViewHolder;->mDividerAllowedAbove:Z

    iput-boolean v1, p1, Landroidx/preference/PreferenceViewHolder;->mDividerAllowedBelow:Z

    iget-object v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    if-nez v0, :cond_0

    const-string v0, "id/button_container"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/widget/LinearLayout;

    iput-object v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonContainer:Landroid/widget/LinearLayout;

    const-string v0, "id/button"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/Button;

    iput-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    iget-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    iget-object v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mOnClickListener:Landroid/view/View$OnClickListener;

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    iget-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    iget v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonBackGroundRes:I

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setBackgroundResource(I)V

    iget-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    iget v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonTextColor:I

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setTextColor(I)V

    :cond_0
    iget-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mTitle:Ljava/lang/String;

    invoke-static {p1}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result p1

    if-nez p1, :cond_1

    iget-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    iget-object p0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mTitle:Ljava/lang/String;

    invoke-virtual {p1, p0}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    :cond_1
    return-void
.end method

.method public setButtonBackGroundResource(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonBackGroundRes:I

    return-void
.end method

.method public setButtonClickListener(Landroid/view/View$OnClickListener;)V
    .locals 0

    iput-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mOnClickListener:Landroid/view/View$OnClickListener;

    return-void
.end method

.method public setButtonText(Ljava/lang/String;)V
    .locals 0

    iput-object p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mTitle:Ljava/lang/String;

    return-void
.end method

.method public setButtonTextColor(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButtonTextColor:I

    return-void
.end method

.method public setColorRoundButtonStyle()V
    .locals 3

    iget-object v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    iget-object v1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    const-string v2, "drawable/sec_color_round_button_bg"

    invoke-static {v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v0, v2}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    const-string v2, "color/sec_widget_round_button_text_color"

    invoke-static {v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v0, v2}, Landroid/content/Context;->getColor(I)I

    move-result v0

    invoke-virtual {v1, v0}, Landroid/widget/Button;->setTextColor(I)V

    :cond_0
    invoke-virtual {p0}, Landroidx/preference/Preference;->notifyChanged$1()V

    return-void
.end method

.method public setDefaultRoundButtonStyle()V
    .locals 3

    iget-object v0, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    iget-object v1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    const-string v2, "drawable/sec_round_button_bg"

    invoke-static {v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v0, v2}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    iget-object v1, p0, Lcom/samsung/android/settings/display/widget/ButtonPreference;->mButton:Landroid/widget/Button;

    const-string v2, "color/sec_widget_gray_round_button_text_color"

    invoke-static {v2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v0, v2}, Landroid/content/Context;->getColor(I)I

    move-result v0

    invoke-virtual {v1, v0}, Landroid/widget/Button;->setTextColor(I)V

    :cond_0
    invoke-virtual {p0}, Landroidx/preference/Preference;->notifyChanged$1()V

    return-void
.end method
