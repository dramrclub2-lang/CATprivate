class_name Kid
extends Node2D
## 塀の向こうの子供(仕様書 §15)。猫が近くにいる間、石を投げる。子供そのものには当たらない。

signal stone_thrown(stone: Stone)

const HAND := Vector2(8.0, -38.0)

var _wait: float = 0.35  # 次に振りかぶるまで
var _windup: float = 0.0
var _after: float = 0.0

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")


static func in_range(kid_x: float, cat_x: float) -> bool:
	return absf(cat_x - kid_x) <= Config.KID_TRIGGER_DISTANCE


## 山なりに投げるか(7割)。roll は 0〜1 の乱数。
static func throws_arc(roll: float) -> bool:
	return roll < Config.STONE_ARC_RATE


func _physics_process(delta: float) -> void:
	var cat := get_tree().get_first_node_in_group("cat") as Cat
	if cat == null:
		return
	_after = maxf(_after - delta, 0.0)
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_throw(cat)
	elif in_range(global_position.x, cat.global_position.x):
		_wait -= delta
		if _wait <= 0.0:
			_windup = Config.KID_WINDUP_SEC
			_wait = Config.KID_INTERVAL_SEC - Config.KID_WINDUP_SEC
	if _sprite != null:
		_sprite.flip_h = cat.global_position.x < global_position.x
		_sprite.frame = 1 if _windup > 0.0 else (2 if _after > 0.0 else 0)


func _throw(cat: Cat) -> void:
	_after = 0.35
	Sound.play("throw")
	var stone := Stone.new()
	var arc := throws_arc(randf())
	var ahead := cat.velocity.x * Config.STONE_ARC_SEC if arc else 0.0  # 山なりは、猫の行く先をねらう
	stone.launch(global_position + HAND, cat.global_position + Vector2(ahead, 0.0), arc)
	stone_thrown.emit(stone)
