class_name HitFeedback
extends RefCounted
## 被弾の手応え(ヒットストップ・画面の揺れ・猫の点滅)の計算。画面と切り離す。
## 出典: Sakurai-skill(references/specs.md・effects.md)。数値は Config。仮置き。


var _stop_left: float = 0.0
var _shake_left: float = 0.0
var _flash_left: float = 0.0


## 被弾した時に呼ぶ。続けて当たった時は、最初からやり直す。
func on_hit() -> void:
	_stop_left = Config.HIT_STOP_SEC
	_shake_left = Config.HIT_SHAKE_SEC
	_flash_left = Config.HIT_FLASH_SEC


## 1フレーム分。時間を進める。
func tick(delta: float) -> void:
	_stop_left = maxf(_stop_left - delta, 0.0)
	_shake_left = maxf(_shake_left - delta, 0.0)
	_flash_left = maxf(_flash_left - delta, 0.0)


## ヒットストップの間は、世界(猫・敵・手紙の時間)を止める。
func is_frozen() -> bool:
	return _stop_left > 0.0


func is_flashing() -> bool:
	return _flash_left > 0.0


func flash_time_left() -> float:
	return _flash_left


## 今の揺れの大きさ(px)。時間とともに、0へ近づく。
func shake_amplitude() -> float:
	return Config.HIT_SHAKE_PX * _shake_left / Config.HIT_SHAKE_SEC


## 今フレームの画面のずれ。揺れが終われば、ゼロ。
func shake_offset() -> Vector2:
	var amp := shake_amplitude()
	return Vector2(randf_range(-amp, amp), randf_range(-amp, amp))


## 点滅で、見えている時か。残り時間を、点滅の間隔で割った偶奇で決める。
static func flash_visible(time_left: float) -> bool:
	return int(time_left / Config.HIT_FLASH_BLINK_SEC) % 2 == 0
