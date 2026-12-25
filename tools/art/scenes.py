"""はじまりの1枚と、4つの結末の絵(480x270)、題名の文字、アイコン。"""
import os
import random

import numpy as np
from PIL import Image, ImageFont

import cat as neko
from px import INK, ROOT, Px, mix
from world import cloud, conifer, tree

SKIN, SKIN_D = "#f6cfa4", "#dca67c"


def _face(p, x, y, r, mood, look=1):
    if mood == "smile":
        for ex in (x - 3 * look - 2, x + 4 * look - 1):
            p.line([(ex, y + 1), (ex + 1, y), (ex + 2, y), (ex + 3, y + 1)], INK)
    elif mood == "sad":
        for ex in (x - 3 * look - 1, x + 4 * look):
            p.rect(ex, y, 2, 2, INK)
            p.dot(ex, y + 3, "#8fd8f0")
            p.dot(ex, y + 4, "#8fd8f0")
    else:
        for ex in (x - 3 * look - 1, x + 4 * look):
            p.rect(ex, y - 1, 2, 3, INK)
    p.dot(x - 6 * look, y + 4, "#f08a8a")
    p.dot(x + 7 * look, y + 4, "#f08a8a")
    if mood == "sad":
        p.line([(x, y + 7), (x + 1, y + 6), (x + 2, y + 7)], "#a03030")
    else:
        p.line([(x - 1, y + 5), (x + 1, y + 6), (x + 3, y + 5)], "#a03030")


def girl(arms, mood="smile"):
    p = Px(64, 84)
    p.rect(25, 64, 5, 16, SKIN)
    p.rect(35, 64, 5, 16, SKIN)
    p.rect(23, 78, 8, 4, "#d8343c")
    p.rect(34, 78, 8, 4, "#d8343c")
    p.poly([(24, 38), (41, 38), (47, 67), (18, 67)], "#f2c14a")
    p.rect(19, 62, 28, 3, "#fff1d8")
    p.oval(32, 24, 15, 14, "#5b3a2e")
    p.oval(15, 28, 5, 9, "#5b3a2e")
    p.oval(49, 28, 5, 9, "#5b3a2e")
    p.oval(32, 27, 11, 10, SKIN)
    p.poly([(20, 25), (22, 14), (42, 14), (44, 25), (36, 19), (30, 20)], "#5b3a2e")
    for a in arms:
        p.limb([(a[0]), a[1], a[2]], "#f2c14a", 2.5)
        p.rect(a[2][0] - 2, a[2][1] - 2, 5, 5, SKIN)
    p.shade()
    p.rect(13, 20, 5, 3, "#d8343c")
    p.rect(46, 20, 5, 3, "#d8343c")
    _face(p, 32, 27, 10, mood)
    return p.outline()


def granny(arms, mood="smile", sit=False):
    p = Px(72, 84)
    if sit:
        p.oval(36, 72, 26, 11, "#7a6a9c")
        p.poly([(22, 42), (50, 42), (56, 74), (16, 74)], "#8a7ab0")
    else:
        p.poly([(24, 40), (48, 40), (52, 80), (20, 80)], "#8a7ab0")
        p.rect(24, 79, 24, 3, "#f3ead8")
    p.poly([(28, 48), (44, 48), (46, 72), (26, 72)], "#f3ead8")
    p.oval(36, 13, 7, 6, "#e8e6ea")
    p.oval(36, 26, 14, 13, "#e8e6ea")
    p.oval(36, 29, 11, 10, SKIN)
    p.poly([(25, 26), (28, 17), (44, 17), (47, 26), (36, 20)], "#e8e6ea")
    for a in arms:
        p.limb([a[0], a[1], a[2]], "#9c8cc0", 3)
        p.rect(a[2][0] - 2, a[2][1] - 2, 5, 5, SKIN)
    p.shade()
    _face(p, 36, 29, 10, mood)
    for x in (30, 40):
        p.d.ellipse((x - 1, 26, x + 6, 33), outline=(120, 90, 70, 255))
    return p.outline()


def curled(hurt=False):
    """丸くなって眠る猫"""
    p = Px(56, 34)
    p.oval(28, 20, 22, 11, neko.FUR)
    p.oval(28, 24, 16, 6, neko.CREAM)
    for x in (20, 27, 34):
        p.line([(x, 9), (x - 1, 14)], neko.STRIPE, 2)
    p.limb([(48, 18), (46, 28), (30, 30), (18, 29)], neko.FUR_D, 2)
    p.oval(14, 17, 9, 8, neko.FUR)
    p.poly([(6, 13), (6, 4), (12, 9)], neko.FUR)
    p.poly([(15, 9), (21, 4), (21, 13)], neko.FUR)
    p.oval(11, 21, 5, 3.4, neko.CREAM)
    p.limb([(16, 25), (24, 24)], neko.SCARF, 1.5)
    p.shade()
    p.line([(8, 17), (11, 17)], INK)
    p.line([(15, 17), (18, 17)], INK)
    p.dot(10, 20, neko.PINK)
    if hurt:
        p.rect(28, 12, 9, 4, "#fff6df")
        p.rect(31, 10, 3, 8, "#fff6df")
    return p.outline()


def big_letter(crumpled=False):
    p = Px(26, 20)
    p.rect(2, 3, 21, 14, "#fffdf2")
    p.line([(2, 3), (12, 11), (22, 3)], "#c4b89c")
    p.rect(10, 8, 5, 5, neko.SCARF)
    if crumpled:
        for a, b in (((4, 6), (9, 15)), ((9, 15), (16, 12)), ((17, 6), (20, 14)), ((3, 13), (7, 11))):
            p.line([a, b], "#b3a68a")
        p.poly([(20, 14), (23, 17), (18, 17)], (0, 0, 0, 0))
    return p.outline()


def room(wall, floor, night):
    p = Px(480, 270, wall)
    for x in range(0, 480, 60):
        p.rect(x, 0, 4, 180, mix(wall, "#5a3a28", .45))
    p.rect(0, 20, 480, 5, mix(wall, "#5a3a28", .5))
    p.rect(0, 176, 480, 6, mix(wall, "#5a3a28", .6))
    p.rect(0, 182, 480, 88, floor)
    for y in (204, 232):
        p.rect(0, y, 480, 2, mix(floor, "#5a4a28", .4))
    for x in range(-40, 480, 120):
        p.line([(x + 60, 182), (x, 270)], mix(floor, "#5a4a28", .4), 2)
    p.rect(300, 40, 116, 96, "#6e4c34")  # 窓
    p.grad(0, 1, [wall, wall])
    g = Px(104, 84)
    g.grad(0, 84, ["#141b44", "#26305f", "#3a4676"] if night else ["#8fd0ec", "#c8ecf4", "#f6f3dc"])
    if night:
        r = random.Random(1)
        g.specks(0, 0, 104, 60, "#ffffff", 26, r)
        g.oval(74, 24, 11, 11, "#fff6d0")
    p.paste(g, 306, 46)
    p.rect(356, 46, 4, 84, "#6e4c34")
    p.rect(306, 86, 104, 3, "#6e4c34")
    p.rect(292, 134, 132, 6, "#8a6444")
    return p


def glow(p, cx, cy, r, c, a=.28):
    arr = np.array(p.im).astype(float)
    yy, xx = np.mgrid[0:p.h, 0:p.w]
    d = np.hypot(xx - cx, yy - cy) / r
    v = (np.floor(np.clip(1.1 - d, 0, 1) * 5) / 5 * a)[..., None]
    col = np.array(c, float)
    arr[..., :3] += (col - arr[..., :3]) * v
    p._put(np.clip(arr, 0, 255))


def dark(p, c, t):
    p.tint(c, t)


def prologue():
    p = room("#f0dcb8", "#d8b478", False)
    p.rect(40, 96, 90, 80, "#a8743c")  # 本だな
    r = random.Random(4)
    for y in (102, 128, 154):
        p.rect(45, y, 80, 20, "#6e4c34")
        x = 47
        while x < 118:
            w = r.randrange(4, 8)
            p.rect(x, y + r.randrange(2, 6), w, 20, r.choice(["#d8605a", "#5a90b8", "#e0b04a", "#6a9a6a", "#efe4cc"]))
            x += w + 1
    p.oval(250, 240, 120, 18, "#c8746a")
    p.oval(250, 238, 104, 14, "#e0948a")
    p.paste(girl([((24, 44), (18, 52), (14, 56)), ((41, 44), (54, 50), (60, 54))]), 180, 156)
    c = neko.frames(False)[0]
    p.paste(c.im.resize((80, 64), 0), 248, 178, flip=True)
    p.paste(big_letter(), 232, 196)
    return p


def end1():
    """朝。女の子が会いに来る"""
    p = Px(480, 270)
    p.grad(0, 200, ["#8fd0f0", "#c4e8f4", "#fdf0d0", "#ffe0c0"])
    for i, (x, y, w) in enumerate(((10, 20, 120), (330, 12, 110), (200, 44, 70))):
        p.paste(cloud(w, "#ffffff", "#f4dcd0", i), x, y)
    p.oval(120, 250, 260, 70, "#a4cc84")
    p.oval(420, 256, 240, 76, "#94c078")
    p.rect(0, 214, 480, 56, "#8cc65e")
    p.rect(0, 214, 480, 2, "#c8ea8c")
    p.poly([(190, 270), (260, 270), (300, 216), (286, 216)], "#e8d0a0")
    h = Image.open(os.path.join(ROOT, "sprites/goal_house.png"))
    p.paste(h, 270, 106)
    for x, y, s in ((-24, 78, 120), (424, 96, 100)):
        p.paste(tree(s, "#f4b0c4", "#7a5840", s), x, y)
    p.paste(granny([((26, 48), (16, 54), (8, 50)), ((47, 48), (56, 54), (62, 50))]), 224, 146)
    p.paste(girl([((24, 44), (14, 40), (8, 34)), ((41, 44), (52, 42), (60, 38))]), 156, 148)
    c = neko.frames(False)[0]
    p.paste(c.im.resize((80, 64), 0), 80, 176)
    p.paste(big_letter(), 288, 184)
    r = random.Random(9)
    for _ in range(90):
        x, y = r.randrange(480), r.randrange(250)
        p.rect(x, y, 2, 2, r.choice(["#ffd0dc", "#ffffff", "#f8a8c0"]))
    return p


def end2():
    p = room("#d8b48c", "#c8a868", True)
    p.oval(230, 236, 130, 22, "#b85a50")
    p.rect(182, 196, 96, 8, "#8a5c3a")
    p.rect(190, 204, 8, 26, "#6e4630")
    p.rect(262, 204, 8, 26, "#6e4630")
    p.rect(232, 0, 2, 60, INK)
    p.poly([(208, 74), (222, 58), (246, 58), (260, 74)], "#e8c870")
    p.oval(234, 76, 8, 5, "#fffbe0")
    p.rect(200, 184, 12, 12, "#f4f4f6")
    p.rect(203, 176, 1, 6, "#ffffff")
    p.rect(208, 174, 1, 7, "#ffffff")
    p.paste(granny([((26, 48), (18, 58), (24, 62)), ((47, 48), (52, 58), (42, 62))], sit=True), 100, 158)
    p.paste(big_letter(), 128, 214)
    glow(p, 234, 90, 260, (255, 226, 150), .3)
    c = neko.frames(False)[3]
    p.paste(c.im.resize((80, 64), 0), 290, 184, flip=True)
    b = Px(40, 18)
    b.oval(19, 7, 17, 5, "#ffffff")
    b.poly([(3, 8), (36, 8), (30, 16), (9, 16)], "#6fa8dc")
    p.paste(b.shade().outline(), 256, 236)
    return p


def end3():
    p = room("#b49a8c", "#b09868", True)
    dark(p, "#2a2850", .3)
    p.rect(150, 200, 130, 8, "#8a5c3a")
    p.rect(160, 208, 8, 30, "#6e4630")
    p.rect(262, 208, 8, 30, "#6e4630")
    p.rect(258, 172, 4, 28, "#5b5563")
    p.poly([(244, 172), (252, 158), (270, 158), (278, 172)], "#e0a85a")
    p.paste(granny([((26, 48), (22, 56), (40, 60)), ((47, 48), (56, 56), (58, 60))], sit=True), 124, 150)
    p.rect(150, 200, 130, 8, "#8a5c3a")
    p.paste(big_letter(True), 180, 184)
    glow(p, 236, 186, 170, (255, 214, 130), .42)
    p.oval(350, 246, 44, 12, "#c8605a")
    p.oval(350, 243, 42, 10, "#e0847a")
    p.paste(curled(), 322, 214)
    return p


def end4():
    """夜の玄関。倒れこんだ猫を、おばあさんが抱き上げようとする"""
    p = Px(480, 270)
    p.grad(0, 220, ["#0d1230", "#161d47", "#24305f", "#3a4676"])
    r = random.Random(3)
    p.specks(0, 0, 480, 150, "#c8d0f4", 90, r)
    p.oval(70, 50, 18, 18, "#fff6d0")
    for x, s in ((10, 120), (60, 90), (420, 130)):
        p.paste(conifer(s, "#1f2c56"), x, 214 - s)
    p.rect(0, 212, 480, 58, "#3c4456")
    p.rect(0, 212, 480, 2, "#5c6478")
    h = Image.open(os.path.join(ROOT, "sprites/goal_house.png")).resize((288, 240), 0)
    p.paste(h, 150, -22)
    p.rect(226, 214, 110, 8, "#8a8c9a")
    p.rect(214, 222, 134, 10, "#74768a")
    p.paste(granny([((26, 48), (14, 56), (4, 64)), ((47, 48), (40, 62), (16, 68))], "sad", True), 268, 152)
    p.paste(curled(True), 200, 204)
    p.paste(big_letter(True), 172, 220)
    glow(p, 270, 170, 190, (255, 214, 130), .34)
    for x in range(20, 460, 37):  # 小さな足あと
        if x < 160:
            p.oval(x, 246 - x * .08, 3, 1.5, "#2c3344")
    return p


def logo():
    font = ImageFont.truetype(os.path.join(ROOT, "fonts/DotGothic16-Regular.ttf"), 16)
    p = Px(110, 26)
    p.d.fontmode = "1"
    x = 4
    for i, ch in enumerate("ねこのてがみ"):
        p.d.text((x, 2 + (i % 2) * 2), ch, font=font, fill=rgb_of(("#ffffff", "#ffe27a")[i in (4, 5)]))
        x += 17
    big = Px(330, 78)
    big.im = p.im.resize((330, 78), 0)
    from PIL import ImageDraw
    big.d = ImageDraw.Draw(big.im)
    big.outline("#d8343c").outline("#d8343c").outline(INK).outline(INK).save("ui/logo.png")


def rgb_of(c):
    from px import rgb
    return rgb(c)


def icon():
    p = Px(32, 32, "#7cc4e8")
    p.rect(0, 24, 32, 8, "#8cc65e")
    p.rect(0, 24, 32, 1, "#c8ea8c")
    c = neko.frames(True)[0]
    p.im.paste(c.im.crop((8, 0, 40, 32)), (0, -2), c.im.crop((8, 0, 40, 32)))
    p.im.resize((256, 256), 0).save(os.path.join(ROOT, "ui/icon.png"))
    ims = [p.im.resize((k, k), 0 if k >= 32 else 3) for k in (256, 128, 64, 48, 32, 16)]
    ims[0].save(os.path.join(ROOT, "ui/icon.ico"), append_images=ims[1:], sizes=[i.size for i in ims])


def paw():
    """HPの肉球 12x12。残っている・なくなった"""
    p = Px(24, 12)
    for x, c in ((0, "#ff8f8a"), (12, "#5d5668")):
        q = Px(12, 12)
        q.oval(5.5, 7.5, 3, 2.4, c)
        for dx, dy in ((2, 4), (5, 2.4), (8.6, 4)):
            q.oval(dx, dy, 1.1, 1.3, c)
        p.paste(q.outline(), x)
    p.save("ui/paw.png")


if __name__ == "__main__":
    prologue().save("endings/prologue.png")
    for i, f in enumerate((end1, end2, end3, end4), 1):
        f().save(f"endings/end_{i}.png")
    logo()
    icon()
    paw()
