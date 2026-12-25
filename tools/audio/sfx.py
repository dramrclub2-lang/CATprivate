"""効果音。大事な音ほど大きく、出だしを強く、響きは短く(Sakurai-skill 032・165)。
音量の順: ゲームオーバー・車 > 被弾 > 手紙 > 敵の予告 > ジャンプ > 足音・環境音"""
import numpy as np

from synth import RNG, SR, env, filt, hz, phase, t_, voice, write


def sweep(f0, f1, sec, curve=1.0):
    n = int(sec * SR)
    return phase(f0 + (f1 - f0) * np.linspace(0, 1, n) ** curve, n)


def noise(sec, lo=None, hi=None):
    return filt(RNG.normal(0, 1, int(sec * SR)), lo, hi)


def norm(x, peak):
    return x / (np.abs(x).max() + 1e-9) * peak


def seq(kind, notes, step, peak, tail=.4):
    n = int((len(notes) * step + tail) * SR)
    y = np.zeros(n)
    for i, nt in enumerate(notes):
        for k in nt.split("+"):
            v = voice(kind, hz(k), step + tail)
            a = int(i * step * SR)
            y[a:a + len(v)] += v[:n - a]
    return norm(y, peak)


def sq(p, d=.25):
    return np.where(p % 1 < d, 1.0, -1.0)


def save(name, x):
    x = np.asarray(x, float)
    k = min(len(x), int(.006 * SR))
    x[-k:] *= np.linspace(1, 0, k)
    write(f"se/{name}", x, 5)


def meow(f0, f1, f2, sec):
    """猫の声: 高さの山と、口の開き(共鳴)の動きで作る"""
    n = int(sec * SR)
    u = np.linspace(0, 1, n)
    f = np.interp(u, [0, .3, 1], [f0, f1, f2]) * (1 + .01 * np.sin(2 * np.pi * 6 * u * sec))
    ph = phase(f, n)
    form = np.interp(u, [0, .35, 1], [900, 1700, 800])
    y = np.zeros(n)
    for k in range(1, 16):
        y += np.sin(2 * np.pi * k * ph) * (np.exp(-((k * f - form) / 550) ** 2) + .35 * np.exp(-((k * f - 2900) / 600) ** 2) + .12 / k)
    return y * env(n, .04, .1, .8, .12)


def main():
    t = t_(.16)
    save("jump", norm(np.sin(2 * np.pi * sweep(330, 760, .16, .6)) * np.exp(-t * 14) + .2 * noise(.16, 2000) * np.exp(-t * 40), .32))
    t = t_(.22)
    save("dash_jump", norm(np.sin(2 * np.pi * sweep(300, 980, .22, .6)) * np.exp(-t * 10) + .5 * noise(.22, 900, 5000) * np.exp(-t * 14), .4))
    t = t_(.05)
    for i in range(3):  # 足音は3種類。同じ音の連続を避ける
        save(f"step_{i + 1}", norm(noise(.05, 300 + i * 90, 1500 + i * 300) * np.exp(-t * 90), .1))
    t = t_(.09)
    save("land", norm(noise(.09, 80, 900) * np.exp(-t * 50), .22))
    t = t_(.3)
    hit = sq(sweep(420, 70, .3, .5), .4) * np.exp(-t * 13) + 1.4 * noise(.3, 200, 5000) * np.exp(-t * 26) + 1.2 * np.sin(2 * np.pi * sweep(150, 45, .3)) * np.exp(-t * 11)
    save("hit", norm(np.tanh(hit * 1.4), .85))
    save("meow_hurt", norm(meow(700, 1150, 620, .34), .5))
    save("meow_happy", norm(meow(520, 760, 600, .5), .42))
    save("letter_drop", seq("bell", ["E5", "C5", "G#4"], .07, .5, .25))
    save("letter_get", seq("bell", ["C5", "E5", "G5", "C6"], .055, .6, .4))
    save("tick", seq("bell", ["A5"], .05, .34, .12))
    save("tick_fast", seq("bell", ["E6"], .04, .46, .1))
    save("letter_lost", norm(noise(1.1, 300, 2600) * np.sin(np.linspace(0, np.pi, int(1.1 * SR))) ** 2 * (1 + .5 * np.sin(2 * np.pi * 3 * t_(1.1))), .5))
    save("item", seq("bell", ["G5", "B5", "D6"], .05, .42, .3))
    save("item_big", seq("bell", ["G5", "B5", "D6", "G6"], .06, .5, .5))
    save("checkpoint", seq("bell", ["C5+E5", "G5+C6", "E6+G6"], .11, .6, .9))
    save("goal", seq("bell", ["C5+E5", "C5+E5", "C5+E5", "G5+C6", "E5+G5", "G5+C6+E6"], .13, .7, 1.4))
    save("game_over", norm(np.concatenate([seq("pluck", ["E4+B3", "D#4+A3", "D4+G#3", "C#4+G3"], .2, .8, 1.0)]), .75))
    # 予告の音
    t = t_(.3)
    b = sq(sweep(420, 260, .13, .5), .35) * env(int(.13 * SR), .004, .05, .7, .04)
    bark = np.concatenate([b, np.zeros(int(.05 * SR)), b])
    save("bark", norm(filt(bark + .4 * noise(len(bark) / SR, 400, 3000)[:len(bark)] * np.abs(bark), 200, 3400), .5))
    c = sq(sweep(720, 540, .2), .2) * (1 + .6 * sq(phase(88, int(.2 * SR)), .5)) * env(int(.2 * SR), .01, .05, .8, .06)
    save("caw", norm(filt(np.concatenate([c, np.zeros(int(.07 * SR)), c]), 600, 4200), .46))
    t = t_(.25)
    save("throw", norm(noise(.25, 700, 4000) * np.sin(np.linspace(0, np.pi, len(t))) ** 2, .36))
    save("stone_land", norm(noise(.12, 300, 2600) * np.exp(-t_(.12) * 45), .3))
    t = t_(.26)
    save("broom", norm(noise(.26, 500, 6500) * np.sin(np.linspace(0, np.pi, len(t)) ** .7) ** 3, .55))
    y = np.concatenate([meowless(180, .16), np.zeros(int(.03 * SR)), meowless(230, .3)])
    save("shout", norm(y, .62))
    y = sum(np.sin(2 * np.pi * f * t_(.55)) * np.exp(-t_(.55) * d) for f, d in ((523, 9), (1240, 14), (2110, 18), (3320, 24)))
    save("trash", norm(y + 1.3 * noise(.55, 800, 6000) * np.exp(-t_(.55) * 18), .55))
    save("trash_wobble", norm(sum(np.sin(2 * np.pi * f * t_(.12)) for f in (700, 1510)) * np.exp(-t_(.12) * 40), .32))
    save("rustle", norm(noise(.35, 2500, 9000) * (np.sin(2 * np.pi * 9 * t_(.35)) ** 2) * env(int(.35 * SR), .02, .1, .8, .1), .36))
    save("snow_fall", norm(noise(.4, 60, 1100) * np.exp(-t_(.4) * 12), .55))
    n = int(1.3 * SR)  # 近づく車
    u = np.linspace(0, 1, n)
    eng = sq(phase(70 + 50 * u ** 2, n), .4) * .5 + filt(RNG.normal(0, 1, n), 60, 900) * .9
    save("car_pass", norm(filt(eng, 50, 2400) * (u ** 2.2) * np.interp(u, [0, .92, 1], [1, 1, .0]), .8))
    h = sum(sq(phase(f, int(.32 * SR)), .3) for f in (392, 494)) * env(int(.32 * SR), .01, .05, .85, .05)
    save("horn", norm(filt(h, 250, 3600), .5))
    save("crash", norm(np.tanh(noise(.8, 60, 5000) * np.exp(-t_(.8) * 7) * 2 + 2 * np.sin(2 * np.pi * sweep(120, 35, .8)) * np.exp(-t_(.8) * 6)), .9))
    save("walk_signal", seq("bell", ["E6", "C6"], .12, .26, .15))
    save("paper", norm(noise(.5, 1500, 7000) * np.abs(np.sin(2 * np.pi * 6 * t_(.5))) * env(int(.5 * SR), .05, .1, .8, .2), .34))
    save("select", seq("bell", ["E5"], .03, .28, .1))
    save("decide", seq("bell", ["C5", "G5"], .06, .4, .25))
    save("cancel", seq("bell", ["G4", "D4"], .06, .32, .2))
    save("record", seq("bell", ["C6", "E6", "G6", "C6+E6+G6"], .09, .6, .9))
    # くり返す風の音(つなぎ目が出ないよう、周波数の側で作る)
    for name, lo, hi, peak, sec in (("wind_loop", 180, 900, .22, 6), ("blizzard_loop", 250, 2200, .6, 4)):
        n = sec * SR
        f = np.fft.rfftfreq(n, 1 / SR)
        spec = np.exp(1j * RNG.uniform(0, 2 * np.pi, len(f))) * ((f > lo) & (f < hi)) / np.sqrt(np.maximum(f, 1))
        w = np.fft.irfft(spec, n)
        u = np.arange(n) / n * 2 * np.pi
        write(f"se/{name}", norm(w * (1 + .45 * np.sin(u) + .25 * np.sin(3 * u + 1)), peak), 3)


def meowless(f, sec):
    """しかる声(言葉にはならない)"""
    n = int(sec * SR)
    u = np.linspace(0, 1, n)
    fr = f * np.interp(u, [0, .4, 1], [1, 1.35, .8])
    ph = phase(fr, n)
    form = np.interp(u, [0, .5, 1], [600, 900, 500])
    y = sum(np.sin(2 * np.pi * k * ph) * (np.exp(-((k * fr - form) / 260) ** 2) + .5 * np.exp(-((k * fr - 1500) / 400) ** 2) + .06) for k in range(1, 20))
    return np.tanh(y * 1.5) * env(n, .008, .05, .85, .06)


if __name__ == "__main__":
    main()
