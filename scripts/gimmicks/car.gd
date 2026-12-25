class_name Car
extends Hazard
## 道路の奥から手前へ来る車(仕様書 §15)。猫のいる所を通る一瞬だけ当たる。当たれば即ゲームオーバー。

const FAR_Y := -56.0  # 道の奥(地面からの高さ)
const PASS_Y := 14.0  # 猫のいる所
const GONE_Y := 190.0  # 画面の下へ抜けた所

var time_to_hit: float = Config.CAR_APPROACH_SEC  # 0になると、猫のいる所を通り始める

var _light: PointLight2D

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")


## 当たるのは、猫のいる所を通る間だけ。
static func is_hitting(time_left: float) -> bool:
	return time_left <= 0.0 and time_left > -Config.CAR_HIT_SEC


## 近づき具合(0=奥、1=猫のいる所)。近いほど速く大きく見える。
static func nearness(time_left: float) -> float:
	return pow(clampf(1.0 - time_left / Config.CAR_APPROACH_SEC, 0.0, 1.0), 2.2)


func has_hitbox() -> bool:
	return is_hitting(time_to_hit)


func hit_center() -> Vector2:
	return (get_parent() as Node2D).global_position + Vector2(0.0, -Config.CAR_HALF_SIZE.y)


func hit_half() -> Vector2:
	return Config.CAR_HALF_SIZE


func is_deadly() -> bool:
	return true


## 夜のヘッドライト。
func add_headlight() -> void:
	_light = PointLight2D.new()
	_light.texture = preload("res://assets/sprites/light.png")
	_light.color = Color(1.0, 0.9, 0.6)
	_light.position.y = -20.0
	add_child(_light)


func _physics_process(delta: float) -> void:
	time_to_hit -= delta
	var n := nearness(time_to_hit)
	if time_to_hit > -Config.CAR_HIT_SEC:
		position.y = lerpf(FAR_Y, PASS_Y, n)
	else:
		position.y += 620.0 * delta
	z_index = 2 if time_to_hit > 0.0 else 8  # 通り過ぎた後は、猫より手前
	if _sprite != null:
		_sprite.frame = clampi(int(n * 7.0 + 0.5), 0, 7)
	if _light != null:
		_light.texture_scale = 0.3 + n * 1.8
		_light.energy = 0.5 + n
	if position.y > GONE_Y:
		queue_free()
