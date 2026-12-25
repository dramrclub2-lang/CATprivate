extends GutTest
## 敵とギミックの計算のテスト(仕様書 §14・§15)。


func test_adult_warns_then_hits_then_rests() -> void:
	var a := Adult.new()
	add_child_autofree(a)
	a.set_physics_process(false)
	a.step(Vector2(-200, 0), 0.1)
	assert_eq(a.phase, Adult.Phase.IDLE, "遠ければ動かない")
	a.step(Vector2(-40, 0), 0.1)
	assert_eq(a.phase, Adult.Phase.WINDUP)
	assert_false(a.has_hitbox(), "予告の間は当たらない")
	a.step(Vector2(-40, 0), Config.BROOM_WINDUP_SEC)
	assert_true(a.has_hitbox())
	assert_lt(a.hit_center().x, 0.0, "猫のいる側をなぐる")
	a.step(Vector2(-40, 0), Config.BROOM_SWING_SEC)
	assert_eq(a.phase, Adult.Phase.REST)
	assert_false(a.has_hitbox())


func test_broom_has_the_strongest_knockback() -> void:
	for other: float in [Config.DOG_KNOCKBACK, Config.TRASH_KNOCKBACK, Config.STONE_KNOCKBACK, Config.CROW_KNOCKBACK, Config.SNOW_KNOCKBACK]:
		assert_gt(Config.BROOM_KNOCKBACK, other)


func test_only_scolding_stops_the_cat() -> void:
	var a: Adult = autofree(Adult.new())
	assert_false(a.only_stops())
	a.with_broom = false
	assert_true(a.only_stops())


func test_crow_is_faster_than_dog_and_flies_a_u_shape() -> void:
	assert_gt(Config.CROW_SPEED, Config.DOG_CHARGE_SPEED)
	var from := Vector2(200, -100)
	var low := Vector2(100, -10)
	assert_almost_eq(Crow.path_y(200, from, low), -100.0, 0.01)
	assert_almost_eq(Crow.path_y(100, from, low), -10.0, 0.01)
	assert_almost_eq(Crow.path_y(0, from, low), -100.0, 0.01)


func test_stones_are_seven_arcs_to_three_straight() -> void:
	assert_true(Kid.throws_arc(0.69))
	assert_false(Kid.throws_arc(0.71))


func test_stone_reaches_its_target() -> void:
	for arc: bool in [true, false]:
		assert_eq(Stone.path(Vector2(0, -40), Vector2(90, 0), 1.0, arc), Vector2(90, 0))
	assert_lt(Stone.path(Vector2.ZERO, Vector2(90, 0), 0.5, true).y, -50.0)


func test_dog_stops_at_the_end_of_flat_ground() -> void:
	var d := StrayDog.new()
	add_child_autofree(d)
	d.set_physics_process(false)
	d.min_x = -20.0
	d.step(-100.0, 0.1)
	assert_true(d.has_hitbox())
	d.step(-100.0, 1.0)
	assert_false(d.has_hitbox(), "段差に来たら、いなくなる")


func test_snow_warns_before_falling() -> void:
	var y := SnowTree.new()
	add_child_autofree(y)
	y.set_physics_process(false)
	y.step(10.0, 0.1)
	assert_eq(y.phase, SnowTree.Phase.SHAKING)
	assert_false(y.has_hitbox())
	y.step(10.0, Config.SNOW_SHAKE_SEC)
	assert_true(y.has_hitbox())
	for i in 60:
		y.step(10.0, 1.0 / 60.0)
	assert_eq(y.phase, SnowTree.Phase.DONE)


func test_car_hits_only_while_passing() -> void:
	assert_false(Car.is_hitting(0.1))
	assert_true(Car.is_hitting(-0.1))
	assert_false(Car.is_hitting(-Config.CAR_HIT_SEC))


## 青の間は、車が1台も通らない。渡りきるだけの時間もある。
func test_no_car_passes_on_green() -> void:
	var t := 0.0
	var step := 1.0 / 60.0
	var cars := 0
	while t < Crossing.cycle_sec() * 3.0:
		if Crossing.car_appears(t, t + step, true):
			cars += 1
			for sec: float in [0.0, Config.CAR_HIT_SEC]:
				var at := t + Config.CAR_APPROACH_SEC + sec
				if Crossing.light_at(at) != Crossing.Light.STOP:
					fail_test("青なのに車が来る: %.2f秒" % at)
					return
		t += step
	assert_between(cars, 8, 10)
	var cross_sec := (Config.ROAD_TILES * Config.TILE + 20.0) / Config.CAT_WALK_SPEED
	assert_gt(Config.SIGNAL_GO_SEC - Config.SIGNAL_BLINK_SEC, cross_sec)


func test_unsignalled_road_can_be_crossed_between_cars() -> void:
	var width := Config.CAR_HALF_SIZE.x * 2.0 + Config.CAT_HALF_SIZE.x * 2.0
	assert_gt(Config.CAR_INTERVAL_SEC - Config.CAR_HIT_SEC, width / Config.CAT_WALK_SPEED * 2.0)


func test_items_are_picked_from_the_spots() -> void:
	assert_eq(RecoveryItem.PERCENTS, [10, 30, 100] as Array[int])
	assert_eq(RecoveryItem.pick_kind(0.0), 0)
	assert_eq(RecoveryItem.pick_kind(0.999), 2)
	var spots := RecoveryItem.pick_spots(20, RandomNumberGenerator.new())
	assert_eq(spots.size(), roundi(20 * Config.ITEM_SPOT_RATE))
	var seen := {}
	for i in spots:
		seen[i] = true
	assert_eq(seen.size(), spots.size(), "同じ所に2つ出ない")


func test_blizzard_comes_and_goes() -> void:
	assert_eq(ScreenCover.blizzard_alpha(0.0), 0.0)
	assert_almost_eq(ScreenCover.blizzard_alpha(1.5), Config.BLIZZARD_ALPHA, 0.001)
	assert_eq(ScreenCover.blizzard_alpha(10.0), 0.0)


func test_cat_slides_only_on_ice() -> void:
	assert_eq(Cat.ground_x(120.0, 0.0, false, 0.1), 0.0)
	assert_almost_eq(Cat.ground_x(120.0, 0.0, true, 0.1), 120.0 - Config.ICE_BRAKE * 0.1, 0.01)
	assert_eq(Cat.ground_x(0.0, 120.0, true, 0.1), 120.0, "動き出しは、氷でも同じ")
