class_name Stage
extends Node2D
## ステージ1つ。地図から世界を作り、猫・敵・手紙・チェックポイント・ゴール・画面表示を、つなぐ。
## 流れの計算は StageRun(テスト済み)。ここは、画面の動きだけ。

signal goal_reached(hp: int, sec: float, check_sec: float)

enum Phase { PLAYING, GAME_OVER, GOAL }

const CAT_SCENE := preload("res://scenes/cat.tscn")
const HUD_SCENE := preload("res://scenes/hud.tscn")
const LETTER_TEXTURE := preload("res://assets/sprites/letter.png")
const GOAL_WAIT_SEC := 1.7  # ゴールしてから、次の画面へ移るまで
const LETTER_WALL_GAP := 12.0  # 落ちた手紙を、段差のかべから離す距離(px)。かべぎわでは、拾いにくいため
const POINT_REACH := 14.0  # ポストとゴールに、どれだけ近づけば届くか(px)

var stage_no: int = 1
var start_hp: int = Config.MAX_HP
var time_attack: bool = false
var best_sec: float = 0.0
var best_check_sec: float = 0.0
var shake_enabled: bool = true

var cat: Cat
var map: StageMap
var run: StageRun
var play_sec: float = 0.0  # スタートからの秒数(手紙を落としている間も進む)

var _phase: Phase = Phase.PLAYING
var _phase_time: float = 0.0
var _check_sec: float = 0.0  # チェックポイントを通った時のタイム
var _passed_check: bool = false
var _feedback := HitFeedback.new()  # 被弾の手応え(ヒットストップ・揺れ・点滅)
var _hazards: Array[Hazard] = []
var _items: Array[RecoveryItem] = []
var _triggers: Array[Dictionary] = []  # 新聞紙・吹雪の始まる所
var _actors: Node2D  # やり直しのたびに作り直すもの
var _letter_sprite: Sprite2D
var _letter_from: Vector2
var _letter_fly: float = 0.0  # 手紙が転がっている残り秒数
var _last_tick: int = 0
var _camera: Camera2D
var _look: float = Config.CAMERA_LOOK_AHEAD
var _floor_y: float = 0.0
var _background: Background
var _cover: ScreenCover
var _hud: Hud
var _message: MessagePanel
var _check_sprite: Sprite2D
var _check_pos: Vector2
var _goal_pos: Vector2
var _start_pos: Vector2
var _boards: Array[Dictionary] = []
var _board_label: BoardLabel
var _falling: Weather


func _ready() -> void:
	map = StageMap.load_stage(stage_no)
	for e in map.errors:
		push_error("ステージ%d: %s" % [stage_no, e])
	_start_pos = Vector2(48.0, map.floor_y(48.0) - Config.CAT_HALF_SIZE.y)
	_check_pos = map.positions_of("P")[0]
	_goal_pos = map.positions_of("G")[0]
	run = StageRun.new(_start_pos, start_hp)
	_build_scenery()
	cat = CAT_SCENE.instantiate()
	add_child(cat)
	_build_screen()
	_respawn(_start_pos)
	Sound.play_bgm("stage%d" % stage_no)
	Sound.loop("wind_loop", StageCatalog.has_wind(stage_no) or stage_no == StageCatalog.SNOWY)
	_hud.note("ステージ%d  %s" % [stage_no, StageCatalog.NAMES[stage_no - 1]], 2.6)


func _exit_tree() -> void:
	Sound.stop_loops()
	Sound.duck_bgm(false)


# ---- 組み立て ----

func _build_scenery() -> void:
	_background = Background.new()
	add_child(_background)
	_background.build(stage_no, _check_pos.x)
	var terrain := Terrain.new()
	add_child(terrain)
	terrain.build(map, stage_no)
	if stage_no == StageCatalog.NIGHT:
		var dark := CanvasModulate.new()
		dark.color = Config.NIGHT_COLOR
		add_child(dark)
	_check_sprite = _place("checkpoint.png", 2, _check_pos)
	var last := stage_no == SaveData.STAGES
	_place("goal_house.png" if last else "goal.png", 1, _goal_pos)
	if last:
		var light := PointLight2D.new()
		light.texture = preload("res://assets/sprites/light.png")
		light.color = Color(1.0, 0.86, 0.6)
		light.texture_scale = 3.0
		light.position = _goal_pos + Vector2(0.0, -50.0)
		add_child(light)
	for s in map.spawns:
		if (s.kind as String).is_valid_int():
			_place("board.png", 1, s.pos)
			_boards.append({"x": s.pos.x, "y": s.pos.y, "text": StageCatalog.board_text(s.kind)})
	_letter_sprite = Sprite2D.new()
	_letter_sprite.texture = LETTER_TEXTURE
	_letter_sprite.z_index = 6
	add_child(_letter_sprite)


func _place(file: String, frames: int, feet: Vector2) -> Sprite2D:
	var s := ActorFactory._sprite(file, frames, 1.0)
	s.position = feet
	s.z_index = -1
	add_child(s)
	return s


func _build_screen() -> void:
	_camera = Camera2D.new()
	add_child(_camera)
	_camera.make_current()
	_cover = ScreenCover.new()
	add_child(_cover)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_falling = Weather.new()
	_falling.stage_no = stage_no
	_cover.add_child(_falling)
	_hud = HUD_SCENE.instantiate()
	layer.add_child(_hud)
	_board_label = BoardLabel.new()
	layer.add_child(_board_label)
	_message = MessagePanel.new()
	layer.add_child(_message)


## 敵・ギミック・アイテムを、最初の状態で作り直して、猫を置く。
func _respawn(at: Vector2) -> void:
	if _actors != null:
		_actors.queue_free()
	_actors = Node2D.new()
	add_child(_actors)
	_hazards.clear()
	_items.clear()
	_triggers.clear()
	_cover.clear()
	for s in map.spawns:
		_spawn(s.kind, s.pos)
	_spawn_items()
	cat.position = at
	cat.reset()
	_feedback = HitFeedback.new()
	_letter_fly = 0.0
	_look = Config.CAMERA_LOOK_AHEAD
	_floor_y = map.floor_y(at.x)
	_phase = Phase.PLAYING
	_phase_time = 0.0
	_message.hide_panel()
	Sound.duck_bgm(false)
	_set_active(true)
	_move_camera(0.0)
	cat.reset_physics_interpolation()


func _spawn(kind: String, pos: Vector2) -> void:
	if kind == "X" or kind == "x":
		var crossing := ActorFactory.make_crossing(pos, kind == "x", stage_no)
		crossing.car_spawned.connect(_add_hazard)
		_actors.add_child(crossing)
		return
	if kind == "N" or kind == "Z":
		_triggers.append({"kind": kind, "x": pos.x})
		return
	var node := ActorFactory.make(kind, pos, map)
	if node == null:
		return
	_actors.add_child(node)
	if node is Hazard:
		_add_hazard(node as Hazard)
	elif node is Kid:
		(node as Kid).stone_thrown.connect(_on_stone_thrown)


func _add_hazard(h: Hazard) -> void:
	_hazards.append(h)


func _on_stone_thrown(stone: Stone) -> void:
	stone.z_index = 6
	_actors.add_child(stone)
	_add_hazard(stone)


## 置ける地点の中から、ランダムに選んで置く(仕様書 §9)。
func _spawn_items() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var spots := map.positions_of("o")
	for i in RecoveryItem.pick_spots(spots.size(), rng):
		var item := RecoveryItem.new()
		item.kind = RecoveryItem.pick_kind(rng.randf())
		item.position = spots[i] + Vector2(0.0, -10.0)
		_actors.add_child(item)
		_items.append(item)


# ---- 毎フレームの流れ ----

func _physics_process(delta: float) -> void:
	_feedback.tick(delta)
	match _phase:
		Phase.PLAYING:
			_play(delta)
		Phase.GAME_OVER:
			_phase_time += delta
			if StageRun.restart_ready(_phase_time) and Input.is_action_just_pressed("ui_accept"):
				_restart()
		Phase.GOAL:
			if _phase_time < GOAL_WAIT_SEC and _phase_time + delta >= GOAL_WAIT_SEC:
				goal_reached.emit(run.on_goal(), play_sec, _check_sec)
			_phase_time += delta
	_update_screen(delta)


func _play(delta: float) -> void:
	play_sec += delta
	# ヒットストップの間は、猫・敵・手紙の時間を止める
	if _feedback.is_frozen():
		_set_active(false)
		return
	_set_active(true)
	cat.on_ice = map.is_ice(cat.position.x) and cat.position.y > map.floor_y(cat.position.x) - Config.TILE
	_check_hazards()
	if _phase != Phase.PLAYING or _feedback.is_frozen():
		return  # 今回当たったら、この1フレームは、ここで止める
	_letter_fly = maxf(_letter_fly - delta, 0.0)
	if _letter_fly <= 0.0 and run.try_pick_up(cat.position):
		_on_letter_picked()
	_check_items()
	_check_triggers()
	_check_points()
	_tick_letter_sound()
	if _phase == Phase.PLAYING and run.tick(delta, true):
		_enter_game_over("手紙が、風に飛ばされた……" if run.letter.expired else "体力が、なくなった……", "letter_lost" if run.letter.expired else "")


## 猫と当たるものの四角が重なったら、種類に合わせた反応をする。
func _check_hazards() -> void:
	var alive: Array[Hazard] = []
	for h in _hazards:
		if is_instance_valid(h) and not h.is_queued_for_deletion():
			alive.append(h)
	_hazards = alive
	for h in alive:
		var touching := h.has_hitbox() and Knockback.overlaps(cat.position, Config.CAT_HALF_SIZE, h.hit_center(), h.hit_half())
		if not run.is_new_contact(h.get_instance_id(), touching):
			continue
		if h.is_deadly():
			_feedback.on_hit()
			Sound.play("crash")
			_enter_game_over("車に、はねられた……", "")
			return
		if h.only_stops():
			cat.force_stop()
		else:
			_on_hit(h)
		if run.health.is_dead():
			return


func _on_hit(h: Hazard) -> void:
	var carried := not run.letter.is_on_ground()
	var hit_at := cat.position
	var dir := Knockback.push_direction(hit_at.x, h.hit_center().x)
	cat.push_back(dir, h.knockback_px())
	run.on_hit(hit_at, cat.facing, StageCatalog.letter_scale(stage_no))
	if carried:
		run.move_letter_clear_of_enemies(hit_at.x, _blocking_spans())
		_settle_letter(hit_at.y)
		_letter_from = hit_at + Vector2(cat.facing * 10.0, -6.0)
		_letter_fly = Config.LETTER_FLY_SEC
		_last_tick = ceili(Config.LETTER_TIME_SEC)
		Sound.play("letter_drop")
		Sound.duck_bgm(true)
	_feedback.on_hit()
	Sound.play("hit")
	Sound.play("meow_hurt", randf_range(0.95, 1.08))
	ActorFactory.effect(self, "hit.png", 4, (hit_at + h.hit_center()) / 2.0, 0.2)
	(cat.get_node("Sprite") as Sprite2D).frame = CatSprite.HURT + (CatSprite.COLUMNS)  # 1フレーム目から、痛い絵にする
	_set_active(false)


## 今、当たり判定のある「地面に居すわる敵」の、中心のxと半分の幅。手紙を手前に置くために使う。
func _blocking_spans() -> Array[Vector2]:
	var spans: Array[Vector2] = []
	for h in _hazards:
		if h.blocks_letter() and h.has_hitbox():
			spans.append(Vector2(h.hit_center().x, h.hit_half().x))
	return spans


## 落ちた手紙を、置ける面の上に置く(空中や壁の中に残さない)。
## 空中の足場は、猫より下にあるものだけ(猫が足場の下にいる時に、手紙を上の足場へ置かないため)。
func _settle_letter(cat_y: float) -> void:
	var x := map.away_from_step(clampf(run.letter.position.x, LETTER_WALL_GAP, map.pixel_width() - LETTER_WALL_GAP), LETTER_WALL_GAP)
	var y := map.floor_y(x)
	for p in map.platforms:
		var top := -float(p.y * Config.TILE)
		if x >= p.x * Config.TILE and x <= (p.x + p.z) * Config.TILE and top >= cat_y and top < y:
			y = top
	run.letter.position = Vector2(x, y - LETTER_TEXTURE.get_height() / 2.0 + 1.0)


func _on_letter_picked() -> void:
	Sound.play("letter_get")
	Sound.duck_bgm(false)
	ActorFactory.effect(self, "sparkle.png", 4, cat.position, 0.3)


func _tick_letter_sound() -> void:
	if not run.letter.is_on_ground():
		return
	var sec := ceili(run.letter.time_left())
	if sec < _last_tick:
		_last_tick = sec
		Sound.play("tick_fast" if sec <= Config.LETTER_HURRY_SEC else "tick")


func _check_items() -> void:
	for item in _items:
		if is_instance_valid(item) and Knockback.overlaps(cat.position, Config.CAT_HALF_SIZE, item.position, Config.ITEM_HALF_SIZE):
			cat.stamina.restore(RecoveryItem.PERCENTS[item.kind])
			Sound.play("item_big" if item.kind == 2 else "item")
			ActorFactory.effect(self, "sparkle.png", 4, item.position, 0.3)
			_items.erase(item)
			item.queue_free()
			return


func _check_triggers() -> void:
	for t in _triggers:
		if cat.position.x < t.x:
			continue
		if t.kind == "Z":
			_cover.start_blizzard()
		else:
			_cover.fly_paper(stage_no == StageCatalog.LAUNDRY)
		_triggers.erase(t)
		return


## チェックポイントとゴール。どちらも、手紙をくわえていないと通れない。
func _check_points() -> void:
	if run.letter.is_on_ground():
		return
	if not _passed_check and cat.position.x >= _check_pos.x - POINT_REACH:
		_passed_check = true
		_check_sec = play_sec
		if not time_attack:  # タイムアタックには、途中からのやり直しがない(仕様書 §6)
			run.on_checkpoint(Vector2(_check_pos.x, map.floor_y(_check_pos.x) - Config.CAT_HALF_SIZE.y))
		_check_sprite.frame = 1
		Sound.play("checkpoint")
		ActorFactory.effect(self, "sparkle.png", 4, _check_pos + Vector2(0.0, -30.0), 0.4)
		_hud.note(_check_note())
	if cat.position.x >= _goal_pos.x - POINT_REACH:
		_phase = Phase.GOAL
		_phase_time = 0.0
		cat.velocity = Vector2.ZERO
		_set_active(false)
		(cat.get_node("Sprite") as Sprite2D).frame = CatSprite.IDLE
		Sound.play_bgm("")
		Sound.play("goal")
		Sound.play("meow_happy")
		_cover.clear()
		_message.show_text("とどけた!", "残りの体力 %d" % run.health.hp if not time_attack else StageCatalog.time_text(play_sec))


func _check_note() -> String:
	if not time_attack:
		return "中間地点! ここから再開できる"
	var t := "中間 " + StageCatalog.time_text(_check_sec)
	if best_check_sec > 0.0:
		t += " (%+.2f)" % (_check_sec - best_check_sec)
	return t


func _enter_game_over(reason: String, se: String) -> void:
	_phase = Phase.GAME_OVER
	_phase_time = 0.0
	_set_active(false)
	(cat.get_node("Sprite") as Sprite2D).frame = CatSprite.HURT + CatSprite.COLUMNS
	if se != "":
		Sound.play(se)
	Sound.play("game_over")
	Sound.duck_bgm(true)
	_message.show_text(reason, "スペース / パッドのA で、すぐ再開")


## やり直し。ストーリーは最後のチェックポイントから、タイムアタックは最初から。
func _restart() -> void:
	if time_attack:
		run = StageRun.new(_start_pos, start_hp)
		play_sec = 0.0
		_passed_check = false
		_check_sprite.frame = 0
	_respawn(run.restart())


## ヒットストップ・ゲームオーバー・ゴールの間は、猫と敵を止める。
func _set_active(active: bool) -> void:
	cat.set_physics_process(active)
	cat.set_process_unhandled_input(active)
	_actors.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


# ---- 見た目 ----

func _update_screen(delta: float) -> void:
	_move_camera(delta)
	_background.scroll(_camera.position.x, delta)
	var visible_now := not _feedback.is_flashing() or HitFeedback.flash_visible(_feedback.flash_time_left())
	cat.modulate = Color.WHITE if visible_now else Color(2.0, 2.0, 2.0)  # 点滅: 白く光る
	(cat.get_node("Sprite") as CatSprite).has_letter = not run.letter.is_on_ground() and not run.letter.expired
	_show_letter(delta)
	var off := run.letter.position.x - _camera.position.x
	var side := signf(off) if absf(off) > Config.BASE_WIDTH / 2.0 else 0.0
	_hud.show_values(run.health.hp, cat.stamina, run.letter, side)
	if time_attack:
		_hud.show_time(StageCatalog.time_text(play_sec), "最速 " + StageCatalog.time_text(best_sec) if best_sec > 0.0 else "")
	_show_board()


func _show_letter(delta: float) -> void:
	_letter_sprite.visible = run.letter.is_on_ground()
	if run.letter.expired:  # 風に飛ばされていく
		_letter_sprite.position += Vector2(150.0, -110.0) * delta
		_letter_sprite.rotation += delta * 9.0
	elif _letter_fly > 0.0:
		var u := 1.0 - _letter_fly / Config.LETTER_FLY_SEC
		_letter_sprite.position = _letter_from.lerp(run.letter.position, u) + Vector2(0.0, -80.0 * u * (1.0 - u))
		_letter_sprite.rotation_degrees = snappedf(u * 720.0, 45.0)
	else:
		_letter_sprite.position = run.letter.position
		_letter_sprite.rotation = 0.0


## 進む向きの先を広く映す。高さは、猫のジャンプにはつられず、立っている地面に合わせる。
func _move_camera(delta: float) -> void:
	_look = move_toward(_look, cat.facing * Config.CAMERA_LOOK_AHEAD, Config.CAMERA_LOOK_SPEED * delta)
	var target := map.floor_y(cat.position.x)
	if cat.is_on_floor():
		target = minf(target, cat.position.y + Config.CAT_HALF_SIZE.y + Config.TILE * 2.0)
	_floor_y = target if delta == 0.0 else lerpf(_floor_y, target, 1.0 - exp(-Config.CAMERA_RISE_RATE * delta))
	var half := Config.BASE_WIDTH / 2.0
	var x := clampf(cat.position.x + _look, half, map.pixel_width() - half)
	_camera.position = Vector2(x, _floor_y + Config.BASE_HEIGHT / 2.0 - Config.CAMERA_FLOOR_Y).round()
	_camera.offset = _feedback.shake_offset().round() if shake_enabled else Vector2.ZERO


## 案内板のそばに来たら、言葉を出す。
func _show_board() -> void:
	var text := ""
	for b in _boards:
		if absf(b.x - cat.position.x) < 72.0:
			text = b.text
	_board_label.show_text(text if _phase == Phase.PLAYING else "")


func can_pause() -> bool:
	return _phase == Phase.PLAYING
