.class Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting$5;
.super Landroid/content/BroadcastReceiver;
.source "NavigationBarHardPressSetting.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;


# direct methods
.method constructor <init>(Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;)V
    .locals 0

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting$5;->this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 1

    const-string p1, "NavigationBarHardPressSetting"

    const-string v0, "mScreenMirroringReceiver() onReceive"

    invoke-static {p1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting$5;->this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;

    invoke-static {p0, p2}, Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;->access$700(Lcom/samsung/android/settings/navigationbar/NavigationBarHardPressSetting;Landroid/content/Intent;)V

    return-void
.end method
