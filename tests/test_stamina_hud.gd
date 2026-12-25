extends GutTest
## スタミナ表示(数字と状態)の文字を作る計算のテスト。画面に出す文字を守る。


func test_status_shows_rounded_value() -> void:
	assert_eq(StaminaHud.status_text(73.4, false), "スタミナ: 73 / %d" % int(Config.STAMINA_MAX))


func test_status_shows_resting_state() -> void:
	assert_true(StaminaHud.status_text(0.0, true).ends_with("回復待ち"))


func test_status_hides_resting_state_when_ready() -> void:
	assert_false(StaminaHud.status_text(50.0, false).contains("回復待ち"))


func test_rates_text_shows_drain_and_recover() -> void:
	var expected := "消費 %d/秒 ・ 回復 %d/秒" % [int(Config.STAMINA_DRAIN_PER_SEC), int(Config.STAMINA_RECOVER_PER_SEC)]
	assert_eq(StaminaHud.rates_text(), expected)
