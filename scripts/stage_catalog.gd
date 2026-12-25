class_name StageCatalog
extends RefCounted
## ステージごとの名前と、しくみの有無(仕様書 §13・§14)。

const NAMES: Array[String] = ["住宅街と公園", "週末の大通り", "閑静な郊外", "雪の降る山道", "夜の田舎町"]
const WINDY: Array[int] = [3, 5]  # 手紙の飛ぶ距離が2倍になるステージ
const NIGHT: int = 5
const SNOWY: int = 4
const LAUNDRY: int = 3  # 新聞紙の代わりに、洗濯物が飛ぶステージ
const DECOR: Dictionary = {  # 地面に置く飾り(当たらない)
	1: ["hedge", "vending", "bench", "flowers", "flowers"],
	2: ["rail", "tree", "busstop", "menu", "rail"],
	3: ["fence", "sunflower", "clothesline", "haystack", "fence"],
	4: ["rock", "lantern", "snowman", "rope", "rock"],
	5: ["stonewall", "chochin", "jizo", "grass", "grass"],
}
## 案内板の言葉。{ } の中は、今のボタンの名前に置きかわる
const BOARDS: Dictionary = {
	"1": "{move_left} と {move_right} で歩く。手紙を右へ届けよう!",
	"2": "{jump} でジャンプ。段差も犬も、とびこえよう",
	"3": "{dash} を押しながら走るとダッシュ。黄色のゲージが減るよ",
	"4": "ダッシュ中にジャンプすると、高く、遠くへとべる",
	"5": "ぶつかると手紙を落とす。10秒のうちに拾おう!",
	"6": "車にはねられたら、そこでおしまい。青になるまで待とう",
	"7": "赤いポストは中間地点。やられても、ここから始まる",
	"8": "足場の上で {move_down} + {jump} を押すと、下へ降りる",
	"9": "空色の床は氷。急には止まれないよ",
}


static func has_wind(no: int) -> bool:
	return no in WINDY


static func letter_scale(no: int) -> float:
	return Config.WIND_LETTER_SCALE if has_wind(no) else 1.0


static func board_text(mark: String) -> String:
	var t: String = BOARDS.get(mark, "")
	for action: String in KeyBinds.ACTIONS:
		t = t.replace("{%s}" % action, KeyBinds.key_name(action))
	return t


## 1:23.45 の形。
static func time_text(sec: float) -> String:
	var c := int(sec * 100.0 + 0.001)
	return "%d:%02d.%02d" % [c / 6000, c / 100 % 60, c % 100]
