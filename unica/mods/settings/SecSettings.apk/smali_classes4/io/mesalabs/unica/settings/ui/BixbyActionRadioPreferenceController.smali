.class public Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;
.super Lcom/android/settings/core/BasePreferenceController;
.source "BixbyActionRadioPreferenceController.java"

# interfaces
.implements Landroidx/preference/Preference$OnPreferenceChangeListener;

.implements Lcom/samsung/android/settings/widget/SecRadioButtonPreference$OnClickListener;


# instance fields
.field public mScreen:Landroidx/preference/PreferenceScreen;


# direct methods
.method public constructor <init>(Landroid/content/Context;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/android/settings/core/BasePreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

# Action number from a key like "unica_bixby_action_5"
.method public static actionOf(Ljava/lang/String;)I
    .locals 1

    const/16 v0, 0x5f

    invoke-virtual {p0, v0}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v0

    add-int/lit8 v0, v0, 0x1

    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p0

    return p0
.end method

# Key prefix like "unica_bixby_action_", including the last underscore
.method public static prefixOf(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/16 v0, 0x5f

    invoke-virtual {p0, v0}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v0

    add-int/lit8 v0, v0, 0x1

    const/4 v1, 0x0

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

# True for the press-and-hold preferences
.method public static isLong(Ljava/lang/String;)Z
    .locals 1

    const-string v0, "long"

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    return p0
.end method

.method public static propOf(Z)Ljava/lang/String;
    .locals 0

    if-eqz p0, :press

    const-string p0, "persist.sys.unica.bixby_long_action"

    return-object p0

    :press
    const-string p0, "persist.sys.unica.bixby_action"

    return-object p0
.end method

# The saved action. Press defaults to Bixby (0), press and hold to nothing (8).
.method public static currentAction(Z)I
    .locals 3

    const/4 v1, 0x0

    if-eqz p0, :read

    const/16 v1, 0x8

    :read
    invoke-static {p0}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->propOf(Z)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0, v1}, Landroid/os/SemSystemProperties;->getInt(Ljava/lang/String;I)I

    move-result v0

    if-ltz v0, :reset

    const/16 v2, 0x9

    if-lt v0, v2, :ok

    :reset
    move v0, v1

    :ok
    return v0
.end method


# virtual methods
.method public displayPreference(Landroidx/preference/PreferenceScreen;)V
    .locals 3

    invoke-super {p0, p1}, Lcom/android/settings/core/BasePreferenceController;->displayPreference(Landroidx/preference/PreferenceScreen;)V

    iput-object p1, p0, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->mScreen:Landroidx/preference/PreferenceScreen;

    invoke-virtual {p0}, Lcom/android/settings/core/BasePreferenceController;->getPreferenceKey()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceGroup;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object v1

    instance-of v2, v1, Landroidx/preference/TwoStatePreference;

    if-eqz v2, :done

    check-cast v1, Landroidx/preference/TwoStatePreference;

    invoke-static {v0}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->isLong(Ljava/lang/String;)Z

    move-result v2

    invoke-static {v2}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->currentAction(Z)I

    move-result v2

    invoke-static {v0}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->actionOf(Ljava/lang/String;)I

    move-result v0

    if-ne v0, v2, :off

    const/4 v0, 0x1

    goto :set

    :off
    const/4 v0, 0x0

    :set
    invoke-virtual {v1, v0}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    invoke-virtual {v1, p0}, Landroidx/preference/Preference;->setOnPreferenceChangeListener(Landroidx/preference/Preference$OnPreferenceChangeListener;)V

    instance-of v2, v1, Lcom/samsung/android/settings/widget/SecRadioButtonPreference;

    if-eqz v2, :done

    check-cast v1, Lcom/samsung/android/settings/widget/SecRadioButtonPreference;

    iput-object p0, v1, Lcom/samsung/android/settings/widget/SecRadioButtonPreference;->mListener:Lcom/samsung/android/settings/widget/SecRadioButtonPreference$OnClickListener;

    :done
    return-void
.end method

.method public getAvailabilityStatus()I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic getBackgroundWorkerClass()Ljava/lang/Class;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getIntentFilter()Landroid/content/IntentFilter;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getLaunchIntent()Landroid/content/Intent;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getSliceHighlightMenuRes()I
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic getStatusText()Ljava/lang/String;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getValue()Lcom/samsung/android/settings/cube/ControlValue;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic hasAsyncUpdate()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic ignoreUserInteraction()V
    .locals 0

    return-void
.end method

.method public bridge synthetic isControllable()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic isPublicSlice()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic isSliceable()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic needUserInteraction(Ljava/lang/Object;)Lcom/samsung/android/settings/cube/Controllable$ControllableType;
    .locals 0

    sget-object p0, Lcom/samsung/android/settings/cube/Controllable$ControllableType;->NO_INTERACTION:Lcom/samsung/android/settings/cube/Controllable$ControllableType;

    return-object p0
.end method

.method public bridge synthetic runDefaultAction()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic setValue(Lcom/samsung/android/settings/cube/ControlValue;)Lcom/samsung/android/settings/cube/ControlResult;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic useDynamicSliceSummary()Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method
.method public getBackupKeys()Ljava/util/List;
    .locals 0

    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    return-object p0
.end method

.method public onPreferenceChange(Landroidx/preference/Preference;Ljava/lang/Object;)Z
    .locals 6

    # Tapping the selected option again must not clear it
    check-cast p2, Ljava/lang/Boolean;

    invoke-virtual {p2}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v0

    if-nez v0, :select

    const/4 v0, 0x0

    return v0

    :select
    invoke-virtual {p1}, Landroidx/preference/Preference;->getKey()Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->actionOf(Ljava/lang/String;)I

    move-result v0

    invoke-static {v5}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->isLong(Ljava/lang/String;)Z

    move-result v1

    invoke-static {v1}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->propOf(Z)Ljava/lang/String;

    move-result-object v1

    invoke-static {v0}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/os/SemSystemProperties;->set(Ljava/lang/String;Ljava/lang/String;)V

    invoke-static {v5}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->prefixOf(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    # Uncheck every other option on the page
    iget-object v1, p0, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->mScreen:Landroidx/preference/PreferenceScreen;

    if-eqz v1, :done

    const/4 v2, 0x0

    :loop
    const/16 v3, 0x9

    if-ge v2, v3, :done

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Landroidx/preference/PreferenceGroup;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object v3

    instance-of v4, v3, Landroidx/preference/TwoStatePreference;

    if-eqz v4, :skip

    check-cast v3, Landroidx/preference/TwoStatePreference;

    if-ne v2, v0, :uncheck

    const/4 v4, 0x1

    goto :apply

    :uncheck
    const/4 v4, 0x0

    :apply
    invoke-virtual {v3, v4}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    :skip
    add-int/lit8 v2, v2, 0x1

    goto :loop

    :done
    const/4 v0, 0x1

    return v0
.end method

.method public onRadioButtonClicked(Lcom/samsung/android/settings/widget/SecRadioButtonPreference;)V
    .locals 1

    sget-object v0, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    invoke-virtual {p0, p1, v0}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->onPreferenceChange(Landroidx/preference/Preference;Ljava/lang/Object;)Z

    return-void
.end method
