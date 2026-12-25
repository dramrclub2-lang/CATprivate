class_name CatSprite
extends Sprite2D
## 猫の絵の切りかえ。上の段が手紙あり、下の段が手紙なし(assets/sprites/cat.png)。

const COLUMNS := 19
const IDLE := 0
const RUN := 4
const RISE := 10
const FALL := 11
const DASH := 12
const HURT := 16
const STOPPED := 17

var has_letter: bool = true
var _t: float = 0.0
var _step: int = -1
var _squash: float = 0.0
var _in_air: bool = false

@onready var _cat: Cat = get_parent()


func _process(delta: float) -> void:
	if not _cat.is_physics_processing():
		return  # ヒットストップや、ゲームオーバーの間は、絵も止める
	_t += delta
	flip_h = _cat.facing < 0.0
	frame = _pick() + (0 if has_letter else COLUMNS)
	_stretch(delta)


func _pick() -> int:
	if _cat.knockback.is_active():
		return HURT
	if _cat.stop_timer > 0.0:
		return STOPPED + int(_t * 12.0) % 2
	if not _cat.is_on_floor():
		return RISE if _cat.velocity.y < 0.0 else FALL
	var speed := absf(_cat.velocity.x)
	if speed < 8.0:
		return IDLE + int(_t * 3.0) % 4
	if _cat.is_dashing_on_floor():
		return DASH + _run_frame(4, 15.0)
	return RUN + _run_frame(6, 12.0)


func _run_frame(count: int, fps: float) -> int:
	var i := int(_t * fps) % count
	if i != _step and i % 3 == 0:  # 足音は、3種類から選んで、高さも少し変える
		Sound.play("step_%d" % randi_range(1, 3), randf_range(0.9, 1.1))
	_step = i
	return i


## 跳ぶ時は縦に、着地した時は横に、少しだけつぶす。
func _stretch(delta: float) -> void:
	var air := not _cat.is_on_floor()
	if air != _in_air:
		_squash = 0.16 if air else -0.2
		_in_air = air
	_squash = move_toward(_squash, 0.0, delta * 1.6)
	scale = Vector2(1.0 - _squash, 1.0 + _squash)
