class_name TrashCan
extends Hazard
## 倒れるゴミ箱。猫が近づくと、猫の方へ倒れる障害物(仕様書 §14)。
## 倒れる向きは、倒れ始めた時に決める。計算は static 関数に集める。

var angle_deg: float = 0.0  # 倒れた角度(0=立っている)。向きは fall_dir の符号で表す
var fall_dir: float = 0.0  # 倒れる向き(-1=左、1=右、0=まだ倒れていない)

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")


## 猫が近づいたか(倒れ始めるか)。
static func should_fall(can_x: float, cat_x: float) -> bool:
	return absf(cat_x - can_x) <= Config.TRASH_TRIGGER_DISTANCE


## 倒れた角度を1フレーム分進める。最大角度で止まる。
static func next_angle(angle: float, delta: float) -> float:
	return minf(angle + Config.TRASH_FALL_SPEED_DEG * delta, Config.TRASH_FALL_ANGLE_DEG)


func is_fallen() -> bool:
	return angle_deg >= Config.TRASH_FALL_ANGLE_DEG


## 当たり判定があるか。立っている間と倒れている最中だけ。倒れ切った後は、猫に当たらない(ステージのギミック)。
func has_hitbox() -> bool:
	return not is_fallen()


func hit_half() -> Vector2:
	return Config.TRASH_HALF_SIZE


func knockback_px() -> float:
	return Config.TRASH_KNOCKBACK


func blocks_letter() -> bool:
	return true


## 1フレーム分。猫が近づいたら、猫の向きへ倒れ始める。
func step(cat_x: float, delta: float) -> void:
	if fall_dir == 0.0 and should_fall(position.x, cat_x):
		fall_dir = -1.0 if cat_x < position.x else 1.0
		Sound.play("trash_wobble")
	if fall_dir != 0.0 and not is_fallen():
		angle_deg = next_angle(angle_deg, delta)
		if is_fallen():
			Sound.play("trash")


func _physics_process(delta: float) -> void:
	var cat := cat_position()
	if not cat.is_finite():
		return  # 猫がいなければ、動かない
	step(cat.x, delta)
	if _sprite != null:
		_sprite.flip_h = fall_dir > 0.0
		_sprite.frame = clampi(int(angle_deg / Config.TRASH_FALL_ANGLE_DEG * 3.0 + 0.4), 0, 3)
