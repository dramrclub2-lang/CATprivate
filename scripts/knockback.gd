class_name Knockback
extends RefCounted
## ノックバックと当たり判定の計算(画面と切り離す)。仕様書 §10。
## 当たると、後ろへ押し戻す。強さは敵ごとに違う(Config)。


var _time_left: float = 0.0


## ノックバック開始。
func start() -> void:
	_time_left = Config.KNOCKBACK_SEC


## 1フレーム分。0より下にはならない。
func tick(delta: float) -> void:
	_time_left = maxf(_time_left - delta, 0.0)


func is_active() -> bool:
	return _time_left > 0.0


## 押す向き(-1か1)。敵から遠ざかる向き。同じ位置なら右(1)。
static func push_direction(cat_x: float, enemy_x: float) -> float:
	return -1.0 if cat_x < enemy_x else 1.0


## ノックバック後の猫のx。壁(min_x〜max_x)の外へは出さない。
static func landing_x(cat_x: float, dir: float, strength: float, min_x: float, max_x: float) -> float:
	return clampf(cat_x + dir * strength, min_x, max_x)


## 2つの四角(中心と半分の大きさ)が重なっているか。
static func overlaps(a_pos: Vector2, a_half: Vector2, b_pos: Vector2, b_half: Vector2) -> bool:
	return absf(a_pos.x - b_pos.x) < a_half.x + b_half.x \
		and absf(a_pos.y - b_pos.y) < a_half.y + b_half.y


## 被弾として数えるか。ノックバック中でも、当たれば数える(仕様 §10)。
static func counts_as_hit(touching: bool, _knockback_active: bool) -> bool:
	return touching
