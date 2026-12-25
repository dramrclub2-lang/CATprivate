extends GutTest
## チェックポイントと再開位置、ゴール(タスク5)のテスト。仕様書 §12。


func test_respawn_at_start_before_checkpoint() -> void:
	# チェックポイントを通る前なら、ステージの最初から。HPはステージ開始時の値
	var f := GameFlow.new(Vector2(10, 20), Config.MAX_HP)
	assert_eq(f.on_game_over(), Vector2(10, 20))
	assert_eq(f.respawn_hp(), Config.MAX_HP)


func test_respawn_at_checkpoint_with_hp_at_checkpoint() -> void:
	# 再開は、最後に通ったチェックポイント。HPは、そこに着いた時点の値
	var f := GameFlow.new(Vector2(10, 20), Config.MAX_HP)
	f.on_checkpoint(Vector2(300, 20), 6)
	assert_eq(f.on_game_over(), Vector2(300, 20))
	assert_eq(f.respawn_hp(), 6)


func test_checkpoint_with_zero_hp_is_not_recorded() -> void:
	# HP0は同時にゲームオーバー。記録すると再開後すぐ死ぬので、記録しない
	var f := GameFlow.new(Vector2(10, 20), Config.MAX_HP)
	f.on_checkpoint(Vector2(300, 20), 0)
	assert_eq(f.on_game_over(), Vector2(10, 20))
	assert_eq(f.respawn_hp(), Config.MAX_HP)


func test_later_checkpoint_replaces_earlier() -> void:
	# チェックポイントを2回通ったら、後の方が使われる
	var f := GameFlow.new(Vector2(10, 20), Config.MAX_HP)
	f.on_checkpoint(Vector2(300, 20), 6)
	f.on_checkpoint(Vector2(600, 20), 4)
	assert_eq(f.on_game_over(), Vector2(600, 20))
	assert_eq(f.respawn_hp(), 4)


func test_goal_returns_remaining_hp() -> void:
	var f := GameFlow.new(Vector2(10, 20), Config.MAX_HP)
	var h := Health.new()
	h.hit()
	assert_eq(f.on_goal(h), Config.MAX_HP - 1)
