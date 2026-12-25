extends GutTest
## 手紙(タスク4)のテスト。落とす・少し転がる・制限時間・拾う。仕様書 §11。


func test_letter_expires_after_limit() -> void:
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC + 0.1)
	assert_true(l.expired)


func test_time_left_counts_down_on_ground() -> void:
	# 表示用: 落ちている間は、残りの秒数が減って見える
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(3.0)
	assert_almost_eq(l.time_left(), Config.LETTER_TIME_SEC - 3.0, 0.001)


func test_is_on_ground_after_drop_and_not_after_pickup() -> void:
	var l := Letter.new()
	assert_false(l.is_on_ground())
	l.drop(Vector2(100, 200), 1.0)
	assert_true(l.is_on_ground())
	l.picked_up()
	assert_false(l.is_on_ground())


func test_pickup_stops_timer() -> void:
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(3.0)
	assert_true(l.picked_up())
	l.tick(100.0)
	assert_false(l.expired)


func test_pickup_after_expired_fails() -> void:
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC + 0.1)
	assert_false(l.picked_up())


func test_drop_rolls_forward_by_roll_distance() -> void:
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	assert_eq(l.position, Vector2(100 + Config.LETTER_ROLL_DISTANCE, 200))


func test_drop_rolls_backward_when_facing_left() -> void:
	var l := Letter.new()
	l.drop(Vector2(100, 200), -1.0)
	assert_eq(l.position, Vector2(100 - Config.LETTER_ROLL_DISTANCE, 200))


func test_timer_pauses_when_window_unfocused() -> void:
	# 見直しの重点5: ウィンドウを切り替えている間は、時間が進まない
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(100.0, false)
	assert_false(l.expired)


func test_not_expired_just_before_limit() -> void:
	# 境界: 9.9秒(制限10秒の少し前)では、まだ切れない
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC - 0.1)
	assert_false(l.expired)


func test_expires_exactly_at_limit() -> void:
	# 境界: ちょうど制限時間で切れる
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC)
	assert_true(l.expired)


func test_timer_resumes_after_window_refocus() -> void:
	# ウィンドウが無効の間は進まず、有効に戻ったら残りの時間から続く
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(4.0)
	l.tick(100.0, false)
	l.tick(Config.LETTER_TIME_SEC - 4.0 - 0.1)
	assert_false(l.expired)
	l.tick(0.1)
	assert_true(l.expired)


func test_drop_again_while_on_ground_keeps_time() -> void:
	# 落ちている最中に再度落としても、時間は戻らない
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC - 1.0)
	l.drop(Vector2(500, 200), 1.0)
	l.tick(1.0)
	assert_true(l.expired)


func test_drop_after_expired_stays_expired() -> void:
	# 期限切れの後に落としても、期限切れのまま
	var l := Letter.new()
	l.drop(Vector2(100, 200), 1.0)
	l.tick(Config.LETTER_TIME_SEC + 0.1)
	l.drop(Vector2(500, 200), 1.0)
	assert_true(l.expired)
	assert_false(l.picked_up())


func test_carried_letter_does_not_expire() -> void:
	# 猫がくわえている間は、時間は進まない
	var l := Letter.new()
	l.tick(100.0)
	assert_false(l.expired)
