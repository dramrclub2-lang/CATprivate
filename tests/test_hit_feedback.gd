extends GutTest
## 被弾の手応え(ヒットストップ・画面の揺れ・猫の点滅)のテスト。
## 出典: Sakurai-skill(references/specs.md のヒットストップ、effects.md の画面振動・フラッシュ)。仮置き。


func test_no_feedback_before_any_hit() -> void:
	var f := HitFeedback.new()
	assert_false(f.is_frozen())
	assert_false(f.is_flashing())
	assert_eq(f.shake_amplitude(), 0.0)


func test_hit_freezes_world() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	assert_true(f.is_frozen())


func test_hitstop_ends_after_config_time() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	f.tick(Config.HIT_STOP_SEC)
	assert_false(f.is_frozen())


func test_hitstop_still_running_just_before_end() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	f.tick(Config.HIT_STOP_SEC * 0.5)
	assert_true(f.is_frozen())


func test_shake_starts_at_full_strength() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	assert_eq(f.shake_amplitude(), Config.HIT_SHAKE_PX)


func test_shake_fades_out_over_time() -> void:
	# 揺れは、最初が一番強く、時間とともに弱くなる(effects.md: 最初強く徐々に収束)
	var f := HitFeedback.new()
	f.on_hit()
	f.tick(Config.HIT_SHAKE_SEC * 0.5)
	assert_almost_eq(f.shake_amplitude(), Config.HIT_SHAKE_PX * 0.5, 0.001)


func test_shake_is_zero_after_its_time() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	f.tick(Config.HIT_SHAKE_SEC)
	assert_eq(f.shake_amplitude(), 0.0)


func test_flash_on_after_hit_and_off_after_time() -> void:
	var f := HitFeedback.new()
	f.on_hit()
	assert_true(f.is_flashing())
	f.tick(Config.HIT_FLASH_SEC)
	assert_false(f.is_flashing())


func test_flash_blinks_on_and_off() -> void:
	# 点滅: 同じ間隔で、見える時と見えない時が交互に来る(effects.md: 点滅で状態を伝える)
	# 境界の近くは避けて、間隔の中ほどで確かめる
	var step := Config.HIT_FLASH_BLINK_SEC
	assert_true(HitFeedback.flash_visible(step * 0.5))
	assert_false(HitFeedback.flash_visible(step * 1.5))
	assert_true(HitFeedback.flash_visible(step * 2.5))


func test_second_hit_restarts_feedback() -> void:
	# 続けて当たったら、止める時間と揺れ・点滅は最初からやり直す
	var f := HitFeedback.new()
	f.on_hit()
	f.tick(Config.HIT_STOP_SEC)
	assert_false(f.is_frozen())
	f.on_hit()
	assert_true(f.is_frozen())
	assert_eq(f.shake_amplitude(), Config.HIT_SHAKE_PX)
