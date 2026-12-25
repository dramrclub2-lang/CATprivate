extends GutTest
## 画面の表示(HP・スタミナ・手紙の残り時間)の文字と割合を作る計算のテスト。タスク7。


func test_hp_text_shows_current_and_max() -> void:
	assert_eq(Hud.hp_text(7), "HP: 7 / %d" % Config.MAX_HP)


func test_hp_text_shows_zero() -> void:
	assert_eq(Hud.hp_text(0), "HP: 0 / %d" % Config.MAX_HP)


func test_stamina_percent_full_is_100() -> void:
	assert_almost_eq(Hud.stamina_percent(Config.STAMINA_MAX), 100.0, 0.001)


func test_stamina_percent_half() -> void:
	assert_almost_eq(Hud.stamina_percent(Config.STAMINA_MAX * 0.5), 50.0, 0.001)


func test_stamina_percent_clamped_below_zero() -> void:
	assert_almost_eq(Hud.stamina_percent(-5.0), 0.0, 0.001)


func test_stamina_percent_clamped_above_max() -> void:
	assert_almost_eq(Hud.stamina_percent(Config.STAMINA_MAX + 10.0), 100.0, 0.001)


func test_letter_text_while_carried() -> void:
	# 猫がくわえている時(まだ落ちていない・拾った後)
	assert_eq(Hud.letter_text(false, false, 0.0), "手紙: 猫が運んでいる")


func test_letter_text_shows_time_left_on_ground() -> void:
	assert_eq(Hud.letter_text(true, false, 7.26), "手紙: 残り 7.3 秒")


func test_letter_text_shows_expired() -> void:
	assert_eq(Hud.letter_text(false, true, 0.0), "手紙: 時間切れ")


func test_letter_text_expired_wins_over_on_ground() -> void:
	# 期限切れの手紙は、落ちた状態が残っていても「時間切れ」を出す
	assert_eq(Hud.letter_text(true, true, 0.0), "手紙: 時間切れ")
