extends GutTest
## 試作ステージの流れ(タスク8)のテスト。被弾→手紙→ゲームオーバー→やり直しのつなぎ方。

const START := Vector2(40, 230)


func _run() -> StageRun:
	return StageRun.new(START)


func test_hit_reduces_hp_and_drops_letter() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	assert_eq(r.health.hp, Config.MAX_HP - 1)
	assert_true(r.letter.is_on_ground())
	assert_eq(r.letter.position, Vector2(100 + Config.LETTER_ROLL_DISTANCE, 230))


func test_pick_up_within_radius_returns_letter() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	var near := r.letter.position + Vector2(Config.LETTER_PICKUP_RADIUS - 1.0, 0)
	assert_true(r.try_pick_up(near))
	assert_false(r.letter.is_on_ground())


func test_pick_up_too_far_does_not_pick() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	var far := r.letter.position + Vector2(Config.LETTER_PICKUP_RADIUS + 1.0, 0)
	assert_false(r.try_pick_up(far))
	assert_true(r.letter.is_on_ground())


func test_pick_up_when_nothing_dropped_is_false() -> void:
	assert_false(_run().try_pick_up(START))


func test_letter_expiry_causes_game_over_once() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	assert_false(r.tick(Config.LETTER_TIME_SEC - 1.0, true))
	assert_true(r.tick(1.0, true))
	assert_false(r.tick(1.0, true))


func test_letter_does_not_count_when_window_unfocused() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	assert_false(r.tick(Config.LETTER_TIME_SEC + 5.0, false))


func test_hp_zero_causes_game_over() -> void:
	var r := _run()
	for i in Config.MAX_HP:
		r.on_hit(Vector2(100, 230), 1.0)
		r.try_pick_up(r.letter.position)
	assert_true(r.tick(0.0, true))


func test_restart_without_checkpoint_goes_to_start_with_full_hp() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	assert_eq(r.restart(), START)
	assert_eq(r.health.hp, Config.MAX_HP)


func test_restart_at_checkpoint_uses_hp_at_checkpoint() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	r.try_pick_up(r.letter.position)
	r.on_checkpoint(Vector2(3000, 230))
	assert_eq(r.restart(), Vector2(3000, 230))
	assert_eq(r.health.hp, Config.MAX_HP - 1)


func test_restart_makes_fresh_letter_and_game_over() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	r.tick(Config.LETTER_TIME_SEC, true)
	r.restart()
	assert_false(r.letter.expired)
	assert_false(r.letter.is_on_ground())
	# 新しいゲームオーバー判定なので、もう一度起こせる
	r.on_hit(Vector2(100, 230), 1.0)
	assert_true(r.tick(Config.LETTER_TIME_SEC, true))


func test_goal_returns_remaining_hp() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)
	assert_eq(r.on_goal(), Config.MAX_HP - 1)


func test_same_enemy_counts_once_until_separated() -> void:
	var r := _run()
	assert_true(r.is_new_contact(1, true))
	assert_false(r.is_new_contact(1, true))
	assert_false(r.is_new_contact(1, false))
	assert_true(r.is_new_contact(1, true))


func test_different_enemies_count_separately() -> void:
	var r := _run()
	assert_true(r.is_new_contact(1, true))
	assert_true(r.is_new_contact(2, true))


func test_restart_clears_contacts() -> void:
	var r := _run()
	r.is_new_contact(1, true)
	r.restart()
	assert_true(r.is_new_contact(1, true))


func test_restart_ready_after_wait() -> void:
	assert_false(StageRun.restart_ready(Config.RESTART_WAIT_SEC - 0.01))
	assert_true(StageRun.restart_ready(Config.RESTART_WAIT_SEC))


# --- 手紙が敵の上や向こう側に落ちて、拾えなくなるのを防ぐ ---
# 敵は Vector2(中心のx, 当たり判定の半分の幅) で渡す。
const CAN := Vector2(130.0, 8.0)  # ゴミ箱(半分の幅8)
const DOG := Vector2(200.0, 14.0)  # 野良犬(半分の幅14)


func _clear_distance(enemy: Vector2) -> float:
	# 猫が手紙の位置に立っても、敵に触れない距離
	return enemy.y + Config.CAT_HALF_SIZE.x + Config.LETTER_ENEMY_MARGIN


func test_letter_unchanged_when_no_enemy_near() -> void:
	var x := StageRun.letter_x_clear_of_enemies(100.0, 140.0, [Vector2(500.0, 8.0)])
	assert_eq(x, 140.0)


func test_letter_unchanged_without_enemies() -> void:
	assert_eq(StageRun.letter_x_clear_of_enemies(100.0, 140.0, []), 140.0)


func test_letter_on_enemy_moves_to_cat_side_left() -> void:
	# 猫が敵の左。手紙が敵の真上 → 敵の左側へ
	var x := StageRun.letter_x_clear_of_enemies(100.0, 130.0, [CAN])
	assert_almost_eq(x, CAN.x - _clear_distance(CAN), 0.001)


func test_letter_on_enemy_moves_to_cat_side_right() -> void:
	# 猫が敵の右。手紙が敵の真上 → 敵の右側へ
	var x := StageRun.letter_x_clear_of_enemies(160.0, 130.0, [CAN])
	assert_almost_eq(x, CAN.x + _clear_distance(CAN), 0.001)


func test_letter_behind_enemy_moves_to_cat_side() -> void:
	# 手紙が敵の向こう側(猫から見て奥)に転がった → 猫の側へ戻す
	var x := StageRun.letter_x_clear_of_enemies(100.0, 160.0, [CAN])
	assert_almost_eq(x, CAN.x - _clear_distance(CAN), 0.001)


func test_cat_standing_at_moved_letter_does_not_touch_enemy() -> void:
	var x := StageRun.letter_x_clear_of_enemies(100.0, 130.0, [CAN])
	var touching := Knockback.overlaps(Vector2(x, 230.0), Config.CAT_HALF_SIZE, Vector2(CAN.x, 230.0), Config.TRASH_HALF_SIZE)
	assert_false(touching)


func test_nearest_enemy_to_cat_wins() -> void:
	# 猫と手紙の間に敵が2つ → 猫に近い方の手前へ置く
	var first := Vector2(120.0, 8.0)
	var second := Vector2(150.0, 14.0)
	var x := StageRun.letter_x_clear_of_enemies(80.0, 170.0, [second, first])
	assert_almost_eq(x, first.x - _clear_distance(first), 0.001)


func test_letter_not_moved_when_enemy_is_behind_cat() -> void:
	# 敵が猫の後ろ側で、手紙は前に転がった → 動かさない
	var x := StageRun.letter_x_clear_of_enemies(100.0, 140.0, [Vector2(40.0, 8.0)])
	assert_eq(x, 140.0)


func test_move_letter_clear_changes_dropped_letter() -> void:
	var r := _run()
	r.on_hit(Vector2(100, 230), 1.0)  # 手紙は x=140 に落ちる
	r.move_letter_clear_of_enemies(100.0, [Vector2(140.0, 8.0)])
	assert_almost_eq(r.letter.position.x, 140.0 - _clear_distance(Vector2(140.0, 8.0)), 0.001)
	assert_eq(r.letter.position.y, 230.0)


func test_move_letter_clear_does_nothing_without_dropped_letter() -> void:
	var r := _run()
	r.move_letter_clear_of_enemies(100.0, [Vector2(140.0, 8.0)])
	assert_false(r.letter.is_on_ground())
