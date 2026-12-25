"""BGM。ひとつの主題(メインテーマ)を、場面ごとに速さ・楽器・調の気分を変えて使う。"""
from concurrent.futures import ProcessPoolExecutor

from synth import Song

# 主題A(8小節)と、中間部B(8小節)。ハ長調
A = ("G4:.5 C5:.5 E5:1 D5:.5 C5:.5 D5:1 E5:.5 G5:.5 A5:1 G5:2 E5:.5 G5:.5 A5:1 G5:.5 E5:.5 C5:1 D5:.5 E5:.5 D5:3 "
     "G4:.5 C5:.5 E5:1 D5:.5 C5:.5 D5:1 E5:.5 G5:.5 C6:1 A5:2 G5:.5 E5:.5 F5:1 E5:.5 D5:.5 B4:1 D5:.5 C5:.5 C5:3")
B = ("A4:1 C5:1 F5:1.5 E5:.5 D5:1 B4:1 G4:2 G4:1 B4:1 E5:1.5 D5:.5 C5:1 A4:1 A4:2 "
     "F4:1 A4:1 D5:1.5 C5:.5 B4:1 D5:1 G5:2 E5:1 D5:.5 C5:.5 D5:1 E5:1 D5:2 G4:.5 A4:.5 B4:1")
CA = ["C", "C", "Am", "G", "C", "F", "G", "C"]
CB = ["F", "G", "Em", "Am", "Dm", "G", "C", "G"]
CH = {"C": "C E G", "G": "B D G", "F": "C F A", "Am": "C E A", "Dm": "D F A", "Em": "B E G", "E": "B E G#", "Bb": "D F A#", "Fm": "C F G#"}
ROOT = {"C": "C", "G": "G", "F": "F", "Am": "A", "Dm": "D", "Em": "E", "E": "E", "Bb": "A#", "Fm": "F"}


def chords(s, seq, start, kind, vol, style="hold", oct_=4, pan=0):
    for i, c in enumerate(seq):
        b = start + i * 4
        ns = [n + str(oct_ - (1 if n in ("A", "B", "G#", "A#") else 0)) for n in CH[c].split()]
        if style == "hold":
            for n in ns:
                s.melody(kind, f"{n}:4", b, vol, pan, gate=1)
        elif style == "off":  # 裏打ち
            for k in range(4):
                for n in ns:
                    s.melody(kind, f"{n}:.4", b + k + .5, vol, pan)
        elif style == "arp":
            order = [0, 1, 2, 1, 0, 1, 2, 1]
            for k, o in enumerate(order):
                s.melody(kind, f"{ns[o]}:.5", b + k * .5, vol, pan + (.3 if k % 2 else -.3))


def bass(s, seq, start, vol, style="two"):
    for i, c in enumerate(seq):
        r = ROOT[c]
        o = 2
        f = {"C": "G2", "G": "D2", "F": "C2", "A": "E2", "D": "A2", "E": "B2", "A#": "F2"}[r]
        pat = {"two": f"{r}{o}:1.5 -:.5 {f}:1.5 -:.5", "walk": f"{r}{o}:1 {f}:1 {r}{o + 1}:1 {f}:1", "long": f"{r}{o}:4",
               "run": " ".join([f"{r}{o}:.5 {r}{o + 1}:.5"] * 4)}[style]
        s.melody("bass", pat, start + i * 4, vol)


def tune(s, kind, at, vol, part="AB", oct_=0, pan=0):
    b = at
    for ch in part:
        b = s.melody(kind, A if ch == "A" else B, b, vol, pan, oct_)
    return b


def title():
    s = Song(92, 64)
    tune(s, "bell", 0, .34)
    chords(s, CA, 0, "pad", .3)
    chords(s, CA + CB, 0, "pluck", .2, "arp")
    chords(s, CB, 32, "pad", .3)
    bass(s, CA + CB, 0, .28, "long")
    s.save("title", .3, .42)


def stage1():
    s = Song(126, 128)
    tune(s, "flute", 0, .34)
    tune(s, "flute", 64, .3)
    tune(s, "bell", 64, .16, oct_=1)
    seq = (CA + CB) * 2
    chords(s, seq, 0, "pluck", .2, "off")
    chords(s, seq[16:], 64, "pluck", .12, "arp", 5)
    bass(s, seq, 0, .34)
    s.beat("kick", "x...x...", 0, 128, .5, .3)
    s.beat("wood", "..x...xx", 0, 128, .5, .13, .3)
    s.beat("hat", ".x.x.x.x", 32, 128, .5, .1, -.2)
    s.save("stage1")


def stage2():
    s = Song(148, 128)
    seq = (CA + CB) * 2
    tune(s, "square", 0, .26)
    tune(s, "square", 64, .24)
    tune(s, "flute", 64, .18, oct_=1)
    chords(s, seq, 0, "square", .06, "off", 4, .3)
    chords(s, seq, 0, "pluck", .12, "arp", 5)
    bass(s, seq, 0, .34, "run")
    s.beat("kick", "x.x.x.x.", 0, 128, .5, .32)
    s.beat("snare", "..x...x.", 0, 128, .5, .2)
    s.beat("hat", "xoxo", 0, 128, .25, .08, .25)
    s.save("stage2")


def stage3():
    s = Song(108, 128)
    seq = (CB + CA) * 2
    tune(s, "pluck", 0, .42, "BA")
    tune(s, "flute", 64, .3, "BA")
    chords(s, seq, 0, "pad", .2)
    chords(s, seq, 0, "pluck", .15, "arp")
    bass(s, seq, 0, .3)
    s.beat("kick", "x.....x.", 0, 128, .5, .24)
    s.beat("wood", "...x..x.", 0, 128, .5, .1, -.3)
    s.save("stage3", .24)


# 雪山: 主題を短調にした形
A_MIN = ("A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1 C5:.5 E5:.5 A5:1 E5:2 E5:.5 G5:.5 F5:1 E5:.5 D5:.5 C5:1 D5:.5 E5:.5 E5:3 "
         "A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1 C5:.5 E5:.5 A5:1 G5:2 F5:.5 E5:.5 D5:1 C5:.5 B4:.5 G#4:1 B4:.5 A4:.5 A4:3")


C_MIN = ["Am", "Am", "F", "Em", "Am", "C", "E", "Am"]
C_MIN2 = ["Dm", "G", "C", "F", "Dm", "Am", "E", "Am"]


def stage4():
    s = Song(116, 128)
    seq = (C_MIN + C_MIN2) * 2
    for at, k, v in ((0, "bell", .32), (64, "flute", .32)):
        s.melody(k, A_MIN, at, v)
        s.melody(k, "D5:2 F5:1 A5:1 G5:2 F5:1 D5:1 E5:3 G5:1 A5:4 D5:2 F5:1 E5:1 C5:2 E5:1 A5:1 G#5:2 B5:2 A5:4", at + 32, v)
    chords(s, seq, 0, "pad", .3)
    chords(s, seq, 0, "bell", .07, "arp", 5)
    bass(s, seq, 0, .32, "two")
    s.beat("kick", "x...x.x.", 0, 128, .5, .3)
    s.beat("sleigh", "x.xxx.xx", 0, 128, .5, .3, .2)
    s.save("stage4", .3)


def stage5():
    s = Song(100, 128)
    seq = (C_MIN + CB) * 2
    for at, k in ((0, "pluck"), (64, "bell")):
        s.melody(k, A_MIN, at, .36)
        s.melody(k, B, at + 32, .34)
    s.melody("flute", B, 96, .2, .2)
    chords(s, seq, 0, "pad", .28)
    chords(s, seq, 0, "pluck", .1, "arp", 4)
    bass(s, seq, 0, .32, "long")
    s.beat("kick", "x.......", 0, 128, .5, .24)
    s.beat("wood", "....x..o", 0, 128, .5, .14, .3)
    s.save("stage5", .34, .44)


def ending_good():
    s = Song(104, 64)
    tune(s, "flute", 0, .3)
    tune(s, "bell", 0, .2, oct_=1)
    chords(s, CA + CB, 0, "pad", .28)
    chords(s, CA + CB, 0, "pluck", .2, "arp")
    bass(s, CA + CB, 0, .3, "two")
    s.beat("sleigh", "..x...x.", 0, 64, .5, .16)
    s.save("ending_good", .3, .46)


def ending_calm():
    s = Song(76, 64)
    tune(s, "bell", 0, .32, "BA")
    chords(s, CB + CA, 0, "pad", .34)
    bass(s, CB + CA, 0, .22, "long")
    s.save("ending_calm", .4, .4)


ALL = [title, stage1, stage2, stage3, stage4, stage5, ending_good, ending_calm]


def run(i):
    ALL[i]()


if __name__ == "__main__":
    with ProcessPoolExecutor(4) as ex:
        list(ex.map(run, range(len(ALL))))
