extends GutTest
## ステージ本体を実際に動かして、流れのつながりを確かめるテスト。

var stage: Stage


func before_each() -> void:
	_open(false)


func after_each() -> void:
	Input.action_release("ui_accept")


func _open(time_attack: bool) -> void:
	stage = Stage.new()
	stage.stage_no = 1
	stage.start_hp = 7
	stage.time_attack = time_attack
	add_child_autofree(stage)


## 猫を、地図の印のすぐ左に立たせる。
func _put_before(kind: String) -> void:
	var p := stage.map.positions_of(kind)[0]
	stage.cat.position = Vector2(p.x - 30.0, p.y - 8.0)


## 猫に重なる、当たるものを1つ足す。
func _touch(h: Hazard) -> void:
	h.set_physics_process(false)
	stage._actors.add_child(h)
	h.global_position = stage.cat.position + Vector2(6, 0)
	stage._add_hazard(h)


func test_hit_takes_one_hp_and_drops_the_letter() -> void:
	_touch(StrayDog.new())
	await wait_physics_frames(3)
	assert_eq(stage.run.health.hp, 6)
	assert_true(stage.run.letter.is_on_ground())
	await wait_physics_frames(20)
	assert_eq(stage.run.health.hp, 6, "同じ犬に、続けて当たらない")


func test_scolding_stops_the_cat_without_damage() -> void:
	var a := Adult.new()
	a.with_broom = false
	a.phase = Adult.Phase.ACT
	_touch(a)
	await wait_physics_frames(3)
	assert_gt(stage.cat.stop_timer, 0.0)
	assert_eq(stage.run.health.hp, 7)
	assert_false(stage.run.letter.is_on_ground(), "手紙は落とさない")


func test_car_is_game_over_whatever_the_hp() -> void:
	var road := Node2D.new()
	stage._actors.add_child(road)
	road.position = stage.cat.position
	var car := Car.new()
	car.time_to_hit = -0.05
	car.set_physics_process(false)
	road.add_child(car)
	stage._add_hazard(car)
	await wait_physics_frames(3)
	assert_eq(stage._phase, Stage.Phase.GAME_OVER)
	assert_eq(stage.run.health.hp, 7)


func test_checkpoint_needs_the_letter_and_keeps_hp() -> void:
	_put_before("P")
	stage.run.letter.drop(Vector2(100, 0), 1.0)
	stage.cat.position.x += 40.0
	await wait_physics_frames(3)
	assert_false(stage._passed_check, "手紙がないと、通ったことにならない")
	stage.run.letter.picked_up()
	await wait_physics_frames(3)
	assert_true(stage._passed_check)
	stage.run.health.hp = 0
	await wait_physics_frames(45)
	assert_eq(stage._phase, Stage.Phase.GAME_OVER)
	Input.action_press("ui_accept")
	await wait_physics_frames(3)
	assert_eq(stage._phase, Stage.Phase.PLAYING)
	assert_eq(stage.run.health.hp, 7, "着いた時の体力に戻る")
	assert_almost_eq(stage.cat.position.x, stage._check_pos.x, 4.0)


func test_time_attack_restarts_from_the_start() -> void:
	stage.queue_free()
	_open(true)
	_put_before("P")
	stage.cat.position.x += 40.0
	await wait_physics_frames(3)
	assert_true(stage._passed_check)
	stage.run.health.hp = 0
	await wait_physics_frames(45)
	Input.action_press("ui_accept")
	await wait_physics_frames(3)
	assert_almost_eq(stage.cat.position.x, stage._start_pos.x, 4.0)
	assert_lt(stage.play_sec, 0.2)


func test_goal_reports_hp() -> void:
	watch_signals(stage)
	_put_before("G")
	stage.cat.position.x += 40.0
	await wait_physics_frames(3)
	assert_eq(stage._phase, Stage.Phase.GOAL)
	await wait_seconds(Stage.GOAL_WAIT_SEC + 0.3)
	assert_signal_emit_count(stage, "goal_reached", 1)
	assert_eq(get_signal_parameters(stage, "goal_reached")[0], 7)


func test_settled_letter_is_always_reachable() -> void:
	# どこで落としても、地面か足場のすぐ上に置かれる
	for x in range(100, 40000, 333):
		stage.run.letter = Letter.new()
		var y := stage.map.floor_y(x) - 7.0
		stage.run.letter.drop(Vector2(x, y), 1.0)
		stage._settle_letter(y)
		var p := stage.run.letter.position
		if p.y > stage.map.floor_y(p.x) or p.y < stage.map.floor_y(p.x) - 100.0:
			fail_test("x=%d の手紙の位置がおかしい: %s" % [x, p])
			return
	pass_test("手紙は、いつも面の上にある")
