#!/usr/bin/env python3
"""Add QHD (2560x1440) video sizes to the One UI 9 SamsungCamera video size picker.

Back camera: QHD 60 fps and QHD 30 fps. Front camera: QHD 30 fps.
Exynos9810 records 2560x1440 at 30 and 60 fps, and camera-feature.xml enables the
matching feature maps, but the S24 FE camera app has no QHD menu items. This adds
them next to the UHD items. Idempotent; takes the apktool decoded APK dir.
"""
import os
import sys

ROOT = sys.argv[1]

# name, enum ordinal, setting index, (label, toast) string ids
BACK_60 = "BACK_CAMCORDER_RESOLUTION_QHD_60"
BACK_30 = "BACK_CAMCORDER_RESOLUTION_QHD_30"
FRONT_30 = "FRONT_CAMCORDER_RESOLUTION_QHD_30"
NEW = [BACK_60, BACK_30, FRONT_30]
FIRST_ORDINAL = 0x282  # COMMAND_ID_UNKNOWN is 0x281, the last donor entry
LABEL = {
    BACK_60: ("0x7f13099c", "0x7f1308e9"),   # video_resolution_qhd_60fps, toast_..._qhd_60fps
    BACK_30: ("0x7f13099b", "0x7f1308e8"),   # video_resolution_qhd_30fps, toast_..._qhd_30fps
    FRONT_30: ("0x7f13099b", "0x7f1308e8"),
}
# BACK/FRONT_CAMCORDER_RESOLUTION setting index; must match the ve/e0 map below
INDEX = {BACK_60: 0xb, BACK_30: 0xc, FRONT_30: 0xc}
MARK = "    # UN1CA QHD video sizes\n"


def find(rel):
    for d in sorted(os.listdir(ROOT)):
        if d.startswith("smali"):
            p = os.path.join(ROOT, d, rel)
            if os.path.exists(p):
                return p
    sys.exit(f"missing {rel}")


def load(rel):
    p = find(rel)
    with open(p) as f:
        return p, f.read()


def save(p, s):
    with open(p, "w") as f:
        f.write(s)


def after_next(s, anchor, needle, text):
    """Insert text after the first line containing needle that follows the unique anchor."""
    assert s.count(anchor) == 1, (anchor, s.count(anchor))
    j = s.find(needle, s.find(anchor))
    assert j >= 0, needle
    j = s.find("\n", j) + 1
    return s[:j] + text + s[j:]


def before_clinit_return(s, text):
    i = s.find(".method static constructor <clinit>()V")
    j = s.find("    return-void\n", i)
    assert i >= 0 and j > i
    return s[:j] + text + s[j:]


# 1. j9/m0: new enum constants
p, s = load("j9/m0.smali")
if NEW[0] not in s:
    fld = ".field public static final enum BACK_CAMCORDER_RESOLUTION_UHD_60:Lj9/m0;\n"
    assert s.count(fld) == 1
    s = s.replace(fld, fld + "".join(f"\n.field public static final enum {n}:Lj9/m0;\n" for n in NEW))
    call = "    invoke-static {}, Lj9/m0;->a()[Lj9/m0;\n"
    assert s.count(call) == 1
    init = "".join(f"    new-instance v0, Lj9/m0;\n\n    const-string v1, \"{n}\"\n\n"
                   f"    const/16 v2, {hex(FIRST_ORDINAL + k)}\n\n"
                   "    invoke-direct {v0, v1, v2}, Lj9/m0;-><init>(Ljava/lang/String;I)V\n\n"
                   f"    sput-object v0, Lj9/m0;->{n}:Lj9/m0;\n\n" for k, n in enumerate(NEW))
    s = s.replace(call, init + call)
    size = f"    const/16 v0, {hex(FIRST_ORDINAL)}\n\n    new-array v0, v0, [Lj9/m0;\n"
    assert s.count(size) == 1
    s = s.replace(size, size.replace(hex(FIRST_ORDINAL), hex(FIRST_ORDINAL + len(NEW))))
    tail = (f"    sget-object v1, Lj9/m0;->COMMAND_ID_UNKNOWN:Lj9/m0;\n\n    const/16 v2, {hex(FIRST_ORDINAL - 1)}\n\n"
            "    aput-object v1, v0, v2\n")
    assert s.count(tail) == 1
    s = s.replace(tail, tail + "".join(
        f"\n    sget-object v1, Lj9/m0;->{n}:Lj9/m0;\n\n    const/16 v2, {hex(FIRST_ORDINAL + k)}\n\n"
        "    aput-object v1, v0, v2\n" for k, n in enumerate(NEW)))
    save(p, s)

# 2. ac/h: id -> name map
p, s = load("ac/h.smali")
if NEW[0] not in s:
    add = "".join(f"\n    sget-object v1, Lj9/m0;->{n}:Lj9/m0;\n\n    const-string v2, \"{n}\"\n\n"
                  "    invoke-virtual {v0, v1, v2}, Ljava/util/EnumMap;->put(Ljava/lang/Enum;Ljava/lang/Object;)Ljava/lang/Object;\n"
                  for n in NEW)
    s = after_next(s, 'const-string v2, "BACK_CAMCORDER_RESOLUTION_UHD_24"\n', "Ljava/util/EnumMap;->put(", add)
    save(p, s)

# 3. ac/n: menu label and toast, built like the UHD entries of the same camera
p, s = load("ac/n.smali")
if NEW[0] not in s:
    def item(n):
        return (f"\n    sget-object v1, Lj9/m0;->{n}:Lj9/m0;\n\n    new-instance v3, Lac/l;\n\n"
                f"    const v6, {LABEL[n][0]}\n\n    const v7, {LABEL[n][1]}\n\n"
                "    invoke-direct/range {v3 .. v11}, Lac/l;-><init>(IIIIIZLac/m;Lac/k;)V\n\n"
                "    invoke-virtual {v0, v1, v3}, Ljava/util/EnumMap;->put(Ljava/lang/Enum;Ljava/lang/Object;)Ljava/lang/Object;\n")
    s = after_next(s, "    sget-object v1, Lj9/m0;->BACK_CAMCORDER_RESOLUTION_UHD_24:Lj9/m0;\n",
                   "Ljava/util/EnumMap;->put(", item(BACK_60) + item(BACK_30))
    s = after_next(s, "    sget-object v1, Lj9/m0;->FRONT_CAMCORDER_RESOLUTION_UHD_24:Lj9/m0;\n",
                   "Ljava/util/EnumMap;->put(", item(FRONT_30))
    save(p, s)

# 4. b8/t: menu lists (after UHD 24) and menu <-> setting index links, added by a
#    helper run at the end of the static initializer
p, s = load("b8/t.smali")
if NEW[0] not in s:
    def list_add(menu, items):
        out = (f"    sget-object v1, Lj9/m0;->{menu}:Lj9/m0;\n\n"
               "    invoke-virtual {v0, v1}, Ljava/util/EnumMap;->get(Ljava/lang/Object;)Ljava/lang/Object;\n\n"
               "    move-result-object v1\n\n    check-cast v1, Ljava/util/ArrayList;\n\n"
               f"    if-eqz v1, :skip_{menu.lower()}\n\n")
        for k, (idx, n) in enumerate(items):
            lbl = f":fit_{menu.lower()}_{k}"
            # clamp the insert position to the list size
            out += (f"    const/4 v2, {hex(idx)}\n\n"
                    "    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I\n\n    move-result v3\n\n"
                    f"    if-le v2, v3, {lbl}\n\n    move v2, v3\n\n    {lbl}\n"
                    f"    sget-object v3, Lj9/m0;->{n}:Lj9/m0;\n\n"
                    "    invoke-virtual {v1, v2, v3}, Ljava/util/ArrayList;->add(ILjava/lang/Object;)V\n\n")
        return out + f"    :skip_{menu.lower()}\n"

    def link(n, setting):
        return (f"    sget-object v1, Lj9/m0;->{n}:Lj9/m0;\n\n    sget-object v2, Lj9/h0;->{setting}:Lj9/h0;\n\n"
                f"    const/16 v3, {hex(INDEX[n])}\n\n"
                "    invoke-static {v1, v2, v3}, Lb8/t;->a(Lj9/m0;Lj9/h0;I)V\n\n")

    helper = ("\n.method private static unicaAddQhd()V\n    .locals 4\n\n"
              "    sget-object v0, Lb8/t;->c:Ljava/util/EnumMap;\n\n"
              + list_add("BACK_CAMCORDER_RESOLUTION_MENU", [(6, BACK_60), (7, BACK_30)]) + "\n"
              + list_add("FRONT_CAMCORDER_RESOLUTION_MENU", [(6, FRONT_30)]) + "\n"
              + link(BACK_60, "BACK_CAMCORDER_RESOLUTION") + link(BACK_30, "BACK_CAMCORDER_RESOLUTION")
              + link(FRONT_30, "FRONT_CAMCORDER_RESOLUTION")
              + "    return-void\n.end method\n")
    s = before_clinit_return(s, MARK + "    invoke-static {}, Lb8/t;->unicaAddQhd()V\n\n")
    s = s.rstrip("\n") + "\n" + helper
    save(p, s)

# 5. b8/q: command factory, the generic set-resolution command used by the UHD items
p, s = load("b8/q.smali")
if NEW[0] not in s:
    add = "".join(f"\n    sget-object v0, Lj9/m0;->{n}:Lj9/m0;\n\n    new-instance v1, Lb8/e;\n\n"
                  "    const/16 v2, 0x16\n\n    invoke-direct {v1, v2}, Lb8/e;-><init>(I)V\n\n"
                  "    invoke-virtual {p0, v0, v1}, Ljava/util/EnumMap;->put(Ljava/lang/Enum;Ljava/lang/Object;)Ljava/lang/Object;\n"
                  for n in NEW)
    s = after_next(s, "    sget-object v0, Lj9/m0;->BACK_CAMCORDER_RESOLUTION_UHD_24:Lj9/m0;\n",
                   "Ljava/util/EnumMap;->put(", add)
    save(p, s)

# 6. e9/r: video size grid entry -> (front, back) menu ids
p, s = load("e9/r.smali")
if NEW[0] not in s:
    pairs = [("RATIO_16X9_QHD_60FPS", "COMMAND_ID_UNKNOWN", BACK_60),
             ("RATIO_16X9_QHD_30FPS", FRONT_30, BACK_30)]
    add = "".join(f"\n    sget-object v9, Le9/q;->{ratio}:Le9/q;\n\n    new-instance v10, Landroid/util/Pair;\n\n"
                  f"    sget-object v11, Lj9/m0;->{front}:Lj9/m0;\n\n    sget-object v12, Lj9/m0;->{back}:Lj9/m0;\n\n"
                  "    invoke-direct {v10, v11, v12}, Landroid/util/Pair;-><init>(Ljava/lang/Object;Ljava/lang/Object;)V\n\n"
                  "    invoke-virtual {v5, v9, v10}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;\n"
                  for ratio, front, back in pairs)
    s = after_next(s, "    sget-object v11, Lj9/m0;->BACK_CAMCORDER_RESOLUTION_UHD_24:Lj9/m0;\n",
                   "Ljava/util/HashMap;->put(", add)
    save(p, s)

# 7. ve/e0: resolution mId -> setting index; the video size lists drop ids missing here.
#    Keys are Lj9/e2 mId: RESOLUTION_2560X1440_60FPS 0x144, RESOLUTION_2560X1440 0x15.
p, s = load("ve/e0.smali")
if MARK not in s:
    add = MARK
    for rid, val in (("0x144", INDEX[BACK_60]), ("0x15", INDEX[BACK_30])):
        add += ("    sget-object v0, Lve/e0;->i:Ljava/util/HashMap;\n\n"
                f"    const/16 v1, {rid}\n\n"
                "    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;\n\n    move-result-object v1\n\n"
                f"    const/16 v2, {hex(val)}\n\n"
                "    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;\n\n    move-result-object v2\n\n"
                "    invoke-virtual {v0, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;\n\n")
    s = before_clinit_return(s, add)
    save(p, s)

print("QHD video sizes added")
