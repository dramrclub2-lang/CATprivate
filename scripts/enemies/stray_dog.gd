class_name StrayDog
extends Hazard
## 野良犬。猫が近づくと、その向きへ遅く突進する(仕様書 §15)。
## 突進を始めたら、向きは変えない。計算は static 関数に集める。

var charging: bool = false
var min_x: float = -INF  # 同じ高さの地面の左端・右端。ここまで来たら、走り去る
var max_x: float = INF
var gone: bool = false
var _dir: float = 1.0
var _anim: float = 0.0

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")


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
		Sound.play("bark")
	if charging and not gone:
		position.x += charge_velocity(_dir) * delta
		gone = position.x <= min_x or position.x >= max_x


func hit_half() -> Vector2:
	return Config.DOG_HALF_SIZE


func has_hitbox() -> bool:
	return not gone


func knockback_px() -> float:
	return Config.DOG_KNOCKBACK


func blocks_letter() -> bool:
	return true


func _physics_process(delta: float) -> void:
	var cat := cat_position()
	if not cat.is_finite():
		return  # 猫がいなければ、動かない
	step(cat.x, delta)
	_animate(delta)


func _animate(delta: float) -> void:
	if _sprite == null:
		return
	_anim += delta
	_sprite.flip_h = _dir < 0.0 if charging else true
	_sprite.frame = 2 + int(_anim * 9.0) % 4 if charging else int(_anim * 1.5) % 2
	if gone:
		modulate.a = maxf(modulate.a - delta * 4.0, 0.0)
