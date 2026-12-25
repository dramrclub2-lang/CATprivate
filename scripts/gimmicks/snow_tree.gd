class_name SnowTree
extends Hazard
## 雪の木(仕様書 §14)。猫が近づくと枝がゆれ、雪のかたまりが落ちる。1回きり。

enum Phase { LOADED, SHAKING, FALLING, DONE }

var phase: Phase = Phase.LOADED
var _shake_left: float = Config.SNOW_SHAKE_SEC
var _height: float = Config.SNOW_DROP_HEIGHT  # 雪の、地面からの高さ
var _speed: float = 0.0
var _puff: float = 0.0

@onready var _tree: Sprite2D = get_node_or_null("Tree")
@onready var _clump: Sprite2D = get_node_or_null("Clump")


static func should_shake(tree_x: float, cat_x: float) -> bool:
	return absf(cat_x - tree_x) <= Config.SNOW_TRIGGER_DISTANCE


func step(cat_x: float, delta: float) -> void:
	match phase:
		Phase.LOADED:
			if should_shake(global_position.x, cat_x):
				phase = Phase.SHAKING
				Sound.play("rustle")
		Phase.SHAKING:
			_shake_left -= delta
			if _shake_left <= 0.0:
				phase = Phase.FALLING
		Phase.FALLING:
			_speed += Config.CAT_GRAVITY * delta
			_height -= _speed * delta
			if _height <= Config.SNOW_HALF_SIZE.y:
				phase = Phase.DONE
				Sound.play("snow_fall")


func has_hitbox() -> bool:
	return phase == Phase.FALLING


func hit_center() -> Vector2:
	return global_position + Vector2(0.0, -_height)


func hit_half() -> Vector2:
	return Config.SNOW_HALF_SIZE


func knockback_px() -> float:
	return Config.SNOW_KNOCKBACK


func _physics_process(delta: float) -> void:
	var cat := cat_position()
	if not cat.is_finite():
		return
	step(cat.x, delta)
	if _tree == null:
		return
	_tree.frame = [0, 1 if fmod(_shake_left, 0.1) < 0.05 else 0, 2, 2][phase]
	_clump.visible = phase == Phase.FALLING or (phase == Phase.DONE and _puff < 0.36)
	_clump.position.y = -_height
	if phase == Phase.DONE and _puff < 0.36:
		if _puff == 0.0:
			_clump.texture = preload("res://assets/sprites/snow_puff.png")
			_clump.hframes = 3
		_clump.frame = mini(int(_puff / 0.12), 2)
		_clump.position.y = -12.0
		_puff += delta
