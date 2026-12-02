.class public Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;
.super Landroidx/preference/SecSwitchPreferenceScreen;
.source "NavigationBarHardPressSwitchPreference.java"

# interfaces
.implements Ljava/lang/Runnable;

# "Hard press Home button" entry of the Navigation bar page: the switch is backed by
# Settings.Global navigationbar_force_touch_enable, the body opens NavigationBarHardPressSetting.


# instance fields
.field private final mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

.field private mSyncing:Z


# direct methods
.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1

    invoke-direct {p0, p1, p2}, Landroidx/preference/SecSwitchPreferenceScreen;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    new-instance v0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-direct {v0, p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;-><init>(Ljava/lang/Runnable;)V

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    return-void
.end method


# virtual methods
.method public onAttached()V
    .locals 2

    invoke-super {p0}, Landroidx/preference/SecSwitchPreferenceScreen;->onAttached()V

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;->register(Landroid/content/Context;)V

    const/4 v0, 0x0

    invoke-static {v1, v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->blockSearch(Landroid/content/Context;Z)V

    invoke-virtual {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->run()V

    return-void
.end method

.method public onDetached()V
    .locals 2

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;->unregister(Landroid/content/Context;)V

    invoke-super {p0}, Landroidx/preference/SecSwitchPreferenceScreen;->onDetached()V

    return-void
.end method

.method public persistBoolean(Z)V
    .locals 2

    iget-boolean v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mSyncing:Z

    if-nez v0, :cond_0

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "navigationbar_force_touch_enable"

    invoke-static {v0, v1, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->putBoolean(Landroid/content/Context;Ljava/lang/String;Z)V

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->sync(Landroid/content/Context;)V

    :cond_0
    return-void
.end method

.method public run()V
    .locals 6

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->isEnabled(Landroid/content/Context;)Z

    move-result v1

    const/4 v2, 0x1

    iput-boolean v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mSyncing:Z

    invoke-virtual {p0, v1}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    const/4 v2, 0x0

    iput-boolean v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSwitchPreference;->mSyncing:Z

    if-eqz v1, :cond_0

    const-string v1, "string/navigationbar_pressure_sensitivity_level_summary"

    invoke-static {v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x2

    new-array v3, v3, [Ljava/lang/Object;

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->getLevel(Landroid/content/Context;)I

    move-result v4

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    aput-object v4, v3, v2

    const/4 v4, 0x5

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    const/4 v5, 0x1

    aput-object v4, v3, v5

    invoke-static {v1, v3}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    goto :goto_0

    :cond_0
    const-string v1, "string/navigationbar_pressure_sensitivity_description_off"

    invoke-static {v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v1

    :goto_0
    invoke-virtual {p0, v1}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    return-void
.end method
