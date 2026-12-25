extends GutTest
## 記録・ボタンの割り当てのテスト(仕様書 §5・§6・§7・§16)。

const PATH := "user://test_save.json"


func after_each() -> void:
	for p: String in [PATH, "user://save_broken.json"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	KeyBinds.apply({})


func test_ending_depends_on_hp() -> void:
	var got: Array[int] = []
	for hp in range(9, 0, -1):
		got.append(SaveData.ending_for(hp))
	assert_eq(got, [1, 2, 2, 2, 3, 3, 3, 3, 4] as Array[int])


func test_story_carries_hp_and_unlocks_time_attack() -> void:
	var s := SaveData.new()
	assert_false(s.has_any_cleared())
	s.start_story()
	assert_eq(s.clear_story_stage(1, 6), 2)
	assert_eq(s.story_hp, 6)
	assert_eq(s.cleared, [true, false, false, false, false] as Array[bool])


func test_after_the_ending_story_starts_over_and_records_remain() -> void:
	var s := SaveData.new()
	s.record_time(1, 200.0, 100.0)
	assert_eq(s.clear_story_stage(5, 1), 0)
	assert_eq(s.story_stage, 0)
	assert_eq(s.endings, [false, false, false, true] as Array[bool])
	s.start_story()
	assert_eq(s.best[0], 200.0)
	assert_true(s.endings[3])


func test_only_a_faster_time_is_a_record() -> void:
	var s := SaveData.new()
	assert_true(s.record_time(2, 300.0, 150.0))
	assert_false(s.record_time(2, 301.0, 140.0))
	assert_eq(s.best_check[1], 150.0)
	assert_true(s.record_time(2, 299.0, 151.0))
	assert_eq(s.best[1], 299.0)


func test_save_and_load() -> void:
	var s := SaveData.new()
	s.clear_story_stage(2, 4)
	s.record_time(2, 312.5, 150.25)
	s.bgm_level = 3
	s.shake = false
	s.keys = {"jump": {"key": KEY_Z}}
	s.path = PATH
	assert_true(s.save_file())
	var t := SaveData.load_file(PATH)
	assert_eq(t.story_stage, 3)
	assert_eq(t.story_hp, 4)
	assert_eq(t.best[1], 312.5)
	assert_eq(t.bgm_level, 3)
	assert_false(t.shake)
	assert_eq(t.keys["jump"]["key"], int(KEY_Z))


func test_broken_file_does_not_stop_the_game() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{ こわれた")
	f.close()
	assert_eq(SaveData.load_file(PATH).story_stage, 0)
	assert_true(FileAccess.file_exists("user://save_broken.json"), "こわれた記録も、残しておく")


func test_strange_values_are_corrected() -> void:
	var s := SaveData.from_dict({"story_stage": 99, "story_hp": -5, "best": "x", "endings": [1, true], "bgm_level": null, "keys": {"jump": {"key": "A"}, "hack": {"key": 5}}})
	assert_eq(s.story_stage, 5)
	assert_eq(s.story_hp, 1)
	assert_eq(s.best[0], 0.0)
	assert_eq(s.endings, [false, true, false, false] as Array[bool])
	assert_eq(s.bgm_level, 7)
	assert_true(s.keys.is_empty())


func test_key_can_be_changed_and_reset() -> void:
	KeyBinds.apply({"jump": {"key": KEY_Z}})
	assert_eq(KeyBinds.key_name("jump"), "Z")
	assert_eq(KeyBinds.user_of("key", KEY_Z), "jump")
	assert_eq(KeyBinds.user_of("key", KEY_SPACE), "")
	assert_eq(KeyBinds.pad_name("jump"), "A", "パッドは、そのまま")
	KeyBinds.apply({})
	assert_eq(KeyBinds.key_name("jump"), "スペース")


func test_time_text() -> void:
	assert_eq(StageCatalog.time_text(83.45), "1:23.45")
	assert_eq(StageCatalog.time_text(0.0), "0:00.00")


func test_boards_show_the_current_key() -> void:
	KeyBinds.apply({"jump": {"key": KEY_Z}})
	assert_string_contains(StageCatalog.board_text("2"), "Z でジャンプ")
	for mark: String in StageCatalog.BOARDS:
		assert_false("{" in StageCatalog.board_text(mark), "案内板%s" % mark)
