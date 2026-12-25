class_name Crow
extends Hazard
## カラス(仕様書 §15)。とまっている所から、ゆるいU字で降りて、通り過ぎる。1回きり。

var flying: bool = false
var _calling: float = 0.0
var _start: Vector2
var _low: Vector2
var _dir: float = -1.0
var _anim: float = 0.0

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")


static func should_fly(crow_x: float, cat_x: float) -> bool:
	return absf(cat_x - crow_x) <= Config.CROW_TRIGGER_DISTANCE


## U字の高さ。low が一番低い所で、start の高さから降りて、また上がる。
static func path_y(x: float, start: Vector2, low: Vector2) -> float:
	var w := maxf(absf(start.x - low.x), 1.0)
	return low.y - (low.y - start.y) * pow((x - low.x) / w, 2.0)


func hit_half() -> Vector2:
	return Config.CROW_HALF_SIZE


func has_hitbox() -> bool:
	return flying


func knockback_px() -> float:
	return Config.CROW_KNOCKBACK


func _physics_process(delta: float) -> void:
	var cat := get_tree().get_first_node_in_group("cat") as Cat
	if cat == null:
		return
	_anim += delta
	if flying:
		position.x += _dir * Config.CROW_SPEED * delta
		position.y = path_y(position.x, _start, _low)
		if absf(position.x - _low.x) > absf(_start.x - _low.x) + 200.0:
			queue_free()
	elif _calling > 0.0:
		_calling -= delta
		if _calling <= 0.0:
			_take_off(cat)
	elif should_fly(global_position.x, cat.global_position.x):
		_calling = Config.CROW_CALL_SEC
		Sound.play("caw")
	if _sprite != null:
		_sprite.flip_h = _dir < 0.0
		_sprite.frame = 2 + int(_anim * 9.0) % 4 if flying else (1 if _calling > 0.0 else 0)


## 猫の行く先をねらって飛び立つ。
func _take_off(cat: Cat) -> void:
	flying = true
	_start = position
	_dir = -1.0 if cat.global_position.x < position.x else 1.0
	var meet_sec := absf(position.x - cat.global_position.x) / maxf(Config.CROW_SPEED - _dir * cat.velocity.x, 60.0)
	_low = cat.global_position + Vector2(cat.velocity.x * meet_sec, 0.0)
	if absf(_low.x - _start.x) < 50.0:
		_low.x = _start.x + _dir * 50.0
