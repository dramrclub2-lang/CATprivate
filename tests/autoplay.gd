extends Node
## ロボットに遊ばせて、ステージが最後まで通れるかを確かめる道具(ゲーム本体には入らない)。
## 使い方: godot --headless --fixed-fps 60 --path . res://tests/autoplay.tscn -- ステージ番号 [種]
## 猫は、前を見て、跳ぶ・待つ・拾うだけ。上手な人の代わりではなく、「通れない所がないか」を見る。

const ROAD_STOP := 84.0  # 道路の中心から、何px手前で待つか

var _stage: Stage
var _no: int = 1
var _hits: Dictionary = {}
var _deaths: int = 0
var _last_hp: int = Config.MAX_HP
var _stuck: float = 0.0
var _far_x: float = 0.0
var _total: float = 0.0
var _was_over: bool = false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_no = args[0].to_int() if args.size() > 0 else 1
	seed(args[1].to_int() if args.size() > 1 else 1)


func _physics_process(delta: float) -> void:
	if _stage == null:
		_stage = Stage.new()
		_stage.stage_no = _no
		add_child(_stage)
		_stage.goal_reached.connect(_on_goal)
		return
	_total += delta
	_watch(delta)
	_drive()
	if _stuck > 25.0 or _total > 2400.0:
		print("NG ステージ%d: %d列目で進めない(合計%.0f秒) 位置%s 手紙%s" % [_no, int(_stage.cat.position.x / 16.0), _total, _stage.cat.position, _stage.run.letter.position])
		get_tree().quit(1)


func _on_goal(_hp: int, sec: float, check: float) -> void:
	print("OK ステージ%d: ゴール %.0f秒(中間 %.0f秒) ゲームオーバー%d回 被弾%s" % [_no, sec, check, _deaths, _hits])
	get_tree().quit(0)


func _watch(delta: float) -> void:
	var cat := _stage.cat
	if cat.position.x > _far_x + 4.0:
		_far_x = cat.position.x
		_stuck = 0.0
	else:
		_stuck += delta
	if _stage.run.health.hp < _last_hp:
		var near := ""
		var best := INF
		for h in _stage._hazards:
			if is_instance_valid(h) and absf(h.hit_center().x - cat.position.x) < best:
				best = absf(h.hit_center().x - cat.position.x)
				near = (h.get_script() as Script).get_global_name()
		_hits[near] = _hits.get(near, 0) + 1
		_stage.run.health.hp = Config.MAX_HP  # 通れるかと、被弾の数だけを見たいので、体力は戻す
	_last_hp = _stage.run.health.hp
	var over := _stage._phase == Stage.Phase.GAME_OVER
	if over and not _was_over:
		_deaths += 1
		print("  ゲームオーバー %d列目 %s 猫%s 手紙%s" % [int(cat.position.x / 16.0), _stage._message._title, cat.position, _stage.run.letter.position])
	if over:
		_far_x = 0.0
	_was_over = over


func _press(action: String, on: bool) -> void:
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _drive() -> void:
	var cat := _stage.cat
	var over := _stage._phase == Stage.Phase.GAME_OVER
	_press("ui_accept", over and Engine.get_physics_frames() % 20 < 2)
	if over:
		return
	var dir := 1.0
	var letter := _stage.run.letter
	if letter.is_on_ground():
		var d := letter.position.x - cat.position.x
		dir = 0.0 if absf(d) < 4.0 else signf(d)
	var below := letter.is_on_ground() and letter.position.y - cat.position.y > 14.0 and dir == 0.0
	_press("move_down", below)  # 手紙が足場の下にあれば、すり抜けて降りる
	var jump := below or _should_jump(dir)
	if dir > 0.0 and (_must_wait() or _must_bait()):
		dir = 0.0
		jump = false
	_press("move_right", dir > 0.0)
	_press("move_left", dir < 0.0)
	if jump and cat.is_on_floor():
		cat.jump_buffer = Config.CAT_JUMP_BUFFER_SEC


func _should_jump(dir: float) -> bool:
	var cat := _stage.cat
	var ahead := cat.position.x + dir * 22.0
	if _stage.map.floor_y(ahead) < cat.position.y - 2.0 and dir != 0.0:
		return true
	for h in _stage._hazards:
		if not is_instance_valid(h) or h.is_deadly() or not h.has_hitbox() or h.only_stops():
			continue
		var d := (h.hit_center().x - cat.position.x) * (dir if dir != 0.0 else 1.0)
		if d > -4.0 and d < 46.0 and absf(h.hit_center().y - cat.position.y) < 34.0:
			return true
	return false


## 人の手前で一度止まり、空振りさせてから通る。雪の木は、落ち終わるまで手前で待つ。
func _must_bait() -> bool:
	for h in _stage._hazards:
		if not is_instance_valid(h):
			continue
		var d := h.global_position.x - _stage.cat.position.x
		if h is Adult:
			var a := h as Adult
			var stop := Adult.trigger_distance(a.with_broom)
			if d > 0.0 and d < stop and d > stop - 12.0 and a.phase in [Adult.Phase.WINDUP, Adult.Phase.ACT]:
				return true
		elif h is SnowTree:
			if d > 24.0 and d < 60.0 and (h as SnowTree).phase in [SnowTree.Phase.SHAKING, SnowTree.Phase.FALLING]:
				return true
	return false


## 道路の手前では、渡りきれる時まで待つ。
func _must_wait() -> bool:
	var cat := _stage.cat
	for n in _stage._actors.get_children():
		if not n is Crossing:
			continue
		var c := n as Crossing
		var d := c.position.x - cat.position.x
		if d < ROAD_STOP - 20.0 or d > ROAD_STOP:
			continue
		var need := (d + 60.0) / Config.CAT_WALK_SPEED
		if c.has_signal:
			return Crossing.light_at(c._t) == Crossing.Light.STOP or Crossing.light_at(c._t + need) == Crossing.Light.STOP
		var next := INF  # 次に車が猫の所を通るまで
		var period := Config.CAR_INTERVAL_SEC
		next = fposmod(Config.CAR_APPROACH_SEC + 0.8 - c._t, period)
		return next < need or next > period - Config.CAR_HIT_SEC - 0.05
	return false
