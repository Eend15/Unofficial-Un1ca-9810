.class Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;
.super Ljava/lang/Object;
.source "NavigationBarPressureGaugePreference.java"

# interfaces
.implements Landroid/view/View$OnTouchListener;
.implements Landroid/view/View$OnKeyListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;


# direct methods
.method constructor <init>(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;)V
    .locals 0

    iput-object p1, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;->this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
# One UI 9 no longer exposes the touch IC force value on MotionEvent (semGetForcePressure),
# so the gauge is driven by the hard-press Home key the IC reports once the press crosses
# the selected pressure level (delivered to this window via requestSystemKeyEvent).
.method public onTouch(Landroid/view/View;Landroid/view/MotionEvent;)Z
    .locals 3

    invoke-virtual {p2}, Landroid/view/MotionEvent;->getActionMasked()I

    move-result v0

    const/4 v1, 0x1

    if-nez v0, :cond_0

    invoke-virtual {p1, v1}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {p1}, Landroid/view/View;->requestFocus()Z

    goto :goto_0

    :cond_0
    if-eq v0, v1, :cond_1

    const/4 v2, 0x3

    if-ne v0, v2, :cond_2

    :cond_1
    iget-object v2, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;->this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;

    const/4 p2, 0x0

    invoke-static {v2, p2}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->access$100(Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;I)V

    :cond_2
    :goto_0
    return v1
.end method

.method public onKey(Landroid/view/View;ILandroid/view/KeyEvent;)Z
    .locals 2

    const/4 p1, 0x3

    if-ne p2, p1, :cond_1

    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p1

    if-nez p1, :cond_0

    invoke-virtual {p3}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result p1

    if-nez p1, :cond_0

    const-string p1, "NavigationBarPressureGaugePreference"

    const-string p2, "onKey : hard press Home"

    invoke-static {p1, p2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    iget-object p0, p0, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference$1;->this$0:Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;

    invoke-virtual {p0}, Lcom/samsung/android/settings/navigationbar/NavigationBarPressureGaugePreference;->onHardPress()V

    :cond_0
    const/4 p0, 0x1

    return p0

    :cond_1
    const/4 p0, 0x0

    return p0
.end method
