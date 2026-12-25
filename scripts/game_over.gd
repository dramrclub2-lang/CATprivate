class_name GameOver
extends RefCounted
## ゲームオーバーの判定(画面と切り離す)。仕様書 §12。
## 一度ゲームオーバーになったら、もう一度は起きない(HP0と時間切れが同時でも1回だけ)。


var triggered: bool = false


## HPが0、または落とした手紙が時間切れなら、ゲームオーバー。
## 今回ゲームオーバーになった時だけ true を返す。
func check(hp_dead: bool, letter_expired: bool) -> bool:
	if triggered:
		return false
	if hp_dead or letter_expired:
		triggered = true
		return true
	return false
