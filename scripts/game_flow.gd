class_name GameFlow
extends RefCounted
## チェックポイントと再開位置、ゴールの計算(画面と切り離す)。仕様書 §12。
## 再開は、最後に通ったチェックポイント。無ければ、ステージの最初。


var _start_pos: Vector2
var _start_hp: int
var _checkpoint_pos: Vector2
var _checkpoint_hp: int
var _has_checkpoint: bool = false


## ステージ開始時の位置とHPを渡す。
func _init(start_pos: Vector2, start_hp: int) -> void:
	_start_pos = start_pos
	_start_hp = start_hp


## チェックポイントを通った時に記録する。その時点の位置とHP。
## HPが0以下の時は記録しない(同時にゲームオーバーで、再開後すぐ死ぬため)。
func on_checkpoint(pos: Vector2, hp: int) -> void:
	if hp <= 0:
		return
	_checkpoint_pos = pos
	_checkpoint_hp = hp
	_has_checkpoint = true


## ゲームオーバー時の再開位置。
func on_game_over() -> Vector2:
	return _checkpoint_pos if _has_checkpoint else _start_pos


## ゲームオーバー時の再開HP。
func respawn_hp() -> int:
	return _checkpoint_hp if _has_checkpoint else _start_hp


## ゴールした時の残りHP。
func on_goal(health: Health) -> int:
	return health.hp
