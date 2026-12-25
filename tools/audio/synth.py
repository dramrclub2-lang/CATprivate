"""ゲームの音を、すべて計算で作る道具。素材は使わない(権利の心配がない)。"""
import os
import subprocess

import numpy as np
from scipy.signal import butter, lfilter

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets")
RNG = np.random.default_rng(7)
NOTE = {n: i for i, n in enumerate("C C# D D# E F F# G G# A A# B".split())}


def hz(name):
    """'A4' → 440.0"""
    return 440.0 * 2 ** ((NOTE[name[:-1]] - 9) / 12 + int(name[-1]) - 4)


def t_(sec):
    return np.arange(int(sec * SR)) / SR


def env(n, a=.005, d=.08, s=.6, r=.05):
    e = np.full(n, float(s))
    na, nd, nr = int(a * SR), int(d * SR), int(r * SR)
    k = min(na, n)
    e[:k] = np.linspace(0, 1, k)
    k2 = min(nd, max(0, n - na))
    e[na:na + k2] = np.linspace(1, s, nd)[:k2] if nd else s
    nr = min(nr, n)
    e[n - nr:] *= np.linspace(1, 0, nr)
    return e


def filt(x, lo=None, hi=None, order=2):
    if lo:
        b, a = butter(order, lo / (SR / 2), "high")
        x = lfilter(b, a, x)
    if hi:
        b, a = butter(order, min(hi / (SR / 2), .99), "low")
        x = lfilter(b, a, x)
    return x


def phase(f, n):
    return np.cumsum(np.broadcast_to(f, n)) / SR


def pluck(f, sec):
    """弦をはじく音(ギターや琴)"""
    n = int(sec * SR)
    p = max(2, int(SR / f))
    b, a = [1.0], np.zeros(p + 2)
    a[0], a[p], a[p + 1] = 1, -.498, -.498
    x = np.zeros(n)
    x[:p] = RNG.uniform(-1, 1, p)[:n]
    y = lfilter(b, a, filt(x, hi=5200))
    return y / (np.abs(y).max() + 1e-9) * env(n, .001, .01, 1, .06)


def voice(kind, f, sec):
    n = int(sec * SR)
    t = np.arange(n) / SR
    if kind == "pluck":
        return pluck(f, sec)
    if kind == "bell":  # 鉄琴・オルゴール
        y = np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 3.0 * t) * np.exp(-t * 9) + .25 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 18)
        return y * np.exp(-t * 3.2) * env(n, .002, .01, 1, .04) * .6
    if kind == "flute":
        v = 1 + .006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 4)
        ph = phase(f * v, n)
        y = np.sin(2 * np.pi * ph) + .28 * np.sin(4 * np.pi * ph) + .1 * np.sin(6 * np.pi * ph)
        return (y + filt(RNG.normal(0, .06, n), 1500, 6000)) * env(n, .04, .08, .85, .08) * .6
    if kind == "square":
        ph = phase(f, n)
        y = sum(np.sin(2 * np.pi * k * ph) / k * np.sin(np.pi * k * .3) for k in range(1, 12) if k * f < 12000)
        return y * env(n, .004, .1, .55, .04) * .6
    if kind == "bass":
        ph = phase(f, n)
        y = np.sin(2 * np.pi * ph) + .35 * np.sin(4 * np.pi * ph) + .12 * np.sin(6 * np.pi * ph)
        return y * env(n, .006, .15, .7, .05) * .8
    if kind == "pad":
        y = sum(np.sin(2 * np.pi * phase(f * d, n) + i) + .3 * np.sin(4 * np.pi * phase(f * d, n)) for i, d in enumerate((.997, 1, 1.004)))
        return y * env(n, min(.35, sec * .3), .1, .9, min(.4, sec * .3)) * .22
    raise ValueError(kind)


def drum(kind):
    if kind == "kick":
        t = t_(.2)
        return np.sin(2 * np.pi * (52 * t + 9 * (1 - np.exp(-t * 28)))) * np.exp(-t * 16)
    if kind == "snare":
        t = t_(.18)
        return (filt(RNG.normal(0, 1, len(t)), 1200, 8000) * np.exp(-t * 24) + .5 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30)) * .6
    if kind == "hat":
        t = t_(.06)
        return filt(RNG.normal(0, 1, len(t)), 7000) * np.exp(-t * 70) * .5
    if kind == "wood":
        t = t_(.08)
        return np.sin(2 * np.pi * 880 * t) * np.exp(-t * 55) * .7
    if kind == "sleigh":
        t = t_(.14)
        return sum(np.sin(2 * np.pi * f * t) for f in (4210, 5130, 6370, 7480)) * np.exp(-t * 26) * .16
    raise ValueError(kind)


class Song:
    """拍で書く楽譜。最後の余韻は、頭に重ねるので、つなぎ目なしで繰り返せる"""

    def __init__(self, bpm, beats):
        self.spb = 60 / bpm
        self.n = int(round(beats * self.spb * SR))
        self.buf = np.zeros((self.n, 2))

    def add(self, x, beat, vol=1.0, pan=0.0):
        i = int(beat * self.spb * SR) % self.n
        idx = (i + np.arange(len(x))) % self.n
        np.add.at(self.buf[:, 0], idx, x * vol * (1 - max(0, pan)))
        np.add.at(self.buf[:, 1], idx, x * vol * (1 + min(0, pan)))

    def melody(self, kind, text, start=0, vol=.3, pan=0, oct_=0, gate=.92):
        """'C4:1 E4:.5 -:1' の形。数字は拍の長さ、-は休み"""
        b = start
        for tok in text.split():
            name, ln = tok.split(":")
            ln = float(ln)
            if name != "-":
                self.add(voice(kind, hz(name) * 2 ** oct_, ln * self.spb * gate + (.25 if kind in ("bell", "pluck") else 0)), b, vol, pan)
            b += ln
        return b

    def beat(self, kind, pattern, start, end, step=.5, vol=.3, pan=0):
        s = drum(kind)
        i, b = 0, start
        while b < end - 1e-6:
            ch = pattern[i % len(pattern)]
            if ch != ".":
                self.add(s, b, vol * (1 if ch == "x" else .5), pan)
            b += step
            i += 1

    def save(self, name, room=.16, loud=.5, quality=4):
        y = self.buf.copy()
        for d, g in ((.031, .5), (.047, .4), (.083, .3), (.127, .2)):  # うすい響き
            y += np.roll(self.buf[:, ::-1], int(d * SR), 0) * g * room
        y -= y.mean(0)
        rms = np.sqrt((y ** 2).mean())
        y = np.tanh(y / rms * .13 * (loud / .5)) * .95
        write(f"bgm/{name}", y, quality)


def write(rel, y, quality=4):
    out = os.path.join(ROOT, rel + ".ogg")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    y = np.clip(y, -1, 1)
    ch = 1 if y.ndim == 1 else 2
    raw = (y * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", str(ch), "-i", "-", "-c:a", "libvorbis", "-q:a", str(quality), "-map_metadata", "-1", out], input=raw, check=True)
