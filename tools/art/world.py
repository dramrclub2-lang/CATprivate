"""5ステージの背景・地面・道路・飾り。
考え方: 当たるもの(actors.py)は濃い輪郭、背景は淡い色で輪郭なし。奥ほど空の色に近づける。"""
import math
import random

from px import INK, Px, mix, sheet

W, H = 960, 270
GROUND = 214  # 画面の中で、地面の上面がくるおよその高さ


class Wrap(Px):
    """左右がつながる絵。はみ出した分を反対側にも描く"""

    def stamp(self, obj, x, y):
        for dx in (-self.w, 0, self.w):
            if -obj.w < x + dx < self.w:
                self.paste(obj, x + dx, y)


def ridge(p, base, amp, col, seed, top=None, step=1):
    r = random.Random(seed)
    waves = [(k, r.random() * 6.28, r.random() + .4) for k in (1, 2, 3, 5, 8, 13)]
    norm = sum(a / k ** .7 for k, _, a in waves)
    for x in range(0, p.w, step):
        h = sum(a / k ** .7 * math.sin(x / p.w * 6.28318 * k + f) for k, f, a in waves) / norm
        y = base - amp * (h * .5 + .5)
        p.rect(x, y, step, p.h - y, col)
        if top:
            p.rect(x, y, step, top[1] + (x * 7 % 5), top[0])


def cloud(w, col, shade, seed):
    r = random.Random(seed)
    p = Px(w, w // 2)
    for _ in range(7):
        rad = r.uniform(.12, .22) * w
        p.oval(r.uniform(.22, .78) * w, w * .36 - rad * .4, rad, rad * .7, col)
    p.oval(w * .5, w * .37, w * .36, w * .045, shade)
    p.oval(w * .5, w * .35, w * .36, w * .045, col)
    return p


def windows(p, x, y, w, h, cols, rows, lit, dark, r, chance=.4):
    cw, ch = w / cols, h / rows
    for i in range(cols):
        for j in range(rows):
            p.rect(x + i * cw + cw * .22, y + j * ch + ch * .25, cw * .56, ch * .5, lit if r.random() < chance else dark)


def house(w, h, wall, roof, lit, r, night=False):
    p = Px(w + 12, h)
    rh = h * .36
    p.rect(6, rh, w, h - rh, wall)
    p.rect(6, rh, w, 3, mix(wall, "#000000", .15))
    p.poly([(0, rh + 2), (w * .2 + 6, 2), (w * .8 + 6, 2), (w + 12, rh + 2)], roof)
    for i in range(1, 4):
        y = 2 + rh * i / 4
        p.line([(w * .2 + 6 - (w * .2 + 5) * i / 4, y), (w * .8 + 6 + (w * .2 + 5) * i / 4, y)], mix(roof, "#ffffff", .14))
    n = max(2, w // 26)
    for i in range(n):
        x = 6 + w * (i + .5) / n - 6
        on = r.random() < (.6 if night else .15)
        c = lit if on else mix(wall, "#24304a", .45 if night else .35)
        if i == n // 2 and h > 60:
            p.rect(x, h - 26, 12, 26, mix(roof, "#000000", .1))
        else:
            p.rect(x - 1, h - 25, 14, 13, mix(wall, "#ffffff", .3))
            p.rect(x, h - 24, 12, 11, c)
            p.rect(x + 6, h - 24, 1, 11, mix(wall, "#ffffff", .3))
    return p


def building(w, h, wall, lit, r, cols=None, sign=None, chance=.25, shop=None):
    p = Px(w, h)
    p.rect(0, 4, w, h, wall)
    p.rect(0, 4, 3, h, mix(wall, "#ffffff", .18))
    p.rect(w - 4, 4, 4, h, mix(wall, "#000000", .12))
    p.rect(0, 2, w, 3, mix(wall, "#000000", .2))
    if r.random() < .5:
        p.rect(w * .6, 0, w * .2, 3, mix(wall, "#000000", .25))
    top = 12
    bottom = h - (34 if shop else 6)
    windows(p, 5, top, w - 10, bottom - top, cols or max(2, w // 14), max(2, int((bottom - top) / 16)), lit, mix(wall, "#2a3c5c", .4), r, chance)
    if sign:
        p.rect(w - 14, 16, 9, min(46, h * .4), sign)
        for k in range(3):
            p.rect(w - 12, 21 + k * 11, 5, 6, mix(sign, "#ffffff", .75))
    if shop:
        p.rect(2, h - 30, w - 4, 30, mix(wall, "#ffffff", .3))
        p.rect(6, h - 20, w - 24, 20, "#9cc4d6")
        p.rect(w - 15, h - 20, 9, 20, mix(shop, "#000000", .3))
        for k in range(0, w, 8):
            p.rect(k, h - 31, 4, 9, shop)
            p.rect(k + 4, h - 31, 4, 9, "#f4ede0")
    return p


def tree(size, leaf, trunk, seed):
    r = random.Random(seed)
    p = Px(size, int(size * 1.3))
    cx = size / 2
    p.rect(cx - size * .05, size * .7, size * .1, size * .6, trunk)
    for t, col in ((0, mix(leaf, "#000000", .16)), (1, leaf), (2, mix(leaf, "#ffffff", .16))):
        for _ in range(7):
            a, d = r.random() * 6.28, r.random() * size * .24
            p.oval(cx + math.cos(a) * d - t * size * .03, size * .42 + math.sin(a) * d * .8 - t * size * .06, size * (.22 - t * .045), size * (.2 - t * .045), col)
    return p


def conifer(h, col, snow=None):
    w = int(h * .55)
    p = Px(w, h)
    p.rect(w / 2 - 2, h * .8, 4, h * .2, "#5a4a48")
    for k in range(4):
        y, ww = h * (.36 + k * .17), w * (.24 + k * .085)
        p.poly([(w / 2 - ww, y), (w / 2, y - h * .3), (w / 2 + ww, y)], mix(col, "#000000", .05 * (k % 2)))
        if snow:
            p.poly([(w / 2 - ww * .8, y - h * .06), (w / 2, y - h * .3), (w / 2 + ww * .5, y - h * .12), (w / 2, y - h * .1)], snow)
    return p


def wires(p, y, col, gap=240, tall=120):
    for x in range(60, p.w, gap):
        p.rect(x, y, 3, tall, col)
        p.rect(x - 10, y + 6, 23, 2, col)
        p.rect(x - 7, y + 14, 17, 2, col)
        for dy in (6, 14):
            pts = [((x + gap * t / 16), y + dy + 16 * (1 - (t / 8 - 1) ** 2)) for t in range(17)]
            p.line(pts, col)
            p.line([(a - p.w, b) for a, b in pts], col)


def row(p, objs, base, gap, seed):
    """物を左から並べて、ちょうど1周させる"""
    r = random.Random(seed)
    x, i = 0, 0
    while x < p.w - 20:
        o = objs[i % len(objs)]
        p.stamp(o, x, base - o.h)
        x += o.w + r.randrange(*gap)
        i += 1


PAL = {  # 空の色(上→下)、空気の色
    1: (["#7cc4e8", "#a8daf0", "#d3eef3", "#f6f3dc"], "#d3eaf0"),
    2: (["#4fa3e0", "#7cc0ee", "#aedcf5", "#dff1f5"], "#bfe0f0"),
    3: (["#6d7fb8", "#c08fb0", "#f2a07a", "#ffd08a", "#ffe9b0"], "#f7c496"),
    4: (["#8b9dbd", "#a9b8d0", "#c6d2e2", "#e2e8f0"], "#cdd8e6"),
    5: (["#0d1230", "#161d47", "#24305f", "#3a4676"], "#26305c"),
}


def sky(s):
    p = Px(480, H)
    p.grad(0, H, PAL[s][0])
    r = random.Random(s)
    if s in (1, 2, 3):
        c, sh = {1: ("#ffffff", "#dceef4"), 2: ("#ffffff", "#cfe6f4"), 3: ("#ffd9b8", "#eaa58e")}[s]
        for i, (x, y, w) in enumerate(((20, 24, 110), (190, 50, 76), (320, 12, 130), (420, 70, 60))):
            p.paste(cloud(w, c, sh, s * 10 + i), x, y)
    if s == 3:
        p.oval(300, 128, 24, 24, "#fff3c4")
    if s == 5:
        for _ in range(130):
            p.dot(r.randrange(480), r.randrange(170), r.choice(["#ffffff", "#aab6e6", "#6d79b0"]))
        p.oval(372, 52, 21, 21, "#fff6d0")
        p.oval(365, 47, 5, 4, "#ece0b0")
        p.oval(379, 60, 4, 3, "#ece0b0")
    p.save(f"bg/{s}_sky.png")


def layers(s):
    air = PAL[s][1]
    far, mid = Wrap(W, H), Wrap(W, H)
    r = random.Random(100 + s)
    nears = []
    if s == 1:
        ridge(far, 172, 50, mix("#7fb08a", air, .62), 5)
        ridge(far, 190, 34, mix("#7fb08a", air, .42), 8)
        hs = [house(r.randrange(50, 84), r.randrange(44, 62), mix(c, air, .45), mix(k, air, .4), "#fff2b0", r)
              for c, k in (("#f0dcc0", "#c06a54"), ("#dce6ea", "#5c7898"), ("#efe4b8", "#7a8a62"), ("#f2d0c0", "#80607a"), ("#e6e6da", "#b8784a"))]
        row(mid, hs, 206, (6, 30), 3)
        row(mid, [tree(40, mix("#6fa85c", air, .35), mix("#80604a", air, .35), i) for i in range(3)], 212, (90, 190), 4)
        mid.rect(0, 200, W, 70, mix("#9cc07c", air, .35))
        for b in (0, 1):
            n = Wrap(W, H)
            if b == 0:
                wires(n, 62, mix("#6b6478", air, .35))
                hs = [house(r.randrange(84, 120), r.randrange(78, 100), mix(c, air, .18), mix(k, air, .15), "#fff2b0", r)
                      for c, k in (("#f2e0c2", "#c65a48"), ("#d6e2ea", "#48688c"), ("#f0e2b4", "#6d8456"), ("#efc8b6", "#74526e"))]
                row(n, hs, 226, (18, 52), 6)
                for x in range(0, W, 6):
                    n.oval(x + 3, 211, 6, 7 + (x * 13 % 4), mix("#5f9c58", air, .12 if x % 12 else .2))
                n.rect(0, 212, W, 60, mix("#5f9c58", air, .12))
            else:  # 公園
                n.rect(0, 206, W, 70, mix("#86bd62", air, .15))
                row(n, [tree(k, mix(c, air, .15), mix("#7a5840", air, .15), k) for k, c in ((92, "#5fa04e"), (70, "#7fb457"), (104, "#4f9155"), (78, "#efa8b8"))], 222, (14, 60), 9)
                for x in (180, 640):  # すべり台とブランコのない遊具
                    n.rect(x, 160, 4, 56, mix("#d8674a", air, .1))
                    n.rect(x + 24, 160, 4, 56, mix("#d8674a", air, .1))
                    n.rect(x, 158, 30, 4, mix("#e8b84a", air, .1))
                    n.line([(x + 28, 162), (x + 72, 212)], mix("#4a90c8", air, .1), 5)
                    for k in range(5):
                        n.rect(x, 170 + k * 9, 26, 2, mix("#d8674a", air, .1))
            nears.append(n)
    elif s == 2:
        far.stamp(_tower(air), 420, 40)
        row(far, [building(r.randrange(30, 60), r.randrange(70, 150), mix("#8aa4c0", air, .55), air, r) for _ in range(9)], 230, (0, 8), 1)
        row(mid, [building(r.randrange(44, 80), r.randrange(80, 150), mix(c, air, .38), "#f2f6e0", r) for c in ("#c8a898", "#92a8bc", "#cfc4a4", "#a4b8a8", "#b49cb4", "#d0b080")], 236, (0, 10), 2)
        for b in (0, 1):
            n = Wrap(W, H)
            cs = (("#d8b49c", "#d6483e"), ("#a8b8c4", "#3f7fc0"), ("#e0d4b4", "#4f9a62"), ("#c4a4b0", "#d08a2c"), ("#b4c4b4", "#8a5aa8"), ("#d8c0a0", "#c8405c"))
            if b:
                cs = cs[::-1]
            row(n, [building(r.randrange(66, 112), r.randrange(118, 176), mix(c, air, .16), "#fdf8d8", r, sign=mix(k, air, .1), shop=mix(k, air, .08)) for c, k in cs], 226, (0, 14), 3 + b)
            n.rect(0, 222, W, 50, mix("#9aa0a8", air, .1))
            nears.append(n)
    elif s == 3:
        ridge(far, 178, 70, mix("#7a6a98", air, .5), 4)
        ridge(far, 192, 40, mix("#86709a", air, .3), 6)
        ridge(mid, 206, 22, mix("#a88a4c", air, .3), 9)
        row(mid, [house(r.randrange(44, 60), r.randrange(38, 50), mix("#d8b088", air, .3), mix(k, air, .28), "#fff0a0", r) for k in ("#8a5048", "#5a5a7c", "#7c6a44")], 214, (60, 150), 5)
        mid.rect(0, 210, W, 60, mix("#c0a050", air, .25))
        for b in (0, 1):
            n = Wrap(W, H)
            wires(n, 76, mix("#5a4660", air, .3), 320, 140)
            if b == 0:
                row(n, [house(100, 84, mix("#d8b48c", air, .12), mix("#7c4a48", air, .1), "#fff0a0", r), tree(84, mix("#a8883c", air, .1), "#6a4a3c", 5),
                        house(116, 78, mix("#cfc0a0", air, .12), mix("#4c5474", air, .12), "#fff0a0", r), tree(70, mix("#c87a3c", air, .1), "#6a4a3c", 8)], 224, (40, 90), 7)
            else:  # 田んぼと、いちょう並木
                row(n, [tree(k, mix(c, air, .1), "#6a4a3c", k) for k, c in ((96, "#dca43c"), (76, "#c87a3c"), (88, "#a8983c"))], 222, (40, 120), 8)
            n.rect(0, 212, W, 60, mix("#b89a48", air, .1))
            for x in range(0, W, 5):
                n.line([(x, 214), (x + (x * 7 % 5) - 2, 203 - x * 11 % 8)], mix("#d8b85c", air, .1 + (x % 3) * .08))
            nears.append(n)
    elif s == 4:
        ridge(far, 158, 96, mix("#6f86a8", air, .35), 3, ("#f4f8fd", 13))
        ridge(far, 196, 50, mix("#6f86a8", air, .55), 7, (mix("#ffffff", air, .3), 5))
        row(mid, [conifer(k, mix("#567888", air, .42), mix("#ffffff", air, .3)) for k in (60, 80, 52, 90, 70)], 216, (0, 24), 2)
        mid.rect(0, 206, W, 64, mix("#e8eff8", air, .3))
        for b in (0, 1):
            n = Wrap(W, H)
            row(n, [conifer(k, mix("#44687a" if not b else "#50607c", air, .18), "#eef4fb") for k in ((120, 88, 140, 104) if not b else (150, 96, 72, 130))], 226, (10 + b * 14, 60 + b * 40), 4 + b)
            if b:
                for x in (260, 700):
                    n.stamp(_torii(mix("#c0504a", air, .2)), x, 132)
            n.rect(0, 216, W, 60, mix("#eef4fb", air, .12))
            nears.append(n)
    else:
        ridge(far, 176, 60, mix("#1a2350", air, .3), 6)
        ridge(far, 196, 36, "#1b2450", 9)
        for _ in range(26):
            far.rect(r.randrange(W), r.randrange(180, 200), 2, 2, "#ffd98a")
        row(mid, [house(r.randrange(56, 84), r.randrange(44, 58), "#38426e", "#1e274e", "#ffd27a", r, True) for _ in range(5)], 212, (20, 90), 3)
        mid.rect(0, 206, W, 64, "#1c2650")
        for b in (0, 1):
            n = Wrap(W, H)
            wires(n, 70, "#141a3a", 320, 150)
            row(n, [house(r.randrange(94, 124), r.randrange(76, 92), c, k, "#ffcf6e", r, True) for c, k in (("#454c78", "#171e42"), ("#3c4870", "#20294e"), ("#4c4a74", "#1a2046"))] + ([tree(90, "#1f2c56", "#161c3e", 4)] if b else []), 226, (24, 80), 5 + b)
            n.rect(0, 214, W, 60, "#141b3e")
            nears.append(n)
    far.save(f"bg/{s}_far.png")
    mid.save(f"bg/{s}_mid.png")
    nears[0].save(f"bg/{s}_near_a.png")
    nears[1].save(f"bg/{s}_near_b.png")


def _tower(air):
    p = Px(60, 190)
    c = mix("#e0665a", air, .5)
    p.line([(4, 190), (28, 40), (30, 0)], c, 3)
    p.line([(56, 190), (32, 40), (30, 0)], c, 3)
    for y in range(50, 190, 14):
        w = 4 + (y - 40) * .155
        p.line([(30 - w, y), (30 + w, y + 10)], c)
        p.line([(30 + w, y), (30 - w, y + 10)], c)
    p.rect(20, 92, 20, 8, mix(c, "#ffffff", .3))
    return p


def _torii(c):
    p = Px(92, 90)
    p.rect(16, 14, 6, 76, c)
    p.rect(70, 14, 6, 76, c)
    p.poly([(0, 4), (92, 4), (86, 13), (6, 13)], c)
    p.rect(10, 26, 72, 5, c)
    p.rect(0, 2, 92, 3, "#eef4fb")
    return p


TILE = {  # 地面の表面、表面のふち、土、土の粒、足場の板、足場のふち
    1: ("#8cc65e", "#c8ea8c", "#b8895a", "#9c7046", "#c9b08e", "#8c7458"),
    2: ("#c9ccd2", "#eef0f2", "#8d8f9c", "#7a7c8a", "#d6604e", "#8c3a34"),
    3: ("#c8a850", "#ecd684", "#96683e", "#7e5432", "#b07a4c", "#6e4630"),
    4: ("#f2f8ff", "#ffffff", "#7888a4", "#667692", "#8a644c", "#50382e"),
    5: ("#8f9a86", "#bcc6a8", "#6e6470", "#5c525e", "#9c7a62", "#5e4640"),
}


def tiles():
    """1枚16x16、横14枚×5段。0-3表面、4-6中、7氷、8-10足場(左中右)、11足場の柱、12左のふち、13右のふち"""
    p = Px(16 * 14, 16 * 5)
    for s in range(1, 6):
        top, hi, dirt, dot, plank, edge = TILE[s]
        r = random.Random(s)
        y0 = (s - 1) * 16
        for i in range(7):
            t = Px(16, 16, dirt)
            t.specks(0, 0, 16, 16, dot, 12, r)
            if s == 2:
                t = Px(16, 16, dirt)
                t.rect(0, 7, 16, 1, dot)
                t.rect(8 if i % 2 else 3, 0, 1, 7, dot)
                t.rect(4 if i % 2 else 12, 8, 1, 8, dot)
            elif r.random() < .6:
                t.oval(r.randrange(4, 12), r.randrange(8, 13), 2.5, 1.8, mix(dirt, "#ffffff", .14))
            if i < 4:
                if s == 2:
                    t.rect(0, 0, 16, 7, top)
                    t.rect(15, 0, 1, 7, mix(top, "#000000", .16))
                    t.rect(0, 7, 16, 1, "#6e707e")
                else:
                    for x in range(16):
                        t.rect(x, 0, 1, 5 + r.randrange(4) + (2 if s == 4 else 0), top)
                    if s in (1, 3) and i == 1:
                        t.specks(1, 2, 14, 3, "#ffffff" if s == 1 else "#f6c04a", 2, r)
                t.rect(0, 0, 16, 2, hi)
            p.paste(t, i * 16, y0)
        ice = Px(16, 16, dirt)
        ice.specks(0, 8, 16, 8, dot, 6, r)
        ice.rect(0, 0, 16, 9, "#8fd8f0")
        ice.rect(0, 0, 16, 2, "#eafcff")
        ice.line([(3, 7), (7, 3)], "#d6f6ff")
        ice.line([(9, 7), (12, 4)], "#d6f6ff")
        ice.rect(0, 9, 16, 1, "#4f9cc0")
        p.paste(ice, 7 * 16, y0)
        for k in range(3):
            t = Px(16, 16)
            t.rect(0, 0, 16, 8, plank)
            t.rect(0, 0, 16, 2, mix(plank, "#ffffff", .5 if s != 4 else 1))
            t.rect(0, 7, 16, 1, INK)
            t.rect(0, 0, 16, 1, INK)
            t.rect(7, 2, 1, 5, edge)
            if k == 0:
                t.rect(0, 0, 1, 8, INK)
            if k == 2:
                t.rect(15, 0, 1, 8, INK)
            p.paste(t, (8 + k) * 16, y0)
        post = Px(16, 16)
        post.rect(6, 0, 4, 16, mix(edge, PAL[s][1], .25))
        post.rect(6, 0, 1, 16, mix(plank, PAL[s][1], .3))
        p.paste(post, 11 * 16, y0)
        p.rect(12 * 16, y0, 2, 16, mix(dirt, INK, .55))
        p.rect(13 * 16 + 14, y0, 2, 16, mix(dirt, INK, .55))
    p.save("sprites/tiles.png")


def road(s):
    """交差点。144x(110+100)。y=110が地面の高さ。奥から手前へ道がのびる"""
    air = PAL[s][1]
    asphalt = {1: "#8f909c", 2: "#83858f", 3: "#94807c", 5: "#55587a"}[s]
    p = Px(144, 210)
    p.rect(16, 38, 112, 22, mix(PAL[s][0][-1], air, .3))
    r = random.Random(s)
    for x in range(16, 128, 12):  # 遠くの家並み
        h = r.randrange(3, 12)
        p.rect(x, 52 - h, 12, h + 8, mix(asphalt, air, .55))
    side = {1: "#84b868", 2: "#b8bac2", 3: "#b89a50", 5: "#3a4468"}[s]
    p.rect(16, 52, 112, 60, mix(side, air, .15))
    p.poly([(66, 52), (78, 52), (128, 110), (16, 110)], asphalt)
    p.rect(8, 110, 128, 100, asphalt)
    p.rect(8, 110, 128, 2, mix(asphalt, "#ffffff", .3))
    white = mix("#ffffff", asphalt, .08 if s != 5 else .35)
    for y0, y1, w0, w1 in ((56, 61, .5, .9), (67, 75, 1.2, 1.8), (84, 97, 2.2, 3)):
        p.poly([(72 - w0, y0), (72 + w0, y0), (72 + w1, y1), (72 - w1, y1)], white)
    for x in range(20, 124, 16):  # 横断歩道
        p.rect(x, 114, 9, 20, white)
    for x in (6, 126):  # 両わきの塀
        p.rect(x, 40, 12, 72, mix("#a8a096" if s != 5 else "#4a5078", air, .1))
        p.rect(x - 2, 37, 16, 4, mix("#cfc8bc" if s != 5 else "#6a70a0", air, .1))
        for y in range(48, 110, 10):
            p.rect(x, y, 12, 1, mix("#837a70" if s != 5 else "#343a5c", air, .1))
    for y in range(110, 210, 16):
        p.rect(6, y, 2, 16, INK)
        p.rect(136, y, 2, 16, INK)
    p.save(f"sprites/road_{s}.png")


def decor():
    """地面に置く飾り(当たらない)。輪郭は淡い色"""
    def fin(p, s, name):
        p.shade(.12, .1).outline(mix(INK, PAL[s][1], .42)).save(f"decor/{s}_{name}.png")

    def soft(c, s, t=.12):
        return mix(c, PAL[s][1], t)
    p = Px(64, 26)
    for x in range(6, 60, 7):
        p.oval(x, 14 + x * 3 % 3, 7, 8, soft("#5f9c4c", 1))
    p.rect(2, 16, 60, 10, soft("#548c46", 1))
    p.specks(4, 8, 56, 14, "#f08a9c", 10, random.Random(3))
    fin(p, 1, "hedge")
    p = Px(34, 52)
    p.rect(3, 2, 28, 46, soft("#e05848", 1))
    p.rect(6, 6, 22, 18, "#f4f8fa")
    for x in range(8, 27, 5):
        for y, c in ((8, "#4a90c8"), (16, "#68a84c")):
            p.rect(x, y, 3, 6, c if x % 2 else "#e0a03c")
    p.rect(6, 28, 13, 3, "#ffffff")
    p.rect(8, 39, 18, 6, "#7c3a34")
    p.rect(3, 48, 28, 3, "#5b5563")
    fin(p, 1, "vending")
    p = Px(56, 28)
    p.rect(3, 12, 50, 4, soft("#b87a4c", 1))
    p.rect(3, 4, 50, 5, soft("#b87a4c", 1))
    for x in (8, 45):
        p.rect(x, 4, 3, 22, soft("#6b6478", 1))
    fin(p, 1, "bench")
    p = Px(40, 22)
    p.rect(3, 12, 34, 9, soft("#c08a5c", 1))
    for i, x in enumerate(range(6, 36, 6)):
        p.rect(x, 7, 1, 6, "#5f9c4c")
        p.oval(x, 6, 2.6, 2.6, ("#f0708c", "#ffd24a", "#ffffff")[i % 3])
    fin(p, 1, "flowers")

    p = Px(64, 26)
    p.rect(2, 6, 60, 4, "#eef0f4")
    p.rect(2, 14, 60, 4, "#eef0f4")
    for x in (6, 30, 55):
        p.rect(x, 4, 4, 22, "#b4b8c4")
    fin(p, 2, "rail")
    fin(tree(60, soft("#6fae58", 2), soft("#80604a", 2), 7), 2, "tree")
    p = Px(36, 62)
    p.rect(16, 18, 4, 44, "#8a8c9a")
    p.oval(17.5, 12, 11, 11, "#f4f4f6")
    p.oval(17.5, 12, 9, 9, soft("#3f7fc0", 2))
    p.rect(11, 9, 14, 6, "#ffffff")
    p.rect(8, 28, 20, 14, "#f4f4f6")
    for y in (31, 34, 37):
        p.rect(10, y, 15, 1, "#8a8c9a")
    fin(p, 2, "busstop")
    p = Px(30, 40)
    p.poly([(5, 2), (24, 2), (28, 38), (2, 38)], soft("#3a4452", 2))
    p.poly([(7, 6), (22, 6), (24, 30), (5, 30)], "#2f5a48")
    for y in (11, 16, 21):
        p.rect(9, y, 11, 1, "#e8f0e0")
    fin(p, 2, "menu")

    p = Px(64, 26)
    for x in range(4, 62, 9):
        p.rect(x, 3, 5, 22, soft("#b08a64", 3))
    for y in (8, 17):
        p.rect(1, y, 62, 3, soft("#9c7450", 3))
    fin(p, 3, "fence")
    p = Px(44, 56)
    for x, h in ((10, 40), (22, 50), (34, 36)):
        p.rect(x, 56 - h, 2, h, soft("#7c8a3c", 3))
        p.oval(x + 1, 56 - h + 1, 6.5, 6.5, soft("#f0a828", 3))
        p.oval(x + 1, 56 - h + 1, 3, 3, "#6e4630")
        p.oval(x + 5, 40, 4, 2, soft("#8c9a44", 3))
    fin(p, 3, "sunflower")
    p = Px(96, 64)
    for x in (4, 89):
        p.rect(x, 6, 3, 58, soft("#8a644c", 3))
    p.line([(5, 9), (48, 13), (91, 9)], soft("#8a644c", 3))
    for x, w, c, h in ((14, 18, "#f2efe6", 30), (38, 14, "#6f9cc4", 24), (58, 22, "#e2907c", 26)):
        p.rect(x, 12, w, h, soft(c, 3))
        p.rect(x + w - 4, 14, 2, h - 4, mix(soft(c, 3), INK, .14))
    fin(p, 3, "clothesline")
    p = Px(46, 34)
    p.oval(22, 20, 20, 15, soft("#d8b04c", 3))
    p.rect(1, 22, 44, 12, soft("#d8b04c", 3))
    p.specks(4, 8, 38, 24, "#a8803c", 40, random.Random(1))
    fin(p, 3, "haystack")

    p = Px(48, 30)
    p.oval(20, 20, 18, 13, soft("#8290a8", 4))
    p.oval(34, 23, 12, 9, soft("#74829c", 4))
    p.oval(18, 10, 13, 5, "#ffffff")
    p.oval(35, 16, 9, 3.5, "#ffffff")
    fin(p, 4, "rock")
    p = Px(30, 52)
    p.rect(12, 24, 6, 24, soft("#8a94a8", 4))
    p.rect(5, 46, 20, 5, soft("#8a94a8", 4))
    p.rect(7, 14, 16, 11, soft("#8a94a8", 4))
    p.rect(11, 16, 8, 7, "#ffd98a")
    p.poly([(2, 14), (9, 6), (21, 6), (28, 14)], soft("#74829c", 4))
    p.poly([(4, 10), (9, 4), (21, 4), (26, 10)], "#ffffff")
    fin(p, 4, "lantern")
    p = Px(40, 34)
    p.oval(19, 23, 13, 11, "#f4f9ff")
    p.oval(19, 9, 8, 7.5, "#f4f9ff")
    for x, y in ((16, 7), (22, 7), (19, 20), (19, 25)):
        p.rect(x, y, 2, 2, INK)
    p.rect(19, 10, 7, 2, "#f0853c")
    p.rect(12, 14, 15, 3, soft("#c8443c", 4))
    fin(p, 4, "snowman")
    p = Px(64, 26)
    for x in (4, 30, 56):
        p.rect(x, 4, 5, 22, soft("#7a5c4c", 4))
        p.rect(x - 1, 2, 7, 4, "#ffffff")
    p.line([(4, 12), (34, 16), (60, 12)], soft("#c8b088", 4), 2)
    fin(p, 4, "rope")

    p = Px(64, 30)
    for y in range(3):
        for x in range(-1, 5):
            p.rect(x * 14 + y % 2 * 7 + 1, 3 + y * 9, 13, 8, ("#8a8c9c", "#7a7c90", "#969aa6")[(x + y) % 3])
    fin(p, 5, "stonewall")
    p = Px(26, 56)
    p.rect(12, 4, 2, 52, "#7a5c4c")
    p.oval(12.5, 20, 9, 12, "#e8604c")
    p.rect(8, 8, 10, 2, INK)
    p.rect(8, 31, 10, 2, INK)
    for y in range(12, 30, 4):
        p.rect(5, y, 16, 1, "#b03a34")
    fin(p, 5, "chochin")
    p = Px(30, 40)
    p.oval(14, 12, 6, 6, "#a8aab4")
    p.poly([(7, 18), (22, 18), (25, 37), (4, 37)], "#a8aab4")
    p.poly([(8, 18), (21, 18), (18, 26), (11, 26)], "#c8404a")
    p.rect(12, 11, 1, 1, INK)
    p.rect(16, 11, 1, 1, INK)
    fin(p, 5, "jizo")
    p = Px(48, 26)
    for x in range(3, 46, 4):
        p.line([(x, 25), (x + (x * 7 % 7) - 3, 5 + x * 5 % 9)], "#7c8a6c" if x % 8 else "#9aa884", 2)
    fin(p, 5, "grass")


if __name__ == "__main__":
    for i in range(1, 6):
        sky(i)
        layers(i)
        if i != 4:
            road(i)
    tiles()
    decor()
