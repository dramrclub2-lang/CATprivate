extends GutTest
## 設定ファイル(config.gd)の、基本の数値を守るテスト。


func test_config_has_letter_time() -> void:
	assert_eq(Config.LETTER_TIME_SEC, 10.0)


func test_max_hp_is_9() -> void:
	assert_eq(Config.MAX_HP, 9)


func test_dash_resume_percent_is_20() -> void:
	assert_eq(Config.DASH_RESUME_PERCENT, 20)


func test_base_resolution_is_480x270() -> void:
	assert_eq(Config.BASE_WIDTH, 480)
	assert_eq(Config.BASE_HEIGHT, 270)
