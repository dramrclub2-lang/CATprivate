class_name RecoveryItem
extends Node2D
## 回復アイテム(仕様書 §9)。取るとすぐ使う。kind: 0=チキン、1=シャケ、2=キャットフード

const PERCENTS: Array[int] = [Config.ITEM_CHICKEN_PERCENT, Config.ITEM_SALMON_PERCENT, Config.ITEM_CATFOOD_PERCENT]

var kind: int = 0
var _t: float = randf() * 3.0
var _base_y: float = 0.0


## 重みに従って、種類を選ぶ。roll は 0〜1 の乱数。
static func pick_kind(roll: float) -> int:
	var total := 0
	for w in Config.ITEM_WEIGHTS:
		total += w
	var left := roll * total
	for i in Config.ITEM_WEIGHTS.size():
		left -= Config.ITEM_WEIGHTS[i]
		if left < 0.0:
			return i
	return Config.ITEM_WEIGHTS.size() - 1


## 置ける地点のうち、どれに出すか(何番目かの一覧)。
static func pick_spots(count: int, rng: RandomNumberGenerator) -> Array[int]:
	var all: Array[int] = []
	for i in count:
		all.append(i)
	for i in range(count - 1, 0, -1):  # 混ぜる
		var j := rng.randi_range(0, i)
		var keep := all[i]
		all[i] = all[j]
		all[j] = keep
	return all.slice(0, roundi(count * Config.ITEM_SPOT_RATE))


func _ready() -> void:
	_base_y = position.y
	var s := Sprite2D.new()
	s.texture = preload("res://assets/sprites/items.png")
	s.hframes = 3
	s.frame = kind
	add_child(s)


func _process(delta: float) -> void:
	_t += delta
	position.y = _base_y + roundf(sin(_t * 3.0) * 2.0)
