extends GutTest
## HP(タスク4)のテスト。被弾は常に-1、無敵時間なし、0で死亡。仕様書 §10。


func test_hit_always_minus_one() -> void:
	var h := Health.new()
	h.hit()
	assert_eq(h.hp, Config.MAX_HP - 1)


func test_hp_zero_is_dead() -> void:
	var h := Health.new()
	for i in Config.MAX_HP - 1:
		h.hit()
	assert_false(h.is_dead())
	h.hit()
	assert_true(h.is_dead())


func test_no_invincibility() -> void:
	# 無敵時間なし: 続けて2回当たると、-2
	var h := Health.new()
	h.hit()
	h.hit()
	assert_eq(h.hp, Config.MAX_HP - 2)


func test_hp_never_goes_below_zero() -> void:
	var h := Health.new()
	for i in Config.MAX_HP + 3:
		h.hit()
	assert_eq(h.hp, 0)
