class_name Stamina
extends RefCounted
## スタミナの計算(画面と切り離す)。仕様書 §8、変更メモ 2026-11-18。
## ダッシュ中は減り、それ以外は時間経過で回復する。0になったら、20%まで回復するまでダッシュ不可。


var value: float = Config.STAMINA_MAX
var _resting: bool = false  # 0になった後、回復待ち


## 1フレーム分の変化。dashing は「ダッシュを押していて、動いている」こと。
## frozen は、ダッシュジャンプで飛んでいる間(減らず、回復もしない)。
func tick(delta: float, dashing: bool, frozen: bool = false) -> void:
	if frozen:
		return
	if dashing and can_dash():
		value = maxf(value - Config.STAMINA_DRAIN_PER_SEC * delta, 0.0)
		if value <= 0.0:
			_resting = true
	else:
		value = minf(value + Config.STAMINA_RECOVER_PER_SEC * delta, Config.STAMINA_MAX)
	_update_resting()


## 回復待ち(0になった後、20%まで回復していない)か。表示用。
func is_resting() -> bool:
	return _resting


## ダッシュできるか。0の後は、20%まで回復するまでできない。
func can_dash() -> bool:
	if _resting:
		return false
	return value > 0.0


## 回復アイテムなどで、最大値に対する割合(%)だけ回復する。上限は最大値。
func restore(percent: float) -> void:
	value = minf(value + Config.STAMINA_MAX * percent / 100.0, Config.STAMINA_MAX)
	_update_resting()


func _update_resting() -> void:
	if _resting and value >= Config.STAMINA_MAX * Config.DASH_RESUME_PERCENT / 100.0:
		_resting = false
