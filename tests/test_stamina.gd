extends GutTest
## スタミナ(タスク3)のテスト。画面と切り離した計算を守る。
## 数値は Config から読む(数値を変えても、テストを直さなくて済むように)。


func test_dash_drains() -> void:
	var s := Stamina.new()
	s.tick(1.0, true)
	assert_eq(s.value, Config.STAMINA_MAX - Config.STAMINA_DRAIN_PER_SEC)


func test_zero_blocks_dash() -> void:
	var s := Stamina.new()
	s.tick(1000.0, true)  # 十分な時間ダッシュして、空にする
	assert_eq(s.value, 0.0)
	assert_false(s.can_dash())


func test_holding_dash_when_exhausted_recovers() -> void:
	# 0の時にダッシュを押し続けても、減らず、回復は進む
	var s := Stamina.new()
	s.tick(1000.0, true)
	s.tick(1.0, true)
	assert_eq(s.value, Config.STAMINA_RECOVER_PER_SEC)


func test_resume_dash_needs_20_percent() -> void:
	var s := Stamina.new()
	s.tick(1000.0, true)
	var sec_to_resume := Config.STAMINA_MAX * Config.DASH_RESUME_PERCENT / 100.0 / Config.STAMINA_RECOVER_PER_SEC
	s.tick(sec_to_resume - 0.01, false)
	assert_false(s.can_dash())
	s.tick(0.02, false)
	assert_true(s.can_dash())


func test_frozen_stamina_does_not_drain_or_recover() -> void:
	var s := Stamina.new()
	s.tick(1.0, true)
	var after_dash := s.value
	s.tick(1.0, true, true)
	assert_eq(s.value, after_dash)
	s.tick(1.0, false, true)
	assert_eq(s.value, after_dash)


func test_item_restores_30_percent() -> void:
	var s := Stamina.new()
	s.tick(3.0, true)
	var before := s.value
	s.restore(Config.ITEM_SALMON_PERCENT)
	assert_eq(s.value, before + Config.STAMINA_MAX * Config.ITEM_SALMON_PERCENT / 100.0)


func test_restore_caps_at_100() -> void:
	var s := Stamina.new()
	s.restore(30)
	assert_eq(s.value, Config.STAMINA_MAX)


func test_restore_to_20_percent_allows_dash_again() -> void:
	var s := Stamina.new()
	s.tick(1000.0, true)
	s.restore(Config.DASH_RESUME_PERCENT)
	assert_true(s.can_dash())
