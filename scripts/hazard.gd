class_name Hazard
extends Node2D
## 猫に当たるもの(敵・ギミック)の共通の形。ステージは、この関数だけを見て当たりを調べる。


## 当たり判定の中心。
func hit_center() -> Vector2:
	return global_position


## 当たり判定の半分の大きさ。
func hit_half() -> Vector2:
	return Vector2.ZERO


## 今、当たり判定があるか。
func has_hitbox() -> bool:
	return true


## 押し戻す距離(px)。
func knockback_px() -> float:
	return 0.0


## 当たったら即ゲームオーバーか(自動車だけ)。
func is_deadly() -> bool:
	return false


## 当たると、ダメージの代わりに強制停止になるか(罵声だけ)。
func only_stops() -> bool:
	return false


## 落ちた手紙を、手前に置くべき相手か(地面に居すわるものだけ)。
func blocks_letter() -> bool:
	return false


## 猫の位置。猫がいなければ Vector2.INF。
func cat_position() -> Vector2:
	var cat := get_tree().get_first_node_in_group("cat") as Node2D
	return Vector2.INF if cat == null else cat.global_position
