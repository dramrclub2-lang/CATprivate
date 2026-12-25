class_name Cat
extends CharacterBody2D
## 猫の移動(走る・止まる・ジャンプ・ダッシュ・ダッシュジャンプ)。
## 計算は、static な関数に集め、テストで守る。


var jump_requested: bool = false
var jump_buffer: float = 0.0  # ジャンプを押してから残っている、覚えておく秒数
var dash_jumping: bool = false  # ダッシュジャンプで飛んでいる間
var stamina := Stamina.new()
var air_speed_x: float = 0.0  # 空中で目指している横の速さ(壁に当たっても、押し続けている間は失わない)
var drop_timer: float = 0.0  # 足場をすり抜けている間の残り秒数(この間、足場に当たらない)
var facing: float = 1.0  # 向き(最後に押した左右)
var on_ice: bool = false  # 氷の床の上か(ステージが毎フレーム教える)
var stop_timer: float = 0.0  # 強制停止の残り秒数(罵声)
var knockback := Knockback.new()
var _was_on_floor: bool = true

const PLATFORM_LAYER_NUMBER := 2  # 空中の足場の層の番号(層2)


## ジャンプの入力を覚えておく時間を1フレーム分減らす。0より下にはならない。
static func tick_jump_buffer(timer: float, delta: float) -> float:
	return maxf(timer - delta, 0.0)


## ジャンプは押した瞬間に受け付ける(物理処理の中で押下を探すと、取りこぼすため)。
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") and not event.is_echo():
		jump_buffer = Config.CAT_JUMP_BUFFER_SEC


## 入力(-1〜1)から横の速さを決める。入力が0なら、すぐ0になる(滑らない)。
## 地上では、ダッシュ中なら速いダッシュの速さ、そうでなければ走る速さ。
## 空中では、落下地点が少し変わる程度の遅い速さ(猫は空中を自由に走れない)。
static func velocity_for(input_dir: float, on_floor: bool, dashing: bool = false) -> Vector2:
	var speed: float
	if not on_floor:
		speed = Config.CAT_AIR_SPEED
	elif dashing:
		speed = Config.CAT_DASH_SPEED
	else:
		speed = Config.CAT_WALK_SPEED
	return Vector2(input_dir * speed, 0.0)


## 空中の横の速さ。マリオ風: 左右を押していない時は勢いをそのまま保つ。
## 押している時は、目標の速さへゆっくり寄せる(向きを少し変えられる程度)。
## ダッシュジャンプ中は、速さを変えない(着地まで、ダッシュの速さを保つ)。
static func air_x(current_x: float, input_dir: float, delta: float, dash_jumping_now: bool) -> float:
	if dash_jumping_now:
		return current_x
	return steer_air(current_x, input_dir, delta)


## 空中で左右を押した時の、横の速さの寄せ方(通常のジャンプ)。
static func steer_air(current_x: float, input_dir: float, delta: float) -> float:
	if input_dir == 0.0:
		return current_x
	var target_x := velocity_for(input_dir, false).x
	return move_toward(current_x, target_x, Config.CAT_AIR_STEER * delta)


## 空中の横の勢いを、壁(段差)に当たっても失わないようにする。
## 壁に押し付けた状態で跳ぶと、実際の速さは壁で0になるが、同じ向きを押し続けている間は、
## 目指している速さ(intended_x)を保つ。押すのをやめた時や逆向きを押した時は、実際の速さに合わせる。
static func carry_air_speed(intended_x: float, actual_x: float, on_wall: bool, input_dir: float) -> float:
	if on_wall and signf(input_dir) != signf(intended_x):
		return actual_x
	return intended_x


## 下+ジャンプで、足場をすり抜けて降りるか。足場の上に立っている時だけ。
## 地面の上で下を押してジャンプしても、通常のジャンプ。
static func should_drop_through(down_held: bool, standing_on_platform: bool) -> bool:
	return down_held and standing_on_platform


## 今、足場(層2)の上に立っているか。直前の移動で当たった床を調べる。
func _standing_on_platform() -> bool:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var body := collision.get_collider() as CollisionObject2D
		if body != null and body.get_collision_layer_value(PLATFORM_LAYER_NUMBER) and collision.get_normal().y < 0.0:
			return true
	return false


## ジャンプで上がれる高さ(頂点まで、px)。足場を置く高さの上限を決めるのに使う。
static func max_jump_rise(dash_jump: bool) -> float:
	var v := jump_velocity_for(dash_jump)
	return v * v / (2.0 * Config.CAT_GRAVITY)


## ダッシュジャンプになるか。ダッシュ中で、スタミナが残っている時だけ。
static func should_dash_jump(dash_intent: bool, stamina_can_dash: bool) -> bool:
	return dash_intent and stamina_can_dash


## ジャンプの初速。ダッシュジャンプは、通常より高く飛ぶ。
static func jump_velocity_for(dash_jump: bool) -> float:
	return Config.CAT_DASH_JUMP_VELOCITY if dash_jump else Config.CAT_JUMP_VELOCITY


## 空中のダッシュジャンプは、着地した時に終わる。
static func is_dash_jumping_after(was_dash_jumping: bool, on_floor: bool) -> bool:
	return was_dash_jumping and not on_floor


## 地上の横の速さ。ふつうは、すぐ目標の速さになる(滑らない)。
## 氷の上では、遅くなる時と向きを変える時だけ、少しずつ変わる(滑る)。仕様書 §14。
static func ground_x(current_x: float, target_x: float, ice: bool, delta: float) -> float:
	var speeding_up := signf(target_x) == signf(current_x) and absf(target_x) >= absf(current_x)
	if not ice or speeding_up or is_zero_approx(current_x):
		return target_x
	return move_toward(current_x, target_x, Config.ICE_BRAKE * delta)


## 被弾して、押し戻される。ダッシュジャンプは、ここで終わる(スタミナの凍結も終わる)。
func push_back(dir: float, distance: float) -> void:
	knockback.start()
	dash_jumping = false
	jump_buffer = 0.0
	velocity = Vector2(dir * distance / Config.KNOCKBACK_SEC, Config.KNOCKBACK_HOP)


## 罵声で、強制的に止まる。手紙は落とさない。
func force_stop() -> void:
	stop_timer = Config.FORCED_STOP_SEC
	dash_jumping = false
	jump_buffer = 0.0


func is_dashing_on_floor() -> bool:
	return is_on_floor() and absf(velocity.x) > Config.CAT_WALK_SPEED + 1.0


## 押し戻されている間と、強制停止の間は、操作を受け付けない。
func _move_without_control(delta: float) -> void:
	if stop_timer > 0.0 and not knockback.is_active() and is_on_floor():
		velocity.x = 0.0
	velocity.y += Config.CAT_GRAVITY * delta
	air_speed_x = 0.0
	stop_timer = maxf(stop_timer - delta, 0.0)
	knockback.tick(delta)
	stamina.tick(delta, false)
	move_and_slide()
	if not knockback.is_active() and not is_on_floor():
		velocity.x = 0.0  # 押し戻す距離を守る。その後は、真下に落ちる


func _physics_process(delta: float) -> void:
	if knockback.is_active() or stop_timer > 0.0:
		_move_without_control(delta)
		return
	var on_floor := is_on_floor()
	var input_dir := clampf(Input.get_axis("move_left", "move_right"), -1.0, 1.0)
	if input_dir != 0.0:
		facing = signf(input_dir)
	var dash_intent := Input.is_action_pressed("dash") and input_dir != 0.0
	var dash_ok := dash_intent and stamina.can_dash()

	dash_jumping = is_dash_jumping_after(dash_jumping, on_floor)

	if on_floor:
		velocity.x = ground_x(velocity.x, velocity_for(input_dir, true, dash_ok).x, on_ice, delta)
		air_speed_x = velocity.x
	else:
		air_speed_x = carry_air_speed(air_speed_x, velocity.x, is_on_wall(), input_dir)
		air_speed_x = air_x(air_speed_x, input_dir, delta, dash_jumping)
		velocity.x = air_speed_x
		velocity.y += Config.CAT_GRAVITY * delta

	# スタミナ: ダッシュ中は減り、飛んでいる間は凍結(減らず、回復もしない)
	stamina.tick(delta, on_floor and dash_intent, dash_jumping)

	jump_buffer = tick_jump_buffer(jump_buffer, delta)
	jump_requested = jump_buffer > 0.0
	if jump_requested and on_floor:
		if should_drop_through(Input.is_action_pressed("move_down"), _standing_on_platform()):
			drop_timer = Config.PLATFORM_DROP_SEC  # 跳ばずに、足場をすり抜けて降りる
		else:
			var dash_jump := should_dash_jump(dash_intent, dash_ok)
			velocity.y = jump_velocity_for(dash_jump)
			dash_jumping = dash_jump
			Sound.play("dash_jump" if dash_jump else "jump")
		jump_buffer = 0.0
		jump_requested = false

	# すり抜け中は、足場に当たらない。終わったら、また当たる
	drop_timer = maxf(drop_timer - delta, 0.0)
	set_collision_mask_value(PLATFORM_LAYER_NUMBER, drop_timer <= 0.0)

	move_and_slide()
	if is_on_floor() and not _was_on_floor:
		Sound.play("land")
	_was_on_floor = is_on_floor()


## やり直しの時に、動きを最初の状態に戻す。
func reset() -> void:
	velocity = Vector2.ZERO
	facing = 1.0
	jump_buffer = 0.0
	air_speed_x = 0.0
	drop_timer = 0.0
	stop_timer = 0.0
	dash_jumping = false
	on_ice = false
	knockback = Knockback.new()
	stamina = Stamina.new()
