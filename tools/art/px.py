"""ドット絵を描くための小さな道具箱。座標はすべて原寸(1ドット=1ピクセル)。"""
import os

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets")
INK = "#2a2030"  # 輪郭の色。当たるものは、必ずこの色でふちどる


def rgb(h, a=255):
    if not isinstance(h, str):
        return h
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3)) + (255,)


class Px:
    def __init__(self, w, h, bg=None):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), rgb(bg) if bg else (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def _put(self, a):
        self.im = Image.fromarray(a.astype(np.uint8))
        self.d = ImageDraw.Draw(self.im)

    def dot(self, x, y, c):
        self.d.point((round(x), round(y)), rgb(c))

    def rect(self, x, y, w, h, c):
        if round(w) > 0 and round(h) > 0:
            x, y = round(x), round(y)
            self.d.rectangle((x, y, x + round(w) - 1, y + round(h) - 1), rgb(c))

    def oval(self, cx, cy, rx, ry, c):
        x0, x1 = max(0, int(cx - rx - 1)), min(self.w, int(cx + rx + 2))
        y0, y1 = max(0, int(cy - ry - 1)), min(self.h, int(cy + ry + 2))
        if x0 >= x1 or y0 >= y1:
            return
        yy, xx = np.mgrid[y0:y1, x0:x1]
        m = ((xx - cx) / max(rx, .1)) ** 2 + ((yy - cy) / max(ry, .1)) ** 2 <= 1.0
        self.im.paste(rgb(c), (x0, y0, x1, y1), Image.fromarray((m * 255).astype(np.uint8)))

    def poly(self, pts, c):
        self.d.polygon([(round(x), round(y)) for x, y in pts], rgb(c))

    def line(self, pts, c, w=1):
        self.d.line([(round(x), round(y)) for x, y in pts], rgb(c), w)

    def limb(self, pts, c, r=1.0):
        """太さ2rの折れ線(足・しっぽ・腕)"""
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) * 2))
            for i in range(n + 1):
                x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
                if r <= .6:
                    self.dot(x, y, c)
                else:
                    self.rect(round(x - r + .5), round(y - r + .5), 2 * r, 2 * r, c)

    def paste(self, other, x=0, y=0, flip=False):
        im = other.im if isinstance(other, Px) else other
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        self.im.paste(im, (round(x), round(y)), im)

    def outline(self, c=INK):
        a = np.array(self.im)
        m = a[..., 3] > 0
        p = np.pad(m, 1)
        near = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        a[near & ~m] = rgb(c)
        self._put(a)
        return self

    def shade(self, dark=.18, light=.12):
        """下のふちを暗く、上のふちを明るくして丸みを出す"""
        a = np.array(self.im).astype(float)
        m = a[..., 3] > 0
        below = np.zeros_like(m)
        below[:-2] = m[2:]
        above = np.zeros_like(m)
        above[1:] = m[:-1]
        a[m & ~below, :3] *= 1 - dark
        t = m & ~above
        a[t, :3] += (255 - a[t, :3]) * light
        self._put(np.clip(a, 0, 255))
        return self

    def tint(self, c, t):
        """全体を色cへ寄せる(空気遠近・夜の色など)"""
        a = np.array(self.im).astype(float)
        a[..., :3] += (np.array(rgb(c)[:3]) - a[..., :3]) * t
        self._put(np.clip(a, 0, 255))
        return self

    def grad(self, y0, y1, stops):
        """縦のグラデーション。網かけ(ディザ)で、色の段をなじませる"""
        bayer = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
        a = np.array(self.im)
        cols = np.array([rgb(s) for s in stops])
        yy, xx = np.mgrid[max(0, y0):min(self.h, y1), 0:self.w]
        t = (yy - y0) / max(1, y1 - y0 - 1) * (len(stops) - 1)
        i = np.clip((t + bayer[yy % 4, xx % 4]).astype(int), 0, len(stops) - 1)
        a[yy, xx] = cols[i]
        self._put(a)

    def specks(self, x, y, w, h, c, n, rnd):
        for _ in range(n):
            self.dot(x + rnd.randrange(int(w)), y + rnd.randrange(int(h)), c)

    def save(self, rel):
        p = os.path.join(ROOT, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        self.im.save(p)


def sheet(frames, rel, rows=1):
    w, h = frames[0].w, frames[0].h
    n = len(frames) // rows
    s = Px(w * n, h * rows)
    for i, f in enumerate(frames):
        s.im.paste(f.im, ((i % n) * w, (i // n) * h))
    s.save(rel)


def preview(paths, out, scale=3, width=480, bg=(120, 165, 185, 255)):
    """確認用: 何枚かの絵を並べて、拡大した1枚にする"""
    ims = [Image.open(p if os.path.isabs(p) else os.path.join(ROOT, p)).convert("RGBA") for p in paths]
    rows, x, y, rh = [], 0, 0, 0
    for im in ims:
        im = im.crop((0, 0, min(im.width, width), im.height))
        if x + im.width > width:
            x, y, rh = 0, y + rh + 2, 0
        rows.append((im, x, y))
        x, rh = x + im.width + 2, max(rh, im.height)
    o = Image.new("RGBA", (width, y + rh), bg)
    for im, x, y in rows:
        o.alpha_composite(im, (x, y))
    o.convert("RGB").resize((o.width * scale, o.height * scale), 0).save(out)
