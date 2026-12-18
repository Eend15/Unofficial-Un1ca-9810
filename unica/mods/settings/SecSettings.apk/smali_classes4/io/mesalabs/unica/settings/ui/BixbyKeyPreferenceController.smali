.class public Lio/mesalabs/unica/settings/ui/BixbyKeyPreferenceController;
.super Lcom/android/settings/core/BasePreferenceController;
.source "BixbyKeyPreferenceController.java"

# Entry in the extra settings that opens the Bixby button page and shows the chosen action.


# direct methods
.method public constructor <init>(Landroid/content/Context;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/android/settings/core/BasePreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method


# virtual methods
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

.method public getSummary()Ljava/lang/CharSequence;
    .locals 3

    const/16 v0, 0xd

    new-array v0, v0, [Ljava/lang/CharSequence;

    const-string v1, "Bixby"

    const/16 v2, 0x0

    aput-object v1, v0, v2

    const-string v1, "Google Gemini"

    const/16 v2, 0x1

    aput-object v1, v0, v2

    const-string v1, "Camera"

    const/16 v2, 0x2

    aput-object v1, v0, v2

    const-string v1, "Flashlight"

    const/16 v2, 0x3

    aput-object v1, v0, v2

    const-string v1, "Screenshot"

    const/16 v2, 0x4

    aput-object v1, v0, v2

    const-string v1, "Play or pause media"

    const/16 v2, 0x5

    aput-object v1, v0, v2

    const-string v1, "Sound mode"

    const/16 v2, 0x6

    aput-object v1, v0, v2

    const-string v1, "Notification panel"

    const/16 v2, 0x7

    aput-object v1, v0, v2

    const-string v1, "Quick settings"

    const/16 v2, 0x8

    aput-object v1, v0, v2

    const-string v1, "Turn screen off"

    const/16 v2, 0x9

    aput-object v1, v0, v2

    const-string v1, "Do not disturb"

    const/16 v2, 0xa

    aput-object v1, v0, v2

    const-string v1, "Recent apps"

    const/16 v2, 0xb

    aput-object v1, v0, v2

    const-string v1, "Do nothing"

    const/16 v2, 0xc

    aput-object v1, v0, v2

    invoke-static {}, Lio/mesalabs/unica/settings/ui/BixbyActionRadioPreferenceController;->currentAction()I

    move-result v1

    aget-object v0, v0, v1

    return-object v0
.end method
