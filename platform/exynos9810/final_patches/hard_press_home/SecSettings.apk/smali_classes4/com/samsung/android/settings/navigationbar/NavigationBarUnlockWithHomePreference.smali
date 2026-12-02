.class public Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;
.super Landroidx/preference/SecSwitchPreference;
.source "NavigationBarUnlockWithHomePreference.java"

# interfaces
.implements Ljava/lang/Runnable;

# "Unlock with Home button" entry of the Navigation bar page, backed by
# Settings.Global navigationbar_unlock_with_home_button; only usable while hard press is on.


# instance fields
.field private final mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

.field private mSyncing:Z


# direct methods
.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1

    invoke-direct {p0, p1, p2}, Landroidx/preference/SecSwitchPreference;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    new-instance v0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-direct {v0, p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;-><init>(Ljava/lang/Runnable;)V

    iput-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    return-void
.end method


# virtual methods
.method public onAttached()V
    .locals 2

    invoke-super {p0}, Landroidx/preference/SecSwitchPreference;->onAttached()V

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;->register(Landroid/content/Context;)V

    invoke-virtual {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->run()V

    return-void
.end method

.method public onDetached()V
    .locals 2

    iget-object v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mObserver:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressObserver;->unregister(Landroid/content/Context;)V

    invoke-super {p0}, Landroidx/preference/SecSwitchPreference;->onDetached()V

    return-void
.end method

.method public persistBoolean(Z)V
    .locals 2

    iget-boolean v0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mSyncing:Z

    if-nez v0, :cond_0

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "navigationbar_unlock_with_home_button"

    invoke-static {v0, v1, p1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->putBoolean(Landroid/content/Context;Ljava/lang/String;Z)V

    :cond_0
    return-void
.end method

.method public run()V
    .locals 3

    invoke-virtual {p0}, Landroidx/preference/Preference;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->isUnlockEnabled(Landroid/content/Context;)Z

    move-result v1

    const/4 v2, 0x1

    iput-boolean v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mSyncing:Z

    invoke-virtual {p0, v1}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    const/4 v2, 0x0

    iput-boolean v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarUnlockWithHomePreference;->mSyncing:Z

    invoke-static {v0}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->isEnabled(Landroid/content/Context;)Z

    move-result v1

    invoke-virtual {p0, v1}, Landroidx/preference/Preference;->setEnabled(Z)V

    if-eqz v1, :cond_0

    const-string v1, "string/navigationbar_unlock_with_home_btn_summary"

    goto :goto_0

    :cond_0
    const-string v1, "string/navigationbar_unlock_with_home_btn_disable_summary"

    :goto_0
    invoke-static {v1}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressUtils;->id(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    return-void
.end method
