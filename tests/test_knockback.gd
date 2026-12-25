extends GutTest
## 敵とノックバック(タスク6)のテスト。仕様書 §10・§14・§15。


# --- ノックバック先 ---

func test_knockback_pushes_away_from_enemy() -> void:
	# 敵が右にいれば左へ、左にいれば右へ押す
	assert_eq(Knockback.push_direction(100.0, 120.0), -1.0)
	assert_eq(Knockback.push_direction(100.0, 80.0), 1.0)


func test_knockback_lands_at_strength_distance() -> void:
	var x := Knockback.landing_x(100.0, -1.0, 50.0, 0.0, 400.0)
	assert_eq(x, 50.0)


func test_knockback_not_into_wall() -> void:
	# 壁の手前で止まる。壁の向こうへは押し込まない(見直しの重点4)
	assert_eq(Knockback.landing_x(10.0, -1.0, 50.0, 0.0, 400.0), 0.0)
	assert_eq(Knockback.landing_x(390.0, 1.0, 50.0, 0.0, 400.0), 400.0)


func test_stronger_knockback_goes_farther() -> void:
	# 敵ごとに強さが違う(仕様 §10)
	var weak := Knockback.landing_x(200.0, 1.0, Config.TRASH_KNOCKBACK, 0.0, 1000.0)
	var strong := Knockback.landing_x(200.0, 1.0, Config.DOG_KNOCKBACK, 0.0, 1000.0)
	assert_gt(strong, weak)


# --- 当たった判定 ---

func test_overlap_detects_touch() -> void:
	var half := Vector2(8.0, 8.0)
	assert_true(Knockback.overlaps(Vector2(0, 0), half, Vector2(10, 0), half))


func test_no_overlap_when_apart() -> void:
	var half := Vector2(8.0, 8.0)
	assert_false(Knockback.overlaps(Vector2(0, 0), half, Vector2(40, 0), half))
	assert_false(Knockback.overlaps(Vector2(0, 0), half, Vector2(0, 40), half))


# --- ノックバック中の被弾 ---

func test_hit_during_knockback_counts() -> void:
	# ノックバック中に別の敵に当たったら、被弾として数える(仕様 §10)
	var kb := Knockback.new()
	var h := Health.new()
	kb.start()
	assert_true(kb.is_active())
	if Knockback.counts_as_hit(true, kb.is_active()):
		h.hit()
	assert_eq(h.hp, Config.MAX_HP - 1)


func test_no_hit_when_not_touching() -> void:
	assert_false(Knockback.counts_as_hit(false, true))


func test_knockback_ends_after_time() -> void:
	var kb := Knockback.new()
	kb.start()
	kb.tick(Config.KNOCKBACK_SEC + 0.01)
	assert_false(kb.is_active())


# --- 野良犬 ---

func test_dog_does_not_charge_when_far() -> void:
	assert_false(StrayDog.should_charge(0.0, Config.DOG_TRIGGER_DISTANCE + 1.0))


func test_dog_charges_when_near() -> void:
	assert_true(StrayDog.should_charge(0.0, Config.DOG_TRIGGER_DISTANCE - 1.0))


func test_dog_charge_is_slower_than_cat_walk() -> void:
	# 仕様 §15: 野良犬は遅い
	assert_lt(Config.DOG_CHARGE_SPEED, Config.CAT_WALK_SPEED)


func test_dog_charges_toward_cat_and_keeps_direction() -> void:
	var dog := StrayDog.new()
	dog.position = Vector2(0.0, 0.0)
	dog.step(100.0, 1.0)  # 猫は右 -> 右へ突進
	assert_almost_eq(dog.position.x, Config.DOG_CHARGE_SPEED, 0.01)
	dog.step(-500.0, 1.0)  # 猫が左へ行っても、突進の向きは変えない
	assert_almost_eq(dog.position.x, Config.DOG_CHARGE_SPEED * 2.0, 0.01)
	dog.free()


func test_dog_stays_when_cat_far() -> void:
	var dog := StrayDog.new()
	dog.step(Config.DOG_TRIGGER_DISTANCE + 100.0, 1.0)
	assert_eq(dog.position.x, 0.0)
	dog.free()


# --- 倒れるゴミ箱 ---

func test_trash_can_stays_when_cat_far() -> void:
	assert_false(TrashCan.should_fall(0.0, Config.TRASH_TRIGGER_DISTANCE + 1.0))


func test_trash_can_falls_when_cat_near() -> void:
	assert_true(TrashCan.should_fall(0.0, Config.TRASH_TRIGGER_DISTANCE - 1.0))


func test_trash_can_falls_toward_cat() -> void:
	var can := TrashCan.new()
	can.position = Vector2(100.0, 0.0)
	can.step(80.0, 0.1)  # 猫は左
	assert_eq(can.fall_dir, -1.0)
	can.free()


func test_trash_can_stops_at_fall_angle() -> void:
	var can := TrashCan.new()
	can.step(10.0, 100.0)
	assert_almost_eq(absf(can.angle_deg), Config.TRASH_FALL_ANGLE_DEG, 0.01)
	assert_true(can.is_fallen())
	can.free()


func test_trash_can_not_fallen_at_start() -> void:
	var can := TrashCan.new()
	assert_false(can.is_fallen())
	assert_eq(can.angle_deg, 0.0)
	can.free()


# --- 倒れ切ったゴミ箱は、当たり判定を持たない(ステージのギミック。仕様書 §14) ---

func test_standing_trash_can_has_hitbox() -> void:
	var can := TrashCan.new()
	assert_true(can.has_hitbox())
	can.free()


func test_falling_trash_can_still_has_hitbox() -> void:
	var can := TrashCan.new()
	can.step(10.0, 0.1)  # 倒れ始めたばかり(まだ倒れ切っていない)
	assert_false(can.is_fallen())
	assert_true(can.has_hitbox())
	can.free()


func test_fallen_trash_can_has_no_hitbox() -> void:
	var can := TrashCan.new()
	can.step(10.0, 100.0)
	assert_true(can.is_fallen())
	assert_false(can.has_hitbox())
	can.free()
