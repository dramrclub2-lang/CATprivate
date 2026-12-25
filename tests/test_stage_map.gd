extends GutTest
## 地図の読みとりと、5ステージの地図が仕様書どおりかのテスト(仕様書 §12〜§15)。

const TOP := "##########"


func _map(text: String) -> StageMap:
	var m := StageMap.new()
	m.parse(text)
	return m


func test_reads_heights_and_things() -> void:
	var m := _map("; メモ\n@1\n   D\n  ##\n####")
	assert_eq(Array(m.heights), [2, 2, 3, 3])
	assert_eq(m.positions_of("D"), [Vector2(56.0, -48.0)] as Array[Vector2])
	assert_eq(m.errors.size(), 0)


func test_blocks_are_joined_side_by_side() -> void:
	var m := _map("@0\n##\n@3\n###")
	assert_eq(Array(m.heights), [1, 1, 4, 4, 4])


func test_reads_ice_and_platforms() -> void:
	var m := _map("@0\n --- \n     \n     \n##==#")
	assert_eq(Array(m.ice), [0, 0, 1, 1, 0])
	assert_eq(m.platforms, [Vector3i(1, 4, 3)] as Array[Vector3i])


func test_reports_a_hole() -> void:
	assert_eq(_map("@0\n## ##").errors.size(), 1)


func test_letter_is_moved_away_from_a_step() -> void:
	var m := _map("@0\n    ####\n########")
	assert_eq(m.away_from_step(62.0, 12.0), 52.0)
	assert_eq(m.away_from_step(66.0, 12.0), 76.0)
	assert_eq(m.away_from_step(30.0, 12.0), 30.0)


func test_every_stage_is_well_formed() -> void:
	var known := Array("DTKCBSYLoXxNZPG123456789".split(""))
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		assert_eq(m.errors.size(), 0, "ステージ%d に穴がない" % no)
		assert_eq(m.positions_of("P").size(), 1, "ステージ%d のチェックポイントは1か所" % no)
		assert_eq(m.positions_of("G").size(), 1, "ステージ%d のゴールは1か所" % no)
		assert_gt(m.positions_of("o").size(), 10, "ステージ%d に回復の地点がある" % no)
		for s in m.spawns:
			assert_true(s.kind in known, "ステージ%d の文字「%s」" % [no, s.kind])


func test_every_step_can_be_climbed_by_a_normal_jump() -> void:
	var most := floori((Cat.max_jump_rise(false) - Config.PLATFORM_REACH_MARGIN) / Config.TILE)
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		for c in range(1, m.width):
			if m.heights[c] - m.heights[c - 1] > most:
				fail_test("ステージ%d の %d列目が高すぎる" % [no, c])
				return
	pass_test("すべての段差を、ふつうのジャンプで上れる")


func test_walls_seen_from_the_right_can_be_climbed_too() -> void:
	# 手紙を拾いに、左へ戻る時も、上れなければならない
	var most := floori((Cat.max_jump_rise(false) - Config.PLATFORM_REACH_MARGIN) / Config.TILE)
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		for c in range(1, m.width):
			if m.heights[c - 1] - m.heights[c] > most:
				fail_test("ステージ%d の %d列目は、左へ戻れない" % [no, c])
				return
	pass_test("左へも戻れる")


func test_roads_are_flat() -> void:
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		for p in m.positions_of("X") + m.positions_of("x"):
			var c := m.column(p.x)
			for i in range(c - 6, c + 7):
				if m.heights[i] != m.heights[c]:
					fail_test("ステージ%d の道路(%d列目)が平らでない" % [no, c])
					return
	pass_test("道路は平ら")


## 仕様書 §14 の表。「主」は4つ以上、「少」は1つ以上で主より少ない、「無」は0。
func test_gimmicks_follow_the_spec_table() -> void:
	var table := {
		"Xx": ["少", "主", "少", "無", "少"],
		"x": ["少", "主", "少", "無", "無"],
		"=": ["少", "無", "無", "主", "主"],
		"T": ["主", "主", "主", "無", "少"],
		"N": ["無", "主", "主", "無", "無"],
		"Z": ["無", "無", "無", "主", "無"],
		"Y": ["無", "無", "無", "主", "少"],
		"L": ["無", "無", "無", "無", "主"],
	}
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		for kinds: String in table:
			var n := 0
			for k in kinds.split(""):
				n += m.ice.count(1) / 10 if k == "=" else m.positions_of(k).size()
			var want: String = table[kinds][no - 1]
			var ok: bool = n == 0 if want == "無" else (n >= 4 if want == "主" else n >= 1 and n <= 8)
			assert_true(ok, "ステージ%d の「%s」は %s(実際は%d)" % [no, kinds, want, n])
	assert_true(StageCatalog.has_wind(3) and StageCatalog.has_wind(5) and not StageCatalog.has_wind(4))


func test_every_platform_can_be_reached() -> void:
	var dash := floori((Cat.max_jump_rise(true) - Config.PLATFORM_REACH_MARGIN) / Config.TILE)
	var normal := floori((Cat.max_jump_rise(false) - Config.PLATFORM_REACH_MARGIN) / Config.TILE)
	for no in range(1, 6):
		var m := StageMap.load_stage(no)
		for p in m.platforms:
			var ok := p.y - m.heights[p.x] <= dash
			for q in m.platforms:  # 低い足場から、乗りつぐ
				ok = ok or (q != p and absi(q.x - p.x) <= 9 and q.y < p.y and p.y - q.y <= normal)
			if not ok:
				fail_test("ステージ%d の足場(%d列目)に届かない" % [no, p.x])
				return
	pass_test("すべての足場に届く")
