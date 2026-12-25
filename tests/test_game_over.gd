extends GutTest
## ゲームオーバーの判定(タスク4)のテスト。仕様書 §12。
## 見直しの重点2: HP0と手紙の時間切れが同時でも、ゲームオーバーは1回だけ。


func test_game_over_once_when_both() -> void:
	var g := GameOver.new()
	assert_true(g.check(true, true))
	assert_false(g.check(true, true))


func test_game_over_on_hp_zero_alone() -> void:
	var g := GameOver.new()
	assert_true(g.check(true, false))


func test_game_over_on_letter_expired_alone() -> void:
	var g := GameOver.new()
	assert_true(g.check(false, true))


func test_no_game_over_when_both_fine() -> void:
	var g := GameOver.new()
	assert_false(g.check(false, false))
