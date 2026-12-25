"""敵・人・小物・エフェクトの絵。向きのあるものは、すべて右向きか「左へ倒れる」形で描き、ゲーム側で反転する。"""
import math
import random

from cat import envelope
from px import INK, Px, mix, sheet

WHITE = "#ffffff"


def dog():
    """40x32、足の裏y=30。待機1、吠える1、走る4"""
    fur, dark, belly = "#9a7458", "#74543f", "#d9c3a5"

    def one(legs, head, mouth, tail, b=0):
        p = Px(40, 32)
        p.limb([(7, 17 + b), (4, 14 + b), tail], dark, 1)
        for i, (fx, fy) in enumerate(legs):
            sx = 28 if i % 2 else 9
            near = i >= 2
            p.limb([(sx, 19 + b), ((sx + fx) / 2 + (1 if i % 2 else -1), 24), (fx, fy - 1)], fur if near else dark, 1.5 if near else 1)
            if i == 1:
                p.oval(18, 18 + b, 12, 5.5, fur)
                p.oval(19, 21.5 + b, 9, 2.2, belly)
                p.oval(12, 15 + b, 4, 2, dark)
        hx, hy = head
        p.limb([(27, 17 + b), (hx - 2, hy + 1)], fur, 3)
        p.oval(hx, hy, 5.5, 5, fur)
        p.rect(hx + 3, hy - 1, 6, 4, belly)
        p.poly([(hx - 4, hy - 3), (hx - 6, hy + 4), (hx - 1, hy)], dark)
        p.shade()
        p.rect(hx + 7, hy - 2, 2, 2, INK)
        p.rect(hx + 1, hy - 2, 2, 2, INK)
        p.line([(hx, hy - 4), (hx + 3, hy - 3)], INK)
        if mouth:
            p.rect(hx + 3, hy + 2, 5, 3, "#b0303c")
            p.dot(hx + 4, hy + 2, WHITE)
            p.dot(hx + 7, hy + 2, WHITE)
        return p.outline()

    st = [(10, 30), (29, 30), (7, 30), (26, 30)]
    out = [one(st, (29, 11), False, (3, 9)), one(st, (30, 8), True, (4, 6), -1)]
    for i in range(4):
        a = i / 4 * 2 * math.pi
        f = [(cx + 6 * math.cos(a + ph), 30 - max(0, 4 * math.sin(a + ph))) for cx, ph in ((10, .7), (28, 3.8), (8, 0), (26, 3.1))]
        out.append(one(f, (30, 13 + i % 2), i % 2 == 0, (1, 13 + i % 2), i % 2))
    sheet(out, "sprites/dog.png")


SKIN, SKIN_D = "#f6cfa4", "#dca67c"


def kid():
    """32x48。塀の向こうに立つ子供。待機、振りかぶり、投げた後"""
    out = []
    for i in range(3):
        p = Px(32, 48)
        if i == 1:
            p.limb([(20, 25), (25, 20), (22, 12)], SKIN_D, 1.5)
            p.oval(22, 10, 2.6, 2.6, "#8c8c96")
        p.rect(10, 22, 12, 16, "#3f8fd0")
        p.rect(10, 28, 12, 2, WHITE)
        p.oval(16, 15, 6.5, 6, SKIN)
        p.oval(16, 11, 7, 3.5, "#e2533f")
        p.rect(4 if i != 1 else 5, 12, 8, 2, "#b03a30")
        p.oval(21, 16, 1.5, 2, SKIN_D)
        p.limb([(12, 25), (8, 29), (6, 27)] if i < 2 else [(12, 24), (6, 22), (2, 25)], SKIN, 1.5)
        p.shade()
        p.rect(11, 15, 2, 2, INK)
        p.rect(16, 15, 2, 2, INK)
        p.rect(12, 18, 4, 2 if i else 1, "#a03030")
        p.outline()
        q = Px(32, 48)
        for r in range(2):  # 塀
            for c in range(-1, 3):
                q.rect(c * 14 + (r % 2) * 7 + 1, 34 + r * 7, 13, 6, "#b9b2a6")
        q.shade(.2, .2)
        base = Px(32, 48)
        base.rect(0, 33, 32, 15, "#8e877c")
        base.paste(q)
        base.rect(0, 32, 32, 2, "#d6cfc0")
        p.paste(base)
        out.append(p)
    sheet(out, "sprites/kid.png")


def crow():
    """28x20。とまる、鳴く、はばたき4"""
    c, hi = "#3a3550", "#5f5a86"
    out = []
    for i in range(6):
        p = Px(28, 20)
        if i < 2:
            p.oval(12, 11, 7, 4.5, c)
            p.poly([(6, 10), (0, 15), (7, 14)], c)
            p.oval(19, 7, 4, 4, c)
            p.line([(8, 11), (15, 12)], hi)
            p.line([(12, 15), (12, 18)], "#c08a3a")
            p.line([(15, 15), (15, 18)], "#c08a3a")
            p.poly([(22, 6), (27, 7), (22, 9)], "#e0a63c")
            if i:
                p.poly([(22, 9), (26, 12), (21, 10)], "#e0a63c")
            p.dot(20, 6, "#ffd84a")
        else:
            up = (-7, -2, 6, 1)[i - 2]
            p.oval(13, 11, 7, 3.5, c)
            p.poly([(7, 10), (0, 10), (2, 14), (8, 13)], c)
            p.oval(20, 10, 3.6, 3.4, c)
            p.poly([(9, 10), (6, 10 + up), (13, 10 + up * .8), (16, 10)], hi if up < 0 else c)
            p.poly([(23, 9), (27, 11), (22, 12)], "#e0a63c")
            p.dot(21, 9, "#ffd84a")
        out.append(p.outline("#15121f" if i < 0 else INK))
    sheet(out, "sprites/crow.png")


def adult(broom):
    """64x48、中心x=32、足y=46、左向き。待機、ためる、当てる、余韻"""
    out = []
    apron, cloth = ("#f3ead8", "#7d9b62") if broom else ("#c8bda8", "#6a6f9a")
    for i in range(4):
        lean = (0, 3, -4, -3)[i]
        p = Px(64, 48)
        for x in (28, 36):
            p.rect(x - 2, 36, 4, 9, "#4b4460")
            p.rect(x - 4, 44, 6, 2, "#6b3f34")
        p.poly([(25, 38), (39, 38), (37 + lean, 19), (27 + lean, 19)], cloth)
        if broom:
            p.poly([(26, 38), (34, 38), (33 + lean, 22), (27 + lean, 22)], apron)
        hx, hy = 32 + lean * 1.4, 13
        hair = "#6d4c3a" if broom else "#d8d4cc"
        p.oval(hx + 1, hy - 1, 7.5, 7, hair)
        if broom:
            p.oval(hx + 6, hy - 6, 3.2, 3.2, hair)
        p.oval(hx - 1, hy + 1, 6, 6, SKIN)
        p.rect(hx - 6, hy - 5, 11, 3, hair)
        p.shade()
        p.line([(hx - 5, hy - 1), (hx - 3, hy)], INK)
        p.line([(hx + 2, hy - 1), (hx, hy)], INK)
        p.rect(hx - 5, hy + 1, 2, 2, INK)
        p.rect(hx, hy + 1, 2, 2, INK)
        if not broom:
            p.rect(hx - 4, hy + 4, 6, 1, WHITE)  # 口ひげ
        if i == 0:
            p.rect(hx - 4, hy + 5, 3, 1, "#8a3030")
        else:
            m = 5 if (i >= 2 and not broom) else 2
            p.rect(hx - 5, hy + 4, m, m - 1, "#8a2030")
        sx, sy = 31 + lean, 23
        hand = [(24, 30), (42, 10), (17, 33), (16, 38)][i] if broom else [(26, 32), (37, 26), (20, 22), (20, 24)][i]
        p.limb([(sx, sy), ((sx + hand[0]) / 2 + 1, (sy + hand[1]) / 2 + 2), hand], mix(cloth, "#ffffff", .15), 1.5)
        p.rect(hand[0] - 1, hand[1] - 1, 3, 3, SKIN)
        p.outline()
        if broom:
            b = Px(64, 48)
            end = [(22, 45), (59, 8), (3, 40), (4, 45)][i]
            top = [(26, 12), (32, 13), (30, 28), (30, 30)][i]
            b.limb([top, end], "#a8743c", 1)
            dx, dy = end[0] - top[0], end[1] - top[1]
            n = math.hypot(dx, dy)
            dx, dy = dx / n, dy / n
            e0 = (end[0] - dx * 10, end[1] - dy * 10)
            b.poly([(e0[0] - dy * 2, e0[1] + dx * 2), (e0[0] + dy * 2, e0[1] - dx * 2),
                    (end[0] + dy * 5, end[1] - dx * 5), (end[0] - dy * 5, end[1] + dx * 5)], "#e2bb5e")
            b.line([(e0[0] - dy * 3, e0[1] + dx * 3), (e0[0] + dy * 3, e0[1] - dx * 3)], "#c0453c")
            p.paste(b.outline())
            if i == 2:
                for r, col in ((29, WHITE), (26, "#fff3b0")):
                    p.d.arc((32 - r, 26 - r, 32 + r, 26 + r), 150, 235, col)
        out.append(p)
    sheet(out, "sprites/adult_broom.png" if broom else "sprites/adult_scold.png")


def shout():
    """罵声の輪。64x64を2コマ"""
    out = []
    for k in range(2):
        p = Px(64, 64)
        pts = []
        for i in range(24):
            r = (29 if i % 2 == 0 else 21) - k * 2
            a = i / 24 * 2 * math.pi + k * .13
            pts.append((32 + r * math.cos(a), 32 + r * math.sin(a)))
        p.poly(pts, "#ffe27a")
        p.oval(32, 32, 20 - k * 2, 20 - k * 2, (0, 0, 0, 0))
        out.append(p.outline("#c0392b"))
    sheet(out, "sprites/shout.png")


def trash():
    """40x32、底の中心(20,30)。立つ、少し傾く、大きく傾く(左へ)、倒れた"""
    out = []
    for i, deg in enumerate((0, 28, 62, 90)):
        c = Px(40, 40)
        c.rect(12, 14, 16, 22, "#6f8a96")
        for x in (15, 19, 23):
            c.rect(x, 17, 1, 17, "#55707c")
        c.rect(12, 14, 3, 22, "#93acb6")
        c.rect(10, 11, 20, 4, "#8aa4ae")
        c.rect(17, 9, 6, 2, "#55707c")
        if i == 3:
            c.rect(12, 14, 16, 4, "#2f3b42")
            c.rect(10, 11, 20, 4, (0, 0, 0, 0))
            c.rect(17, 9, 6, 2, (0, 0, 0, 0))
        c.shade()
        im = c.im.rotate(deg, resample=0, center=(12, 36), translate=(8 * (deg / 90.0) + 0, 0))
        p = Px(40, 32)
        p.im.paste(im, (0, -6), im)
        p.outline()
        if i == 3:
            for x, y, col in ((2, 27, "#e6d9b8"), (5, 25, "#c0453c"), (1, 29, "#7bab5a"), (33, 28, "#8aa4ae")):
                p.rect(x, y, 4, 3, col)
        out.append(p)
    sheet(out, "sprites/trash.png")


def items():
    """20x16。チキン、シャケ、キャットフード"""
    a = Px(20, 16)
    a.limb([(4, 12), (9, 8)], "#fbf1dc", 1)
    a.rect(2, 11, 3, 3, "#fbf1dc")
    a.oval(12, 7, 5.5, 4.5, "#c9772e")
    a.specks(8, 4, 8, 6, "#f0b060", 9, random.Random(2))
    a.poly([(15, 2), (19, 2), (18, 7), (15, 6)], (0, 0, 0, 0))
    b = Px(20, 16)
    b.poly([(2, 5), (15, 2), (18, 7), (15, 13), (3, 12)], "#f58560")
    b.line([(2, 12), (15, 13)], "#8e9aa8", 2)
    for x in (5, 9, 13):
        b.line([(x, 5), (x + 2, 8), (x, 11)], "#ffd2ba")
    c = Px(20, 16)
    c.rect(2, 5, 16, 9, "#4a86c8")
    c.oval(9.5, 5, 8, 2.5, "#a86a3c")
    c.specks(4, 4, 12, 3, "#d29a60", 8, random.Random(4))
    c.poly([(9, 8), (6, 10), (9, 12), (13, 10)], WHITE)
    c.poly([(12, 10), (15, 8), (15, 12)], WHITE)
    sheet([x.shade(.15, .2).outline() for x in (a, b, c)], "sprites/items.png")


def post():
    """チェックポイントの丸ポスト。24x44。消灯・点灯"""
    out = []
    for on in (0, 1):
        p = Px(24, 44)
        red = "#d8343c" if on else "#8d5a5e"
        p.rect(5, 15, 14, 27, red)
        p.oval(11.5, 14, 8.5, 5, red)
        p.oval(11.5, 9, 4, 3, red)
        p.rect(4, 40, 16, 3, "#5b5563")
        p.rect(6, 17, 3, 22, mix(red, "#ffffff", .25))
        p.rect(7, 20, 10, 2, INK)
        p.rect(8, 26, 8, 6, "#fff6df" if on else "#c9bfae")
        p.line([(10, 28), (14, 28)], red)
        p.line([(12, 28), (12, 31)], red)
        p.shade().outline()
        if on:
            for x, y in ((1, 6), (21, 4), (2, 18), (22, 20)):
                p.line([(x - 1, y), (x + 1, y)], "#ffe88a")
                p.line([(x, y - 1), (x, y + 1)], "#ffe88a")
        out.append(p)
    sheet(out, "sprites/checkpoint.png")


def goal():
    """ゴールの道しるべ 56x64(ステージ1〜4)と、おばあさんの家 144x120(ステージ5)"""
    p = Px(56, 64)
    p.rect(25, 12, 6, 50, "#8a5c3a")
    p.poly([(6, 14), (44, 14), (52, 22), (44, 30), (6, 30)], "#f3dfae")
    p.poly([(12, 36), (44, 36), (44, 46), (12, 46)], "#d9b87a")
    p.shade()
    envelope(p, 12, 19)
    for i in range(3):
        p.line([(26 + i * 6, 19), (29 + i * 6, 22), (26 + i * 6, 25)], "#d93a42")
    p.oval(20, 41, 2.5, 2, INK)
    for dx, dy in ((-3, -3), (0, -4), (3, -3)):
        p.dot(20 + dx, 41 + dy + 1, INK)
    p.outline().save("sprites/goal.png")

    h = Px(144, 120)
    h.rect(14, 50, 112, 68, "#cbb08a")
    for x in range(14, 126, 14):
        h.rect(x, 50, 2, 68, "#7b5438")
    h.rect(14, 84, 112, 2, "#7b5438")
    h.poly([(0, 54), (22, 18), (118, 18), (140, 54)], "#4d5878")
    for i in range(5):
        y = 20 + i * 7
        h.line([(21 - i * 4.4, y), (119 + i * 4.4, y)], "#6d7a9e")
    h.rect(18, 13, 104, 6, "#39415c")
    for x in (26, 88):  # あかりのついた障子
        h.rect(x, 60, 30, 22, "#ffd97e")
        for k in range(1, 3):
            h.rect(x + k * 10, 60, 1, 22, "#a8743c")
        h.rect(x, 70, 30, 1, "#a8743c")
    h.rect(58, 62, 28, 56, "#5b3f2c")
    h.rect(61, 66, 10, 50, "#ffe6a0")
    h.rect(73, 66, 10, 50, "#ffe6a0")
    for y in range(72, 116, 9):
        h.rect(61, y, 22, 1, "#a8743c")
    h.poly([(50, 62), (56, 52), (88, 52), (94, 62)], "#39415c")
    h.shade(.1, .1).outline()
    h.rect(96, 92, 14, 10, "#d8343c")  # 赤い郵便受け
    h.rect(98, 95, 10, 2, INK)
    h.save("sprites/goal_house.png")


def paper():
    """画面をさえぎる新聞紙・洗濯物。112x88を各2コマ"""
    out = []
    for k in range(2):
        p = Px(112, 88)
        s = 6 if k else -4
        pts = [(6, 14 + s), (58, 8 - s), (106, 16 + s), (102, 78 - s), (54, 82 + s), (10, 74 - s)]
        p.poly(pts, "#e9e3d3")
        p.poly([(58, 8 - s), (106, 16 + s), (102, 78 - s), (54, 82 + s)], "#d9d1be")
        p.rect(16, 20 + s // 2, 34, 6, "#4a4650")
        for y in range(32, 70, 4):
            for x0, w in ((16, 16), (35, 16), (64, 15), (82, 16)):
                p.rect(x0, y + (s // 2 if x0 < 58 else -s // 2), w - (y * 7 + x0) % 5, 1, "#8f8a88")
        p.rect(64, 24, 32, 18, "#a39d98")
        p.oval(80, 34, 7, 6, "#6f6a70")
        out.append(p.outline("#6b6258"))
    sheet(out, "sprites/newspaper.png")
    out = []
    for k in range(2):
        p = Px(112, 88)
        s = 5 if k else -5
        body = "#f4f7fb"
        p.poly([(34, 10), (78, 10), (82 + s, 82), (30 + s, 80)], body)
        p.poly([(34, 10), (4, 30 + s), (14, 46 + s), (36, 32)], body)
        p.poly([(78, 10), (108, 30 - s), (98, 46 - s), (76, 32)], body)
        p.poly([(46, 10), (66, 10), (56, 22)], "#b9c6d8")
        for y in range(28, 80, 8):
            p.line([(33 + s * y / 80, y), (79 + s * y / 80, y)], "#6fa8dc", 2)
        p.line([(48 + s, 40), (46 + s, 80)], "#cfd9e6")
        p.line([(68, 34), (70 + s, 80)], "#cfd9e6")
        out.append(p.outline("#5c708c"))
    sheet(out, "sprites/laundry.png")


def snow_things():
    """雪の木 72x104(雪あり・ゆれる・落ちた後)、雪のかたまり 32x24、くだけた雪 32x24×3"""
    out = []
    for i in range(3):
        p = Px(72, 104)
        dx = 2 if i == 1 else 0
        p.rect(32, 60, 8, 42, "#6a4c3c")
        p.limb([(36, 66), (52, 58)], "#6a4c3c", 1.5)
        for y, w in ((84, 24), (66, 27), (46, 24), (28, 17)):
            p.poly([(36 - w + dx, y), (36 + dx, y - 26), (36 + w + dx, y)], "#3f6b60")
            if i < 2:
                p.poly([(36 - w + dx - 1, y - 1), (36 + dx, y - 27), (36 + w + dx + 1, y - 1), (36 + w * .5 + dx, y - 5), (36 + dx, y - 2), (36 - w * .5 + dx, y - 6)], "#f2f8ff")
            else:
                p.poly([(36 - 6, y - 19), (36, y - 27), (36 + 6, y - 19)], "#f2f8ff")
        p.shade()
        out.append(p.outline("#3a4a60"))
    sheet(out, "sprites/snow_tree.png")
    c = Px(32, 24)
    for x, y, r in ((10, 13, 8), (20, 12, 9), (15, 9, 8), (25, 15, 5)):
        c.oval(x, y, r, r, "#eef6ff")
    c.oval(17, 19, 11, 3, "#b7cbe6")
    c.outline().save("sprites/snow_clump.png")
    out = []
    for i in range(3):
        p = Px(48, 24)
        r = random.Random(i)
        for k in range(12 - i * 3):
            p.oval(24 + (r.random() - .5) * (24 + i * 18), 21 - r.random() * (8 + i * 5), 4 - i, 4 - i, "#eef6ff" if k % 3 else "#c4d6ee")
        out.append(p)
    sheet(out, "sprites/snow_puff.png")


def car():
    """奥から手前へ来る車。96x84を8コマ(小→大)。タイヤの下がy=80"""
    big = Px(96, 84)
    b = "#d8453f"
    big.rect(16, 66, 14, 14, "#26222e")
    big.rect(66, 66, 14, 14, "#26222e")
    big.poly([(22, 34), (30, 12), (66, 12), (74, 34)], b)
    big.poly([(27, 33), (33, 16), (63, 16), (69, 33)], "#bfe3f2")
    big.poly([(33, 33), (39, 16), (46, 16), (40, 33)], "#e8f6fc")
    big.rect(11, 34, 74, 34, b)
    big.rect(11, 34, 74, 4, "#ee7a6c")
    big.rect(30, 44, 36, 10, "#4a4456")
    for x in range(33, 65, 4):
        big.rect(x, 45, 1, 8, "#77708a")
    big.rect(8, 60, 80, 8, "#c9c6d2")
    big.rect(39, 59, 18, 7, "#fffbe8")
    for x in (20, 75):
        big.oval(x, 48, 7, 6, "#fff6c0")
        big.oval(x, 48, 4, 3.5, WHITE)
    big.rect(5, 30, 7, 5, b)
    big.rect(84, 30, 7, 5, b)
    big.shade(.15, .12).outline()
    out = []
    for i in range(8):
        s = [.2, .27, .36, .47, .6, .75, .9, 1][i]
        im = big.im.resize((max(1, round(96 * s)), max(1, round(84 * s))), 0 if s > .55 else 4)
        p = Px(96, 84)
        if s <= .55:  # 小さい時は、輪郭を引き直す
            im.putalpha(im.getchannel("A").point(lambda v: 255 if v > 110 else 0))
        p.im.paste(im, (48 - im.width // 2, 82 - round(80 * s) - 2), im)
        out.append(p)
    sheet(out, "sprites/car.png")


def signal():
    """歩行者用信号 20x64。青(進め)、青の点滅(消えた瞬間)、赤(止まれ)"""
    out = []
    for i in range(3):
        p = Px(20, 64)
        p.rect(8, 26, 3, 38, "#8b8a99")
        p.rect(2, 2, 15, 26, "#3a3c4c")
        p.shade().outline()
        p.rect(4, 4, 11, 10, "#ff4a46" if i == 2 else "#4a2a30")
        p.rect(4, 16, 11, 10, "#38e08a" if i == 0 else "#234a3c")
        red = WHITE if i == 2 else "#6a3a40"
        p.rect(9, 5, 2, 2, red)
        p.rect(8, 7, 4, 4, red)
        p.rect(8, 11, 1, 2, red)
        p.rect(11, 11, 1, 2, red)
        g = WHITE if i == 0 else "#2f6350"
        p.rect(9, 17, 2, 2, g)
        p.line([(7, 21), (12, 19)], g)
        p.rect(9, 19, 2, 3, g)
        p.line([(9, 22), (7, 24)], g)
        p.line([(10, 22), (12, 24)], g)
        out.append(p)
    sheet(out, "sprites/signal.png")


def small():
    """石・影・案内板・街灯・手応えのエフェクト"""
    s = Px(12, 12)
    s.oval(5.5, 5.5, 3.6, 3.2, "#a3a0ac")
    s.shade(.25, .35).outline().save("sprites/stone.png")
    m = Px(24, 8)
    m.oval(11.5, 3.5, 11, 3.4, (180, 40, 40, 150))
    m.oval(11.5, 3.5, 8, 2, (255, 210, 120, 190))
    m.save("sprites/landing_mark.png")
    b = Px(32, 32)
    b.rect(14, 16, 4, 15, "#7b5438")
    b.rect(3, 4, 26, 15, "#e9cf96")
    b.shade()
    for y in (8, 11, 14):
        b.rect(7, y, 18 if y != 14 else 11, 1, "#7b5438")
    b.outline().save("sprites/board.png")
    lamp = Px(40, 112)
    lamp.rect(8, 16, 3, 94, "#59607a")
    lamp.rect(6, 104, 7, 6, "#454b62")
    lamp.limb([(9, 17), (13, 10), (24, 9)], "#59607a", 1)
    lamp.poly([(18, 9), (32, 9), (35, 14), (15, 14)], "#59607a")
    lamp.shade()
    lamp.rect(18, 14, 14, 3, "#fff2b8")
    lamp.outline().save("sprites/lamp.png")
    out = []
    for i in range(4):  # 被弾の星: 明るい色と暗い色を混ぜ、どんな背景でも見えるようにする
        p = Px(48, 48)
        r1, r2 = [(12, 5), (22, 8), (23, 13), (23, 19)][i]
        pts = [(23.5 + (r1 if k % 2 == 0 else r2) * math.cos(k * math.pi / 8 + i * .2),
                23.5 + (r1 if k % 2 == 0 else r2) * math.sin(k * math.pi / 8 + i * .2)) for k in range(16)]
        if i < 2:
            p.poly(pts, "#fff3a8")
            p.oval(23.5, 23.5, r2 * .8, r2 * .8, WHITE)
            p.outline("#c8302c")
        else:
            for k in range(0, 16, 2):
                a = k * math.pi / 8 + .2
                p.line([(23.5 + r2 * math.cos(a), 23.5 + r2 * math.sin(a)), (23.5 + r1 * math.cos(a), 23.5 + r1 * math.sin(a))], "#ffcf5a" if i == 2 else "#c8302c", 3 - (i - 1))
        out.append(p)
    sheet(out, "sprites/hit.png")
    out = []
    for i in range(4):
        p = Px(24, 16)
        for x, y in ((6, 11), (12, 9), (18, 11)):
            p.oval(x + (x - 12) * i * .25, y - i, 4 - i, 3.6 - i, "#f3ecdf" if x != 12 else "#d9cebd")
        out.append(p)
    sheet(out, "sprites/dust.png")
    out = []
    for i in range(4):
        p = Px(24, 24)
        r = (3, 7, 10, 11)[i]
        for k in range(4):
            a = k * math.pi / 2 + i * .3
            x, y = 11.5 + r * math.cos(a), 11.5 + r * math.sin(a)
            q = 3 - i if i < 3 else 0
            p.line([(x - q, y), (x + q, y)], "#fff0a0")
            p.line([(x, y - q), (x, y + q)], "#fff0a0")
        out.append(p)
    sheet(out, "sprites/sparkle.png")
    out = []
    for k, col in enumerate(("#8fb552", "#d79a3c", "#c56a3a")):
        p = Px(8, 8)
        p.poly([(1, 5), (4, 1), (7, 3), (4, 6)], col)
        p.line([(1, 6), (5, 3)], mix(col, INK, .4))
        out.append(p)
    sheet(out, "sprites/leaf.png")
    g = Px(128, 128)  # あかり(白い円。中心ほど明るい)
    import numpy as np
    yy, xx = np.mgrid[0:128, 0:128]
    d = np.hypot(xx - 63.5, yy - 63.5) / 64
    v = np.clip((1 - d) * 1.7, 0, 1)
    v = np.floor(v * 6 + .0) / 6
    a = np.dstack([v * 255] * 3 + [np.full_like(v, 255)])
    g._put(a)
    g.save("sprites/light.png")


if __name__ == "__main__":
    dog(), kid(), crow(), adult(True), adult(False), shout(), trash(), items(), post(), goal(), paper(), snow_things(), car(), signal(), small()
