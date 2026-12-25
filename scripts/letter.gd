class_name Letter
extends RefCounted
## 手紙の計算(画面と切り離す)。仕様書 §11。
## 猫がくわえている間は、時間は進まない。落ちた手紙だけ、制限時間を数える。


var position: Vector2 = Vector2.ZERO
var expired: bool = false
var _on_ground: bool = false  # 落ちていて、まだ拾われていない
var _time_left: float = 0.0


## 被弾した時に、手紙を落とす。猫の向きへ少し転がる(距離は仮置き)。
## 落ちている最中や期限切れの手紙は、状態を戻さない。
## distance_scale は、風のあるステージで飛ぶ距離を伸ばす倍率(仕様書 §14)。
func drop(pos: Vector2, facing: float, distance_scale: float = 1.0) -> void:
	if _on_ground or expired:
		return
	position = pos + Vector2(facing * Config.LETTER_ROLL_DISTANCE * distance_scale, 0.0)
	_on_ground = true
	expired = false
	_time_left = Config.LETTER_TIME_SEC


## 1フレーム分。落ちていて、ウィンドウが有効な時だけ、時間が進む。
func tick(delta: float, window_focused: bool = true) -> void:
	if not _on_ground or not window_focused or expired:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_time_left = 0.0
		expired = true


## 表示用。落ちている手紙の残りの秒数。落ちていない時は、意味を持たない。
func time_left() -> float:
	return _time_left


## 表示用。手紙が地面に落ちていて、まだ拾われていないか。
func is_on_ground() -> bool:
	return _on_ground


## 拾う。制限時間内に落ちた手紙だけ拾える。拾えたら true。
func picked_up() -> bool:
	if not _on_ground or expired:
		return false
	_on_ground = false
	return true
