class_name Health
extends RefCounted
## HPの計算(画面と切り離す)。仕様書 §10。
## 被弾は常に-1。無敵時間なし。回復手段なし。


var hp: int = Config.MAX_HP


## 被弾。常に-1。0より下にはならない。
func hit() -> void:
	hp = maxi(hp - 1, 0)


func is_dead() -> bool:
	return hp <= 0
