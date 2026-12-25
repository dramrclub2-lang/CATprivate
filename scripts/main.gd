extends Node
## ゲーム全体の画面の切りかえ(題名 → 物語 → ステージ → 結末)。

const CREDITS: Array = [
	["企画・仕様", "マスター"],
	["制作", "Claude(AIで、プログラム・絵・音を作成)"],
	["文字", "DotGothic16(SIL OFL 1.1)"],
	["エンジン", "Godot Engine(MIT License)"],
	["参考", "sakurai-skill / kociden(CC BY 4.0)"],
]

var save_path: String = SaveData.PATH  # テストの時だけ、別の場所に変える
var save: SaveData
var _screen: Node  # 今の画面
var _ui: CanvasLayer
var _shade: ColorRect
var _pause: Control
var _stage: Stage
var _switching: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	save = SaveData.load_file(save_path)
	SettingsMenu.apply_settings(save)
	_ui = CanvasLayer.new()
	_ui.layer = 20
	add_child(_ui)
	var top := CanvasLayer.new()
	top.layer = 30
	add_child(top)
	_shade = ColorRect.new()
	_shade.color = Hud.INK
	_shade.size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_shade)
	_go(_title_screen)


## 暗くしてから画面を作りかえ、明るくする。
func _go(build: Callable) -> void:
	if _switching:
		return
	_switching = true
	var tw := create_tween()
	tw.tween_property(_shade, "color:a", 1.0, 0.18)
	await tw.finished
	_clear_screen()
	build.call()
	_switching = false
	create_tween().tween_property(_shade, "color:a", 0.0, 0.22)


func _clear_screen() -> void:
	get_tree().paused = false
	_stage = null
	_pause = null
	if _screen != null:
		_screen.queue_free()
		_screen = null
	for c in _ui.get_children():
		c.queue_free()


func _menu(title: String, items: Array[Dictionary], area: Rect2, on_chosen: Callable, on_cancel: Callable = Callable()) -> Menu:
	var m := Menu.new().setup(title, items, area)
	m.chosen.connect(on_chosen)
	if on_cancel.is_valid():
		m.cancelled.connect(on_cancel)
	_ui.add_child(m)
	return m


# ---- 題名 ----

func _title_screen() -> void:
	Sound.play_bgm("title")
	_screen = TitleView.new()
	add_child(_screen)
	_title_menu()


func _title_menu() -> void:
	(_screen as TitleView).show_logo = true
	var items: Array[Dictionary] = []
	if save.story_stage > 0:
		items.append({"id": "continue", "text": "つづきから", "help": "ステージ%d「%s」 体力%dから" % [save.story_stage, StageCatalog.NAMES[save.story_stage - 1], save.story_hp]})
	items.append({"id": "new", "text": "はじめから", "help": "手紙をくわえて、となり町へ"})
	var open := save.has_any_cleared()
	items.append({"id": "time", "text": "タイムアタック", "locked": not open, "help": "クリアしたステージで、速さに挑戦" if open else "ストーリーで1つクリアすると、遊べる"})
	items.append({"id": "gallery", "text": "ギャラリー", "help": "見た結末を、見返す"})
	items.append({"id": "settings", "text": "設定", "help": "音の大きさ、ボタンの割り当てなど"})
	items.append({"id": "credits", "text": "クレジット", "help": "作った人と、使ったもの"})
	items.append({"id": "quit", "text": "おわる", "help": "ゲームを閉じる"})
	var m := _menu("", items, Rect2(150, 88, 180, items.size() * 20 + 16), _on_title)
	m.row = 20.0


func _on_title(id: String) -> void:
	match id:
		"continue":
			_go(_story_stage)
		"new":
			if save.story_stage > 0:
				_confirm_new()
			else:
				_new_story()
		"time":
			_go(_time_select)
		"gallery":
			_go(_gallery)
		"settings":
			(_screen as TitleView).show_logo = false
			_swap_ui(_open_settings.bind(_title_menu))
		"credits":
			_go(_credits)
		"quit":
			get_tree().quit()


func _swap_ui(build: Callable) -> void:
	for c in _ui.get_children():
		c.queue_free()
	build.call()


func _open_settings(back: Callable) -> void:
	var s := SettingsMenu.new()
	s.save = save
	s.closed.connect(func() -> void: _swap_ui(back))
	_ui.add_child(s)


func _confirm_new() -> void:
	_swap_ui(func() -> void:
		_menu("途中の記録が消えます", [
			{"id": "no", "text": "やめておく", "help": "記録は、そのまま残る"},
			{"id": "yes", "text": "はじめから遊ぶ", "help": "タイムと結末の記録は、消えない"},
		] as Array[Dictionary], Rect2(130, 110, 220, 84), func(id: String) -> void:
			if id == "yes":
				_new_story()
			else:
				_swap_ui(_title_menu), func() -> void: _swap_ui(_title_menu)))


# ---- ストーリー ----

func _new_story() -> void:
	save.start_story()
	save.save_file()
	_go(func() -> void: _story("prologue", StoryText.PROLOGUE, "", "ending_calm", _story_stage))


func _story(picture: String, pages: Array, title: String, bgm: String, next: Callable) -> void:
	Sound.play_bgm(bgm)
	var v := StoryView.new().setup(picture, pages, title)
	v.finished.connect(func() -> void: _go(next))
	_ui.add_child(v)


func _story_stage() -> void:
	_start_stage(save.story_stage, save.story_hp, false)
	_stage.goal_reached.connect(_on_story_goal)


func _on_story_goal(hp: int, _sec: float, _check_sec: float) -> void:
	var no := _stage.stage_no
	var next := save.clear_story_stage(no, hp)
	save.save_file()
	if next == 0:
		_go(_ending.bind(SaveData.ending_for(hp), _credits))
	else:
		_go(_stage_clear.bind(no, hp))


func _stage_clear(no: int, hp: int) -> void:
	Sound.play_bgm("ending_good")
	_screen = TitleView.new()
	add_child(_screen)
	_menu("ステージ%d クリア! 体力 %d" % [no, hp], [
		{"id": "next", "text": "次へ すすむ", "help": "次は、ステージ%d「%s」" % [no + 1, StageCatalog.NAMES[no]]},
		{"id": "title", "text": "ひと休みする", "help": "記録したので、いつでも続きから遊べる"},
	] as Array[Dictionary], Rect2(120, 112, 240, 84), func(id: String) -> void: _go(_story_stage if id == "next" else _title_screen))


func _ending(no: int, next: Callable) -> void:
	_story("end_%d" % no, StoryText.ENDINGS[no - 1], StoryText.ENDING_TITLES[no - 1], "ending_good" if no <= 2 else "ending_calm", next)


# ---- ステージ ----

func _start_stage(no: int, hp: int, time_attack: bool) -> void:
	_stage = Stage.new()
	_stage.stage_no = no
	_stage.start_hp = hp
	_stage.time_attack = time_attack
	_stage.shake_enabled = save.shake
	_stage.best_sec = save.best[no - 1]
	_stage.best_check_sec = save.best_check[no - 1]
	_stage.process_mode = Node.PROCESS_MODE_PAUSABLE
	_screen = _stage
	add_child(_stage)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_open_pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:  # 別の窓に移ったら、手紙の時間が進まないように止める
		_open_pause()


func _open_pause() -> void:
	if _stage == null or _switching or get_tree().paused or not _stage.can_pause():
		return
	get_tree().paused = true
	Sound.play("select")
	_pause_menu()


func _pause_menu() -> void:
	var items: Array[Dictionary] = [{"id": "resume", "text": "つづける", "help": "ゲームに戻る"}]
	if _stage.time_attack:
		items.append({"id": "retry", "text": "最初からやり直す", "help": "タイムを0に戻して、もう一度"})
	items.append({"id": "settings", "text": "設定", "help": "音の大きさ、ボタンの割り当てなど"})
	items.append({"id": "title", "text": "タイトルへ", "help": "このステージの最初から、続きを遊べる" if not _stage.time_attack else "タイムは記録されない"})
	_menu("ひと休み", items, Rect2(140, 76, 200, items.size() * 22 + 40), _on_pause, _resume)


func _on_pause(id: String) -> void:
	match id:
		"resume":
			_resume()
		"retry":
			var no := _stage.stage_no
			_go(_time_stage.bind(no))
		"settings":
			_swap_ui(_open_settings.bind(_back_to_pause))
		"title":
			_go(_title_screen)


func _back_to_pause() -> void:
	_stage.shake_enabled = save.shake
	_pause_menu()


func _resume() -> void:
	_swap_ui(func() -> void: pass)
	get_tree().paused = false


# ---- タイムアタック ----

func _time_select() -> void:
	Sound.play_bgm("title")
	_screen = TitleView.new()
	(_screen as TitleView).show_logo = false
	add_child(_screen)
	var items: Array[Dictionary] = []
	for i in SaveData.STAGES:
		var open := save.cleared[i]
		items.append({
			"id": str(i + 1), "locked": not open,
			"text": "%d %s" % [i + 1, StageCatalog.NAMES[i] if open else "? ? ?"],
			"value": StageCatalog.time_text(save.best[i]) if save.best[i] > 0.0 else "--:--.--",
			"help": "体力9・中間からの再開なし。右は自己ベスト" if open else "ストーリーでクリアすると、遊べる",
		})
	items.append({"id": "back", "text": "もどる", "help": "題名の画面へ"})
	_menu("タイムアタック", items, Rect2(90, 72, 300, 168), func(id: String) -> void:
		_go(_title_screen if id == "back" else _time_stage.bind(id.to_int())), func() -> void: _go(_title_screen))


func _time_stage(no: int) -> void:
	_start_stage(no, Config.MAX_HP, true)
	_stage.goal_reached.connect(_on_time_goal)


func _on_time_goal(_hp: int, sec: float, check_sec: float) -> void:
	var no := _stage.stage_no
	var before := save.best[no - 1]
	var record := save.record_time(no, sec, check_sec)
	if record:
		save.save_file()
	_go(_time_result.bind(no, sec, before, record))


func _time_result(no: int, sec: float, before: float, record: bool) -> void:
	Sound.play_bgm("ending_good")
	_screen = TitleView.new()
	add_child(_screen)
	if record:
		Sound.play("record")
	var text := "新記録!  %s" % StageCatalog.time_text(sec) if record else "タイム  %s" % StageCatalog.time_text(sec)
	var old := "これまでの自己ベスト  %s" % StageCatalog.time_text(before) if before > 0.0 else "はじめての記録"
	_menu(text, [
		{"id": "retry", "text": "もう一度", "help": old},
		{"id": "select", "text": "ステージを選ぶ", "help": old},
		{"id": "title", "text": "タイトルへ", "help": old},
	] as Array[Dictionary], Rect2(120, 108, 240, 106), func(id: String) -> void:
		_go({"retry": _time_stage.bind(no), "select": _time_select, "title": _title_screen}[id]))


# ---- ギャラリー・クレジット ----

func _gallery() -> void:
	Sound.play_bgm("title")
	var g := GalleryView.new()
	g.seen = save.endings
	g.cancelled.connect(func() -> void: _go(_title_screen))
	g.chosen.connect(func(no: int) -> void: _go(_ending.bind(no, _gallery)))
	_ui.add_child(g)


func _credits() -> void:
	Sound.play_bgm("ending_calm")
	RenderingServer.set_default_clear_color(Hud.INK)
	var rows: Array[Dictionary] = [{"id": "back", "text": "タイトルへ"}]
	var m := _menu("", rows, Rect2(180, 226, 120, 36), func(_id: String) -> void: _go(_title_screen), func() -> void: _go(_title_screen))
	m.draw.connect(func() -> void:
		var font := m.get_theme_default_font()
		var y := 60.0
		m.draw_string(font, Vector2(0, 32), "ねこのてがみ", HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color("ffe27a"))
		for line in CREDITS:
			m.draw_string(font, Vector2(36, y), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("a8c8f0"))
			m.draw_string(font, Vector2(136, y), line[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
			y += 26.0
		m.draw_string(font, Vector2(0, 208), "あそんでくれて、ありがとう", HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color("ffe27a")))
