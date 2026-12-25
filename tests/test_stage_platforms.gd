extends GutTest
## 試作ステージの、空中の足場(塀・軒)の配置を守るテスト。
## 数値(ジャンプの高さなど)を直した時に、届かない足場ができるのを防ぐ。

const STAGE := preload("res://scenes/stage_prototype.tscn")
const CAT := preload("res://scenes/cat.tscn")


func _stage() -> Node:
	return autofree(STAGE.instantiate())


func _platforms(stage: Node) -> Array[Node]:
	return stage.get_node("Platforms").get_children()


func _shape_of(body: Node) -> RectangleShape2D:
	return (body.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D


## 地面の上面の y。
func _ground_top(stage: Node) -> float:
	var ground := stage.get_node("Ground") as StaticBody2D
	return ground.position.y - _shape_of(ground).size.y / 2.0


## 足場の上面が、地面から何px上か。
func _height_above_ground(stage: Node, platform: Node2D) -> float:
	return _ground_top(stage) - (platform.position.y - _shape_of(platform).size.y / 2.0)


func test_stage_has_platforms() -> void:
	assert_gt(_platforms(_stage()).size(), 5)


func test_platforms_are_one_way() -> void:
	# 下からは通り抜けて乗れる。上からは着地できる
	for p in _platforms(_stage()):
		var shape_node := p.get_node("CollisionShape2D") as CollisionShape2D
		assert_true(shape_node.one_way_collision, "%s は片側だけ当たる足場" % p.name)


func test_platforms_inside_stage() -> void:
	for p: Node2D in _platforms(_stage()):
		var half := _shape_of(p).size.x / 2.0
		assert_gte(p.position.x - half, 0.0, "%s は左端の内側" % p.name)
		assert_lte(p.position.x + half, Config.STAGE_WIDTH, "%s は右端の内側" % p.name)


func test_normal_platforms_reachable_by_normal_jump() -> void:
	var stage := _stage()
	var limit := Cat.max_jump_rise(false) - Config.PLATFORM_REACH_MARGIN
	for p: Node2D in _platforms(stage):
		if p.is_in_group("dash_only"):
			continue
		assert_lte(_height_above_ground(stage, p), limit, "%s は通常ジャンプで届く高さ" % p.name)


func test_dash_only_platforms_need_dash_jump() -> void:
	# ダッシュジャンプ専用の足場: 通常ジャンプでは届かず、ダッシュジャンプなら届く
	var stage := _stage()
	var normal_limit := Cat.max_jump_rise(false) - Config.PLATFORM_REACH_MARGIN
	var dash_limit := Cat.max_jump_rise(true) - Config.PLATFORM_REACH_MARGIN
	var count := 0
	for p: Node2D in _platforms(stage):
		if not p.is_in_group("dash_only"):
			continue
		count += 1
		var h := _height_above_ground(stage, p)
		assert_gt(h, normal_limit, "%s は通常ジャンプでは届かない高さ" % p.name)
		assert_lte(h, dash_limit, "%s はダッシュジャンプで届く高さ" % p.name)
	assert_gt(count, 0, "ダッシュジャンプ専用の足場が、1つはある")


func test_platforms_on_layer_2_and_cat_collides_with_it() -> void:
	# 足場は層2。猫は層1と層2に当たる。手紙の探索で、地面と足場を分けて探すため
	for p: CollisionObject2D in _platforms(_stage()):
		assert_eq(p.collision_layer, 2, "%s は層2" % p.name)
	var cat := autofree(CAT.instantiate()) as CollisionObject2D
	assert_eq(cat.collision_mask & 3, 3)
