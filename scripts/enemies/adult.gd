class_name Adult
extends Hazard
## 立っている大人(仕様書 §15)。近づくと、ためてから、攻撃する。攻撃の後は、休む。
## with_broom=true は箒(当たると被弾)、false は罵声(当たると強制停止)。

enum Phase { IDLE, WINDUP, ACT, REST }

var with_broom: bool = true
var phase: Phase = Phase.IDLE
var facing: float = -1.0
var _left: float = 0.0  # 今の動作の残り秒数

@onready var _sprite: Sprite2D = get_node_or_null("Sprite")
@onready var _ring: Sprite2D = get_node_or_null("Ring")


static func trigger_distance(broom: bool) -> float:
	return Config.BROOM_TRIGGER_DISTANCE if broom else Config.SCOLD_TRIGGER_DISTANCE


## 動作ごとの長さ。
static func phase_sec(p: Phase, broom: bool) -> float:
	match p:
		Phase.WINDUP:
			return Config.BROOM_WINDUP_SEC if broom else Config.SCOLD_WINDUP_SEC
		Phase.ACT:
			return Config.BROOM_SWING_SEC if broom else Config.SCOLD_SHOUT_SEC
		Phase.REST:
			return Config.BROOM_REST_SEC if broom else Config.SCOLD_REST_SEC
	return 0.0


func step(cat_pos: Vector2, delta: float) -> void:
	if phase == Phase.IDLE:
		var d := cat_pos - global_position
		if absf(d.x) <= trigger_distance(with_broom) and absf(d.y) < 60.0:
			facing = -1.0 if d.x < 0.0 else 1.0
			_enter(Phase.WINDUP)
		return
	_left -= delta
	if _left <= 0.0:
		_enter(((phase + 1) % 4) as Phase)


func _enter(p: Phase) -> void:
	phase = p
	_left = phase_sec(p, with_broom)
	if p == Phase.ACT:
		Sound.play("broom" if with_broom else "shout")


func has_hitbox() -> bool:
	return phase == Phase.ACT


func hit_center() -> Vector2:
	if with_broom:
		return global_position + Vector2(facing * Config.BROOM_REACH, -Config.BROOM_HALF_SIZE.y)
	return global_position + Vector2(0.0, -Config.SCOLD_HALF_SIZE.y)


func hit_half() -> Vector2:
	return Config.BROOM_HALF_SIZE if with_broom else Config.SCOLD_HALF_SIZE


func knockback_px() -> float:
	return Config.BROOM_KNOCKBACK


func only_stops() -> bool:
	return not with_broom


func _physics_process(delta: float) -> void:
	var cat := cat_position()
	if not cat.is_finite():
		return
	step(cat, delta)
	if _sprite != null:
		_sprite.flip_h = facing > 0.0
		_sprite.frame = [0, 1, 2, 3 if _left > 0.4 else 0][phase]
	if _ring != null:
		_ring.visible = phase == Phase.ACT
		_ring.frame = int(_left * 16.0) % 2
