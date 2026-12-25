"""ステージの地図(data/stages/stage1〜5.txt)を作る道具。

使い方: python3 tools/make_stages.py
注意: 実行すると、手で直した地図は上書きされる。細かい直しは、作った後の .txt を直接さわる。

1つのステージは「区画」の並び。区画ごとにテーマがあり、
「1つずつ出す → 組み合わせる → 休む」の順で、少しずつ難しくする。
"""
import random
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "data" / "stages"
LINE = 72  # 地図1枚の、だいたいの横幅(文字)


class Stage:
    def __init__(self, no):
        self.no = no
        self.rng = random.Random(1000 + no)
        self.h, self.ice, self.things, self.notes = [], [], [], {}
        self.level = 2
        self.last_lamp = 0

    # ---- 部品 ----
    @property
    def x(self):
        return len(self.h)

    def flat(self, n, ice=False):
        self.h += [self.level] * n
        self.ice += [ice] * n
        return self

    def put(self, kind, back=0, up=0):
        """今の列から back 列もどった所に、文字を置く。up は地面からの高さ"""
        c = self.x - 1 - back
        self.things.append((c, self.h[c] + up, kind))

    def step(self, d):
        self.level = max(1, min(14, self.level + d))

    def platform(self, start_back, width, up):
        c = self.x - 1 - start_back
        for i in range(width):
            self.things.append((c + i, self.h[c] + up - 1, "-"))

    def note(self, text):
        self.notes[self.x] = text

    # ---- 場面(1つが、猫の画面1つ分くらい) ----
    def rest(self, n=14):
        self.flat(n)
        if n >= 12:
            self.put("o", n // 2)

    def stairs(self):
        r = self.rng
        up = self.level < 6 or (self.level < 11 and r.random() < 0.5)
        for _ in range(r.randint(2, 3)):
            self.step(r.choice([1, 2, 2]) * (1 if up else -1))
            self.flat(r.randint(5, 8))
        if r.random() < 0.6:
            self.put("o", 2)

    def hill(self):
        """上って、下りる"""
        r = self.rng
        a, b = r.choice([(2, 0), (2, 2), (3, 0), (1, 2)])
        self.flat(3)
        self.step(a); self.flat(6)
        if b:
            self.step(b); self.flat(7); self.put("o", 3); self.step(-b); self.flat(5)
        self.step(-a); self.flat(4)

    def roof(self):
        """足場の上の道。上には回復、下はそのまま歩ける"""
        r = self.rng
        self.flat(26)
        self.platform(20, 5, 3)
        if r.random() < 0.5:
            self.platform(13, 6, 5); self.put("o", 10, 5)
        else:
            self.platform(13, 6, 3); self.put("o", 10, 3)

    def high_roof(self):
        """ダッシュジャンプなら届く高い足場。ごほうびは多め"""
        self.flat(26)
        self.platform(14, 8, 4)
        self.put("o", 12, 4); self.put("o", 8, 4)

    def dog(self):
        self.flat(20); self.put("D", 5)

    def dog_roof(self):
        """犬の上を、足場でこえる"""
        self.flat(26); self.platform(20, 5, 3); self.platform(13, 6, 3)
        self.put("D", 5); self.put("o", 10, 3)

    def trash(self):
        self.flat(14); self.put("T", 5)

    def trash2(self):
        self.flat(24); self.put("T", 15); self.put("T", 4)

    def trash_step(self):
        self.flat(6); self.step(2); self.flat(14); self.put("T", 5); self.step(-2); self.flat(4)

    def kid(self):
        self.flat(20); self.put("K", 9)

    def kid_step(self):
        self.flat(5); self.step(2); self.flat(8); self.put("K", 3); self.step(-1); self.flat(8)

    def crow(self):
        self.flat(20); self.put("C", 4)

    def broom(self):
        self.flat(20); self.put("B", 7)

    def scold(self):
        self.flat(18); self.put("S", 7)

    def dog_trash(self):
        self.flat(28); self.put("T", 17); self.put("D", 3)

    def kid_trash(self):
        self.flat(24); self.put("K", 12); self.put("T", 5)

    def scold_dog(self):
        self.flat(30); self.put("S", 18); self.put("D", 3)

    def crow_dog(self):
        self.flat(30); self.put("C", 14); self.put("D", 3)

    def broom_kid(self):
        self.flat(30); self.put("B", 18); self.put("K", 6)

    def road(self, signal=True):
        self.flat(8)
        self.flat(7); self.put("x" if signal else "X", 3)
        self.flat(9)

    def road_bare(self):
        self.road(False)

    def paper(self):
        self.flat(6); self.put("N", 2)

    def blizzard(self):
        self.flat(6); self.put("Z", 2)

    def ice_plain(self):
        self.flat(3); self.flat(self.rng.randint(12, 16), True); self.flat(5)

    def ice_trash(self):
        self.flat(3); self.flat(14, True); self.flat(9); self.put("T", 5)

    def ice_dog(self):
        self.flat(4); self.flat(18, True); self.put("D", 3); self.flat(5)

    def ice_snow(self):
        self.flat(4); self.flat(16, True); self.put("Y", 6); self.flat(5)

    def ice_step(self):
        self.flat(3); self.flat(9, True); self.step(2); self.flat(9, True); self.step(-1); self.flat(6)

    def snow(self):
        self.flat(18); self.put("Y", 7)

    def snow2(self):
        self.flat(28); self.put("Y", 18); self.put("Y", 6)

    def snow_dog(self):
        self.flat(30); self.put("Y", 18); self.put("D", 3)

    def crow_snow(self):
        self.flat(28); self.put("C", 14); self.put("Y", 4)

    def board(self, mark, n=12):
        self.flat(n); self.put(mark, n - 4)

    # ---- 組み立て ----
    def section(self, title, parts, length, breather=16):
        """parts から、同じものが続かないように選んで、length 列まで並べる"""
        self.note(title)
        end, bag, last = self.x + length, [], None
        while self.x < end:
            if not bag:
                bag = list(parts)
                self.rng.shuffle(bag)
                if bag[0] == last and len(set(bag)) > 1:
                    bag.append(bag.pop(0))
            last = bag.pop(0)
            getattr(self, last)()
            self.flat(self.rng.randint(2, 6))  # 場面と場面の間に、息をつく所
        if breather:
            self.rest(breather)

    def lamps(self, every):
        """街灯。道路や敵の真上をさけて、だいたい同じ間隔で立てる"""
        busy = {c for c, _, k in self.things if k != "-" and k != "o"}
        roads = [c for c, _, k in self.things if k in "xX"]
        c = 8
        while c < self.x - 14:
            spot = next((i for i in range(c, c + 9) if i not in busy and all(abs(i - r) > 6 for r in roads)), None)
            if spot is not None:
                self.things.append((spot, self.h[spot], "L"))
            c += every

    def goal(self):
        self.rest(16)
        self.flat(26); self.put("G", 12)

    def checkpoint(self):
        self.rest(12)
        self.flat(12); self.put("P", 6)

    def save(self):
        """高さを変えながら書くと長くなるので、だいたい LINE 列ごとに、1枚の絵に分ける"""
        cuts, notes = [0], dict(self.notes)
        while cuts[-1] < self.x:
            nxt = min([n for n in notes if cuts[-1] < n <= cuts[-1] + LINE] + [cuts[-1] + LINE])
            if nxt < self.x:  # 道路や足場の途中では切らない
                blocked = lambda c: any(k == "-" and a == c and any(k2 == "-" and a2 == c - 1 and y2 == y for a2, y2, k2 in self.things) for a, y, k in self.things)
                while nxt not in notes and blocked(nxt):
                    nxt -= 1
            cuts.append(min(nxt, self.x))
        out = [f"; ステージ{self.no} (tools/make_stages.py が作った地図。書き方は docs/ステージの作り方.md)"]
        for a, b in zip(cuts, cuts[1:]):
            here = [(c - a, y, k) for c, y, k in self.things if a <= c < b]
            base = min(self.h[a:b]) - 1
            top = max([y + 1 for _, y, _ in here] + self.h[a:b])
            grid = [[" "] * (b - a) for _ in range(top - base)]
            for c in range(a, b):
                for y in range(base, self.h[c]):
                    grid[y - base][c - a] = "=" if self.ice[c] and y == self.h[c] - 1 else "#"
            for c, y, k in here:
                assert grid[y - base][c] == " ", (self.no, a + c, y, k, grid[y - base][c])
                grid[y - base][c] = k
            out.append("; " + notes[a] if a in notes else ";")
            out.append(f"@{base}")
            out += ["".join(r).rstrip() for r in reversed(grid)]
        OUT.mkdir(parents=True, exist_ok=True)
        (OUT / f"stage{self.no}.txt").write_text("\n".join(out) + "\n", encoding="utf-8")
        kinds = {}
        for _, _, k in self.things:
            kinds[k] = kinds.get(k, 0) + 1
        print(self.no, "列:", self.x, "歩くだけで", round(self.x * 16 / 120), "秒", dict(sorted(kinds.items())))


def stage1():
    s = Stage(1)
    s.note("練習: 歩く・跳ぶ・走る")
    s.flat(14); s.board("1", 18); s.board("2", 12)
    s.step(1); s.flat(8); s.step(2); s.flat(9); s.step(-3); s.flat(8)
    s.flat(6); s.board("3", 26); s.board("4", 14); s.high_roof(); s.flat(4)
    s.board("8", 10); s.roof(); s.rest()
    s.section("住宅街: 犬に会う", ["dog", "hill", "dog", "stairs", "dog_roof"], 190)
    s.board("5", 14)
    s.section("ゴミ置き場", ["trash", "hill", "trash2", "roof", "trash_step"], 200)
    s.section("犬とゴミ箱", ["dog", "trash", "dog_trash", "stairs", "roof"], 210)
    s.board("6", 14); s.road(); s.rest()
    s.section("石を投げる子供", ["kid", "hill", "kid_step", "trash", "kid"], 210)
    s.section("住宅街のしあげ", ["dog_trash", "kid", "stairs", "trash2", "dog_roof", "hill"], 230)
    s.board("7", 12); s.checkpoint()
    s.section("公園: ひと息", ["hill", "roof", "dog", "high_roof", "trash"], 200)
    s.road()
    s.board("9", 12)
    s.section("噴水のまわりの氷", ["ice_plain", "dog", "hill", "ice_plain"], 130)
    s.section("カラスが来る", ["crow", "hill", "crow", "trash", "stairs"], 200)
    s.section("公園の掃除の人", ["broom", "roof", "broom", "dog", "hill"], 200)
    s.section("しあげ", ["dog_trash", "kid_trash", "stairs", "crow", "broom", "dog_roof"], 260)
    s.goal(); s.save()


def stage2():
    s = Stage(2)
    s.note("大通りの入口"); s.flat(20)
    s.section("信号の練習", ["road", "trash", "hill"], 160)
    s.section("新聞紙の風", ["paper", "dog", "trash", "roof", "paper", "trash2"], 230)
    s.section("商店街の人たち", ["scold", "hill", "scold", "trash", "roof"], 200)
    s.section("信号とゴミ箱", ["road", "trash2", "road", "dog", "stairs"], 250)
    s.section("子供の通り道", ["kid", "road", "kid_trash", "hill", "paper"], 230)
    s.checkpoint()
    s.section("信号のない道", ["road_bare", "hill", "roof", "trash"], 200)
    s.section("店先のほうき", ["broom", "stairs", "scold", "trash2", "high_roof"], 230)
    s.section("混みあう大通り", ["road_bare", "scold_dog", "paper", "road", "kid_trash", "roof"], 280)
    s.section("カラスの電線", ["crow", "road", "crow_dog", "hill"], 220)
    s.section("しあげ", ["road", "broom_kid", "paper", "dog_trash", "road_bare", "scold", "stairs"], 300)
    s.goal(); s.save()


def stage3():
    s = Stage(3)
    s.note("郊外の入口"); s.flat(20)
    s.section("風の丘", ["hill", "dog", "stairs", "trash"], 190)
    s.section("洗濯物が飛ぶ", ["paper", "trash", "roof", "dog", "paper", "hill"], 230)
    s.section("カラスの畑", ["crow", "hill", "crow", "trash2", "stairs"], 230)
    s.section("いなかの交差点", ["road", "roof", "dog", "trash_step"], 170)
    s.section("庭先のほうき", ["broom", "stairs", "trash", "paper", "broom", "high_roof"], 250)
    s.checkpoint()
    s.section("段々の道", ["stairs", "kid_step", "hill", "trash_step"], 220)
    s.section("洗濯物とカラス", ["paper", "crow", "roof", "dog", "crow_dog"], 260)
    s.section("いじめっ子の丘", ["kid", "broom_kid", "hill", "kid_trash", "stairs"], 250)
    s.section("わき道の車", ["road_bare", "scold", "trash2", "roof"], 180)
    s.section("しあげ", ["crow_dog", "paper", "broom", "stairs", "kid_trash", "dog_trash", "hill"], 310)
    s.goal(); s.save()


def stage4():
    s = Stage(4)
    s.note("山の入口"); s.flat(20)
    s.section("すべる道", ["ice_plain", "hill", "ice_step", "stairs"], 190)
    s.section("雪の落ちる木", ["snow", "hill", "snow2", "stairs", "snow"], 230)
    s.section("氷の上の犬", ["ice_dog", "snow", "ice_step", "roof", "dog"], 230)
    s.section("はじめての吹雪", ["blizzard", "snow", "hill", "dog", "ice_plain"], 200)
    s.section("山道のカラス", ["crow", "stairs", "ice_snow", "crow_snow", "high_roof"], 250)
    s.checkpoint()
    s.section("山小屋の人", ["broom", "stairs", "snow", "ice_plain", "scold"], 230)
    s.section("雪合戦", ["kid", "ice_step", "kid_step", "snow2", "hill"], 250)
    s.section("吹雪の峠", ["blizzard", "ice_dog", "snow", "stairs", "blizzard", "snow_dog", "roof"], 280)
    s.section("すべる峠", ["ice_snow", "ice_step", "crow", "ice_dog", "stairs"], 250)
    s.section("しあげ", ["snow_dog", "ice_snow", "blizzard", "crow_snow", "broom", "ice_step", "kid"], 310)
    s.goal(); s.save()


def stage5():
    s = Stage(5)
    s.note("夜の町の入口"); s.flat(20)
    s.section("暗い道", ["dog", "hill", "trash", "roof"], 180)
    s.section("こおった水たまり", ["ice_plain", "dog", "ice_step", "stairs", "ice_dog"], 240)
    s.section("夜のカラス", ["crow", "hill", "crow_dog", "roof", "ice_plain"], 240)
    s.section("ヘッドライト", ["road_bare", "stairs", "dog"], 130)
    s.section("見回りの人", ["scold", "ice_plain", "broom", "hill", "scold_dog"], 260)
    s.checkpoint()
    s.section("夜ふかしの子供", ["kid", "ice_step", "kid_step", "high_roof", "dog"], 240)
    s.section("屋根の雪", ["snow", "ice_snow", "stairs", "crow"], 190)
    s.section("町はずれ", ["ice_dog", "broom_kid", "hill", "crow_dog", "trash", "roof"], 280)
    s.section("さいごの車", ["road_bare", "ice_plain", "dog", "stairs"], 150)
    s.section("おばあさんの家まで", ["scold_dog", "ice_dog", "broom", "crow_dog", "stairs", "kid", "ice_step", "dog_roof"], 320, 24)
    s.goal(); s.lamps(20); s.save()


if __name__ == "__main__":
    for f in (stage1, stage2, stage3, stage4, stage5):
        f()
