.class public final Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;
.super Ljava/lang/Object;
.source "UnicaAodWallpaperPolicy.java"

# interfaces
.implements Ljava/lang/Runnable;


# The AOD shows the lock screen wallpaper (and its Infinity stars transition) only while
# the lock wallpaper is one of the five S9 Infinity videos. WallpaperManagerService posts
# this after it saves wallpaper settings or switches user.


# instance fields
.field private final mContext:Landroid/content/Context;


# direct methods
.method private constructor <init>(Landroid/content/Context;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;->mContext:Landroid/content/Context;

    return-void
.end method

.method public static schedule(Landroid/content/Context;)V
    .locals 4

    if-eqz p0, :cond_0

    invoke-static {}, Lcom/android/internal/os/BackgroundThread;->getHandler()Landroid/os/Handler;

    move-result-object v0

    new-instance v1, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;

    invoke-direct {v1, p0}, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;-><init>(Landroid/content/Context;)V

    const-wide/16 v2, 0x5dc

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_0
    return-void
.end method


# virtual methods
.method public run()V
    .locals 7

    :try_start_0
    iget-object v0, p0, Lcom/android/server/wallpaper/UnicaAodWallpaperPolicy;->mContext:Landroid/content/Context;

    invoke-static {v0}, Landroid/app/WallpaperManager;->getInstance(Landroid/content/Context;)Landroid/app/WallpaperManager;

    move-result-object v1

    invoke-static {}, Landroid/app/ActivityManager;->getCurrentUser()I

    move-result v2

    const/4 v3, 0x2

    invoke-virtual {v1, v3, v2}, Landroid/app/WallpaperManager;->getWallpaperIdForUser(II)I

    move-result v4

    const/4 v3, 0x6

    if-gez v4, :cond_lock

    const/4 v3, 0x5

    :cond_lock
    const/4 v5, 0x0

    invoke-virtual {v1, v3, v2}, Landroid/app/WallpaperManager;->semGetWallpaperComponent(II)Landroid/content/ComponentName;

    move-result-object v4

    if-eqz v4, :cond_set

    invoke-virtual {v4}, Landroid/content/ComponentName;->flattenToString()Ljava/lang/String;

    move-result-object v4

    const-string v6, "com.samsung.android.wallpaper.live/com.samsung.android.wallpaper.live.infinity.InfinityWallpaper"

    invoke-virtual {v6, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_set

    invoke-virtual {v1, v3, v2}, Landroid/app/WallpaperManager;->getWallpaperExtras(II)Landroid/os/Bundle;

    move-result-object v1

    if-eqz v1, :cond_set

    const-string v6, "serviceSettings"

    invoke-virtual {v1, v6}, Landroid/os/Bundle;->getBundle(Ljava/lang/String;)Landroid/os/Bundle;

    move-result-object v1

    if-eqz v1, :cond_set

    const-string v6, "filename"

    invoke-virtual {v1, v6}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_set

    const-string v6, "video_00[1-5]\\.mp4"

    invoke-virtual {v1, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    :cond_set
    invoke-virtual {v0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "aod_show_lockscreen_wallpaper"

    const/4 v3, -0x1

    invoke-static {v0, v1, v3, v2}, Landroid/provider/Settings$System;->getIntForUser(Landroid/content/ContentResolver;Ljava/lang/String;II)I

    move-result v3

    if-eq v3, v5, :cond_write

    invoke-static {v0, v1, v5, v2}, Landroid/provider/Settings$System;->putIntForUser(Landroid/content/ContentResolver;Ljava/lang/String;II)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :cond_write
    return-void

    :catch_0
    move-exception v0

    const-string v1, "UnicaAodWallpaper"

    const-string v2, "AOD wallpaper policy update failed"

    invoke-static {v1, v2, v0}, Landroid/util/Slog;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return-void
.end method
