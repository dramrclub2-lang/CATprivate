extends GutTest
## 題名から結末まで、本物のボタン操作と同じ形で、画面を通して動かすテスト。

const PATH := "user://test_main_save.json"

var main: Node


func before_each() -> void:
	_forget()
	_boot()
	await wait_seconds(0.6)


func after_each() -> void:
	get_tree().paused = false
	_forget()
	KeyBinds.apply({})


func _forget() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


func _boot() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	main.save_path = PATH
	add_child_autofree(main)


## 一時停止の間も進む、フレーム待ち。
func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _press(action: String) -> void:
	for on: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = on
		Input.parse_input_event(e)
		await _frames(2)


func _key(code: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await _frames(3)


func _menu() -> Menu:
	for c in main._ui.get_children():
		if c is Menu and not c.is_queued_for_deletion():
			return c
	return null


## 今の選択肢の中から、id の項目まで動いて、決定する。
func _choose(id: String) -> void:
	for i in 12:
		if _menu().entries[_menu().index].id == id:
			break
		await _press("ui_down")
	assert_eq(_menu().entries[_menu().index].id, id)
	await _press("ui_accept")


func test_new_game_pause_and_continue() -> void:
	assert_eq(_menu().entries[0].id, "new", "最初は「つづきから」がない")
	await _choose("new")
	await wait_seconds(0.6)
	assert_true(main._ui.get_child(0) is StoryView)
	await _press("ui_cancel")  # 物語は、とばせる
	await wait_seconds(0.7)
	assert_not_null(main._stage)
	assert_eq(main._stage.stage_no, 1)
	await _press("pause")
	assert_true(get_tree().paused)
	var t: float = main._stage.play_sec
	await get_tree().create_timer(0.2).timeout  # GUT の待ち方は、一時停止中は進まない
	assert_eq(main._stage.play_sec, t, "止まっている間は、時間が進まない")
	await _choose("resume")
	assert_false(get_tree().paused)
	await _press("pause")
	await _choose("title")
	await wait_seconds(0.6)
	assert_eq(_menu().entries[0].id, "continue")


func test_whole_story_reaches_the_ending_and_is_saved() -> void:
	main.save.start_story()
	main._go(main._story_stage)
	for no in range(1, 6):
		await wait_seconds(0.6)
		assert_eq(main._stage.stage_no, no)
		if no == 3:
			main._stage.run.health.hp = 5
		var goal: Vector2 = main._stage._goal_pos
		main._stage.cat.position = goal + Vector2(0, -8)
		await wait_seconds(Stage.GOAL_WAIT_SEC + 0.8)
		if no < 5:
			assert_eq(main.save.story_stage, no + 1)
			await _choose("next")
	assert_true(main._ui.get_child(0) is StoryView, "結末が始まる")
	var saved := SaveData.load_file(PATH)
	assert_eq(saved.endings, [false, false, true, false] as Array[bool], "体力5なら、結末3")
	assert_eq(saved.cleared.count(true), 5)
	assert_eq(saved.story_stage, 0)


func test_time_attack_is_locked_then_records() -> void:
	await _press("ui_down")
	await _press("ui_accept")
	await wait_seconds(0.5)
	assert_not_null(_menu(), "まだ選べない")
	main.save.cleared[0] = true
	main._go(main._time_select)
	await wait_seconds(0.6)
	await _choose("1")
	await wait_seconds(0.6)
	assert_true(main._stage.time_attack)
	main._stage.cat.position = main._stage._goal_pos + Vector2(0, -8)
	await wait_seconds(Stage.GOAL_WAIT_SEC + 0.8)
	assert_gt(SaveData.load_file(PATH).best[0], 0.0)


func test_key_can_be_reassigned_from_settings() -> void:
	await _choose("settings")
	await _choose("keys")
	await _choose("jump")
	await _key(KEY_Z)
	assert_eq(KeyBinds.key_name("jump"), "Z")
	assert_eq(SaveData.load_file(PATH).keys["jump"]["key"], int(KEY_Z))
	await _press("ui_accept")  # もう一度ジャンプを選んで、ダッシュのキーを押す
	await _key(KEY_SHIFT)
	assert_eq(KeyBinds.key_name("jump"), "Z", "使用中のキーは、受け付けない")


func test_every_text_fits_the_screen() -> void:
	var font: Font = _menu().get_theme_default_font()
	var lines: PackedStringArray = []
	for page: String in StoryText.PROLOGUE:
		lines.append_array(page.split("\n"))
	for ending: Array in StoryText.ENDINGS:
		for page: String in ending:
			assert_lte(page.count("\n"), 1)
			lines.append_array(page.split("\n"))
	for mark: String in StageCatalog.BOARDS:
		lines.append(StageCatalog.board_text(mark))
	for line in lines:
		assert_lte(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 452.0, line)
