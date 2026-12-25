class_name StrayDog
extends Node2D
## 野良犬。猫が近づくと、その向きへ遅く突進する(仕様書 §15)。
## 突進を始めたら、向きは変えない。計算は static 関数に集める。

var charging: bool = false
var _dir: float = 1.0


## 猫が近づいたか(突進を始めるか)。
static func should_charge(dog_x: float, cat_x: float) -> bool:
	return absf(cat_x - dog_x) <= Config.DOG_TRIGGER_DISTANCE


## 突進の速さ(向き付き)。
static func charge_velocity(dir: float) -> float:
	return dir * Config.DOG_CHARGE_SPEED


## 1フレーム分。猫のx位置を見て、突進を始めるか決め、進む。
func step(cat_x: float, delta: float) -> void:
	if not charging and should_charge(position.x, cat_x):
		charging = true
		_dir = -1.0 if cat_x < position.x else 1.0
	if charging:
		position.x += charge_velocity(_dir) * delta


func _physics_process(delta: float) -> void:
	var cat := get_tree().get_first_node_in_group("cat") as Node2D
	if cat == null:
		return  # 猫がいなければ、動かない
	step(cat.global_position.x, delta)
