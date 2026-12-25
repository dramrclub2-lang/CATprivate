extends GutTest
## 猫の移動(タスク2)のテスト。入力から横の速さを決める計算を守る。


func test_release_stops_immediately() -> void:
	assert_eq(Cat.velocity_for(0.0, true).x, 0.0)


func test_left_move_allowed() -> void:
	assert_lt(Cat.velocity_for(-1.0, true).x, 0.0)


func test_air_move_is_slower_than_walk() -> void:
	# 空中では、落下地点が少し変わる程度の横移動だけ(自由に走れない)
	var air_x: float = Cat.velocity_for(1.0, false).x
	assert_gt(air_x, 0.0)
	assert_lt(air_x, Config.CAT_WALK_SPEED * 0.5)


func test_air_keeps_momentum_without_input() -> void:
	# マリオ風: 空中で左右を押していない時は、勢いをそのまま保つ
	assert_eq(Cat.steer_air(100.0, 0.0, 0.5), 100.0)


func test_jump_buffer_counts_down_and_stops_at_zero() -> void:
	# ジャンプの入力は、少しの間だけ覚えておく(着地直前に押しても跳べるように)
	assert_eq(Cat.tick_jump_buffer(0.1, 0.03), 0.07)
	assert_eq(Cat.tick_jump_buffer(0.02, 0.05), 0.0)


func test_dashjump_needs_dash_and_stamina() -> void:
	# ダッシュ中にジャンプ → ダッシュジャンプ。スタミナ切れなら通常ジャンプ
	assert_true(Cat.should_dash_jump(true, true))
	assert_false(Cat.should_dash_jump(true, false))
	assert_false(Cat.should_dash_jump(false, true))


func test_dashjump_keeps_dash_speed_in_air() -> void:
	assert_eq(Cat.air_x(Config.CAT_DASH_SPEED, 0.0, 0.1, true), Config.CAT_DASH_SPEED)
	assert_eq(Cat.air_x(Config.CAT_DASH_SPEED, -1.0, 0.1, true), Config.CAT_DASH_SPEED)


func test_dashjump_keeps_speed_after_release() -> void:
	var x: float = Config.CAT_DASH_SPEED
	for i in 10:
		x = Cat.air_x(x, 0.0, 0.05, true)
	assert_eq(x, Config.CAT_DASH_SPEED)


func test_dashjump_returns_to_normal_on_landing() -> void:
	assert_true(Cat.is_dash_jumping_after(true, false))
	assert_false(Cat.is_dash_jumping_after(true, true))


func test_dashjump_jumps_higher_than_normal_jump() -> void:
	# ダッシュジャンプは、通常のジャンプより高く飛ぶ(上向きの速さが大きい=値が小さい)
	assert_lt(Cat.jump_velocity_for(true), Cat.jump_velocity_for(false))
	assert_eq(Cat.jump_velocity_for(false), Config.CAT_JUMP_VELOCITY)
	assert_eq(Cat.jump_velocity_for(true), Config.CAT_DASH_JUMP_VELOCITY)


func test_air_steers_toward_input_slowly() -> void:
	var x: float = Cat.steer_air(0.0, 1.0, 0.1)
	assert_gt(x, 0.0)
	assert_lt(x, Config.CAT_AIR_SPEED)


# --- 段差に密着してジャンプしても、横の勢いを失わない ---

func test_air_speed_kept_when_blocked_but_still_pushing() -> void:
	# 壁(段差)に当たって実際の速さは0。でも同じ向きを押し続けている → 勢いを保つ
	assert_eq(Cat.carry_air_speed(120.0, 0.0, true, 1.0), 120.0)


func test_air_speed_kept_for_left_too() -> void:
	assert_eq(Cat.carry_air_speed(-120.0, 0.0, true, -1.0), -120.0)


func test_air_speed_lost_when_blocked_and_released() -> void:
	# 壁に当たっていて、押すのをやめた → 勢いは壁で止まったまま(実際の速さ)
	assert_eq(Cat.carry_air_speed(120.0, 0.0, true, 0.0), 0.0)


func test_air_speed_lost_when_blocked_and_reversed() -> void:
	# 壁に当たっていて、逆向きを押した → 壁に張り付き続けない
	assert_eq(Cat.carry_air_speed(120.0, 0.0, true, -1.0), 0.0)


func test_air_speed_kept_when_not_touching_wall() -> void:
	# 壁に当たっていない空中: 離しても勢いは保つ(今までどおり)
	assert_eq(Cat.carry_air_speed(120.0, 120.0, false, 0.0), 120.0)


# --- ジャンプで届く高さ(空中の足場の配置を守るための計算) ---

func test_max_jump_rise_normal() -> void:
	var expected := Config.CAT_JUMP_VELOCITY * Config.CAT_JUMP_VELOCITY / (2.0 * Config.CAT_GRAVITY)
	assert_almost_eq(Cat.max_jump_rise(false), expected, 0.001)


func test_max_jump_rise_dash_jump_is_higher() -> void:
	assert_gt(Cat.max_jump_rise(true), Cat.max_jump_rise(false))


# --- 足場から下へ降りる(下+ジャンプで、足場をすり抜ける) ---

func test_drop_through_when_down_held_on_platform() -> void:
	assert_true(Cat.should_drop_through(true, true))


func test_no_drop_through_without_down() -> void:
	assert_false(Cat.should_drop_through(false, true))


func test_no_drop_through_on_plain_ground() -> void:
	# 地面の上で下を押してジャンプしても、通常のジャンプ(すり抜けない)
	assert_false(Cat.should_drop_through(true, false))


func test_move_down_action_exists_for_keyboard_and_pad() -> void:
	assert_true(InputMap.has_action("move_down"))
	var has_key := false
	var has_pad := false
	for event in InputMap.action_get_events("move_down"):
		if event is InputEventKey:
			has_key = true
		if event is InputEventJoypadMotion or event is InputEventJoypadButton:
			has_pad = true
	assert_true(has_key, "キーボードで下を押せる")
	assert_true(has_pad, "ゲームパッドで下を押せる")
