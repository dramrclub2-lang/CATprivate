"""主役の猫。1コマ40x32、足の裏はy=30。上の段=手紙あり、下の段=手紙なし。
並び: 待機4、走る6、上昇1、落下1、ダッシュ4、被弾1、強制停止2"""
import math

from px import INK, Px, sheet

FUR, FUR_D, CREAM, STRIPE = "#f2a04a", "#cf7a34", "#fff1d8", "#b8602a"
SCARF, SCARF_D, PINK = "#d93a42", "#a02438", "#f08a8a"


def envelope(p, x, y):
    p.rect(x, y, 9, 6, "#fffdf2")
    p.line([(x, y), (x + 4, y + 3), (x + 8, y)], "#c4b89c")
    p.rect(x, y + 5, 9, 1, "#d8cdb4")
    p.rect(x + 4, y + 2, 2, 2, SCARF)


def cat(legs, tail, body, head, letter, eye="open", stretch=0, ears=0, scarf=0):
    """legsは足先の(x,y)。奥の後ろ足・奥の前足・手前の後ろ足・手前の前足の順"""
    (bx, by), (hx, hy) = body, head
    p = Px(40, 32)
    p.limb(tail, FUR_D, 1)
    p.limb(tail[-2:], CREAM, 1)

    def leg(i, near):
        fx, fy = legs[i]
        sx = bx + (6 + stretch if i % 2 else -6 - stretch)
        knee = ((sx + fx) / 2 + (1 if i % 2 else -1), (by + 2 + fy) / 2)
        p.limb([(sx, by + 2), knee, (fx, fy - 1)], FUR if near else FUR_D, 1.5 if near else 1)
        p.rect(fx - 1, fy - 1, 3, 2, CREAM if near else "#dcc8a8")

    leg(0, False)
    leg(1, False)
    p.oval(bx, by, 9.5 + stretch, 5, FUR)
    p.oval(bx + 1, by + 3, 7 + stretch, 2.2, CREAM)
    for s in (-6, -2, 2):
        p.line([(bx + s, by - 5), (bx + s - 1, by - 2)], STRIPE)
    leg(2, True)
    leg(3, True)
    p.limb([(bx + 7 + stretch, by - 1), (hx - 1, hy + 2)], FUR, 2.5)
    p.limb([(hx - 5, hy + 5), (hx - 9, hy + 4 + scarf), (hx - 13, hy + 5 - scarf)], SCARF_D, 1)
    p.limb([(hx - 5, hy + 4), (hx - 1, hy + 6)], SCARF, 1.5)
    p.oval(hx, hy, 6.3, 5.4, FUR)
    p.poly([(hx - 5, hy - 3), (hx - 5 - ears, hy - 9 + ears), (hx - 1, hy - 5)], FUR)
    p.poly([(hx + 1, hy - 5), (hx + 4 - ears, hy - 9 + ears), (hx + 5, hy - 3)], FUR)
    p.dot(hx - 4, hy - 6 + ears, PINK)
    p.dot(hx + 3, hy - 6 + ears, PINK)
    p.line([(hx - 1, hy - 5), (hx - 1, hy - 3)], STRIPE)
    p.line([(hx + 1, hy - 5), (hx + 1, hy - 4)], STRIPE)
    p.oval(hx + 3, hy + 2.5, 3.4, 2.3, CREAM)
    p.shade(.14, .18)
    p.dot(hx + 6, hy + 1, PINK)
    if eye == "open":
        p.rect(hx + 2, hy - 2, 2, 3, INK)
        p.dot(hx + 2, hy - 2, "#ffffff")
        p.rect(hx - 2, hy - 2, 1, 3, INK)
    elif eye == "shut":
        p.line([(hx + 1, hy), (hx + 3, hy)], INK)
        p.line([(hx - 3, hy), (hx - 2, hy)], INK)
    elif eye == "hurt":
        p.line([(hx + 3, hy - 2), (hx + 1, hy - 1), (hx + 3, hy)], INK)
        p.line([(hx - 3, hy - 2), (hx - 2, hy - 1), (hx - 3, hy)], INK)
    else:  # びっくり
        p.rect(hx + 1, hy - 3, 4, 4, "#ffffff")
        p.dot(hx + 3, hy - 1, INK)
        p.rect(hx - 4, hy - 3, 3, 4, "#ffffff")
        p.dot(hx - 3, hy - 1, INK)
    p.outline()
    if letter:
        q = Px(40, 32)
        envelope(q, min(hx + 2, 30), hy + 3)
        p.paste(q.outline())
    return p


def frames(letter):
    out = []
    stand = [(13, 30), (24, 30), (10, 30), (21, 30)]
    for i in range(4):
        b = (0, 0, 1, 1)[i]
        tail = [(8, 18 + b), (4, 15), (3 + i % 2, 9), (5 + i % 2, 6)]
        out.append(cat(stand, tail, (17, 20 + b), (28, 13 + b), letter, "shut" if i == 3 else "open"))
    for i in range(6):
        a = i / 6 * 2 * math.pi

        def foot(cx, ph):
            return cx + 6 * math.cos(a + ph), 30 - max(0, 4 * math.sin(a + ph))
        b = round(math.sin(2 * a))
        out.append(cat([foot(11, .6), foot(23, 3.6), foot(10, 0), foot(22, 3)], [(8, 17 + b), (4, 15), (1, 12 + b * 2)],
                       (17, 19 + b), (28, 12 + b), letter, scarf=b))
    out.append(cat([(8, 27), (28, 20), (5, 28), (26, 22)], [(8, 20), (4, 23), (2, 27)], (17, 18), (28, 10), letter, scarf=1))
    out.append(cat([(10, 23), (28, 27), (8, 24), (25, 28)], [(8, 16), (5, 10), (4, 5)], (17, 17), (28, 13), letter, scarf=-2))
    gallop = [[(3, 27), (32, 27), (1, 28), (30, 28)], [(9, 30), (25, 30), (6, 30), (22, 30)],
              [(17, 30), (18, 30), (15, 30), (20, 30)], [(8, 29), (27, 29), (5, 30), (25, 29)]]
    for i in range(4):
        b = (0, 1, 0, -1)[i]
        out.append(cat(gallop[i], [(7, 19 + b), (3, 18), (0, 17 + b)], (17, 20 + b), (28, 15 + b), letter, stretch=1, ears=2, scarf=b))
    out.append(cat([(9, 25), (30, 22), (5, 27), (28, 26)], [(8, 17), (4, 11), (6, 5)], (17, 20), (25, 11), letter, "hurt", ears=2, scarf=-2))
    for i in range(2):
        c = cat(stand, [(8, 17), (5 + i, 11), (6 - i, 5), (6, 2)], (17, 18 + i), (27, 12 + i), letter, "shock", ears=2)
        for x in (10, 14, 18):
            c.line([(x, 12 + i), (x - 1, 10 + i)], INK)
        out.append(c)
    return out


if __name__ == "__main__":
    sheet(frames(True) + frames(False), "sprites/cat.png", 2)
    letter = Px(12, 10)
    envelope(letter, 1, 2)
    letter.outline().save("sprites/letter.png")
