.class public Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;
.super Landroidx/preference/Preference;
.source "NavigationBarPressureSeekBarPreference.java"

# interfaces
.implements Landroidx/appcompat/widget/SeslSeekBar$OnSeekBarChangeListener;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference$onBindCompleteListener;
    }
.end annotation


# instance fields
.field private mContext:Landroid/content/Context;

.field private mMax:I

.field public mPressureSeekBar:Landroidx/appcompat/widget/SeslSeekBar;


# direct methods
.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1

    invoke-direct {p0, p1, p2}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mContext:Landroid/content/Context;

    const/4 v0, 0x4

    iput v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mMax:I

    const-string v0, "layout/sec_preference_seekbar_navigationbar_pressure"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setLayoutResource(I)V

    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Landroidx/preference/Preference;->setSelectable(Z)V

    return-void
.end method

.method private getNavigationBarPressureUserLevel()I
    .locals 0

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mContext:Landroid/content/Context;

    invoke-static {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->getLevel(Landroid/content/Context;)I

    move-result p0

    add-int/lit8 p0, p0, -0x1

    return p0
.end method


# virtual methods
.method public onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V
    .locals 2

    invoke-super {p0, p1}, Landroidx/preference/Preference;->onBindViewHolder(Landroidx/preference/PreferenceViewHolder;)V

    const-string v0, "id/pressure_seekbar"

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceViewHolder;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroidx/appcompat/widget/SeslSeekBar;

    if-nez v0, :cond_0

    return-void

    :cond_0
    iget-object v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mPressureSeekBar:Landroidx/appcompat/widget/SeslSeekBar;

    if-eq v0, v1, :cond_1

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mPressureSeekBar:Landroidx/appcompat/widget/SeslSeekBar;

    const/4 v1, 0x5

    invoke-virtual {v0, v1}, Landroidx/appcompat/widget/SeslSeekBar;->setMode(I)V

    iget v1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mMax:I

    invoke-virtual {v0, v1}, Landroidx/appcompat/widget/SeslSeekBar;->setMax(I)V

    invoke-virtual {v0, p0}, Landroidx/appcompat/widget/SeslSeekBar;->setOnSeekBarChangeListener(Landroidx/appcompat/widget/SeslSeekBar$OnSeekBarChangeListener;)V

    :cond_1
    invoke-direct {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->getNavigationBarPressureUserLevel()I

    move-result v1

    invoke-virtual {v0, v1}, Landroidx/appcompat/widget/SeslSeekBar;->setProgress(I)V

    return-void
.end method

.method public onProgressChanged(Landroidx/appcompat/widget/SeslSeekBar;IZ)V
    .locals 2

    if-eqz p3, :cond_0

    add-int/lit8 p2, p2, 0x1

    iget-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mContext:Landroid/content/Context;

    invoke-virtual {p1}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "navigationbar_pressure_user_level"

    invoke-static {v0, v1, p2}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    invoke-static {p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->sync(Landroid/content/Context;)V

    :cond_0
    return-void
.end method

.method public onStartTrackingTouch(Landroidx/appcompat/widget/SeslSeekBar;)V
    .locals 0

    return-void
.end method

.method public onStopTrackingTouch(Landroidx/appcompat/widget/SeslSeekBar;)V
    .locals 2

    invoke-virtual {p1}, Landroidx/appcompat/widget/SeslSeekBar;->getProgress()I

    move-result p0

    add-int/lit8 p0, p0, 0x1

    int-to-long p0, p0

    const/16 v0, 0x1d2e

    const/16 v1, 0x1d3d

    invoke-static {v0, v1, p0, p1}, Lcom/samsung/android/settings/logging/LoggingHelper;->insertEventLogging(IIJ)V

    return-void
.end method

.method public setMax(I)V
    .locals 0

    iput p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mMax:I

    return-void
.end method

.method public setProgress(I)V
    .locals 0

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureSeekBarPreference;->mPressureSeekBar:Landroidx/appcompat/widget/SeslSeekBar;

    if-eqz p0, :cond_0

    invoke-virtual {p0, p1}, Landroidx/appcompat/widget/SeslSeekBar;->setProgress(I)V

    :cond_0
    return-void
.end method
