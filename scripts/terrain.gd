class_name Terrain
extends Node2D
## 地図(StageMap)から、地面・足場・道路・飾りを作る。

const GROUND_LAYER := 1
const PLATFORM_LAYER := 2
const DEPTH := 13  # 地面を、下へ何マス描くか
const TILE_COLUMNS := 14
const DECOR_GAP := Vector2i(7, 15)  # 飾りどうしの間(マス)

var _map: StageMap
var _no: int


func build(map: StageMap, no: int) -> void:
	_map = map
	_no = no
	_draw_tiles()
	_build_ground_bodies()
	_build_platform_bodies()
	_add_wall(-8.0)
	_add_wall(map.pixel_width() + 8.0)
	_place_decor()


func _tile_set() -> TileSet:
	var source := TileSetAtlasSource.new()
	source.texture = preload("res://assets/sprites/tiles.png")
	source.texture_region_size = Vector2i(Config.TILE, Config.TILE)
	for i in TILE_COLUMNS:
		source.create_tile(Vector2i(i, _no - 1))
	var ts := TileSet.new()
	ts.tile_size = Vector2i(Config.TILE, Config.TILE)
	ts.add_source(source, 0)
	return ts


func _new_layer(ts: TileSet, z: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = ts
	layer.z_index = z
	layer.collision_enabled = false
	add_child(layer)
	return layer


func _draw_tiles() -> void:
	var ts := _tile_set()
	var ground := _new_layer(ts, 0)
	var edges := _new_layer(ts, 0)
	var edges_right := _new_layer(ts, 0)
	var posts := _new_layer(ts, -2)
	var row := _no - 1
	for c in _map.width:
		var h := _map.heights[c]
		for d in DEPTH:
			var tile := 4 + (c * 7 + d * 3) % 3
			if d == 0:
				tile = 7 if _map.ice[c] == 1 else (c * 5 + c / 3) % 4
			ground.set_cell(Vector2i(c, d - h), 0, Vector2i(tile, row))
		if c > 0:
			for y in range(_map.heights[c - 1], h):
				edges.set_cell(Vector2i(c, -y - 1), 0, Vector2i(12, row))
		if c < _map.width - 1:
			for y in range(_map.heights[c + 1], h):
				edges_right.set_cell(Vector2i(c, -y - 1), 0, Vector2i(13, row))
	for p in _map.platforms:
		for i in p.z:
			var tile := 8 if i == 0 else (10 if i == p.z - 1 else 9)
			ground.set_cell(Vector2i(p.x + i, -p.y), 0, Vector2i(tile, row))
		for c: int in [p.x, p.x + p.z - 1]:
			for y in range(_map.heights[c], p.y):
				posts.set_cell(Vector2i(c, -y - 1), 0, Vector2i(11, row))


func _build_ground_bodies() -> void:
	var c := 0
	while c < _map.width:
		var a := c
		while c < _map.width and _map.heights[c] == _map.heights[a]:
			c += 1
		var h := DEPTH * Config.TILE
		_add_body(Rect2(a * Config.TILE, -_map.heights[a] * Config.TILE, (c - a) * Config.TILE, h), GROUND_LAYER, false)


func _build_platform_bodies() -> void:
	for p in _map.platforms:
		_add_body(Rect2(p.x * Config.TILE, -p.y * Config.TILE, p.z * Config.TILE, 8.0), PLATFORM_LAYER, true)


func _add_wall(x: float) -> void:
	_add_body(Rect2(x - 8.0, -3000.0, 16.0, 4000.0), GROUND_LAYER, false)


func _add_body(r: Rect2, layer: int, one_way: bool) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	body.position = r.get_center()
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var node := CollisionShape2D.new()
	node.shape = shape
	node.one_way_collision = one_way
	body.add_child(node)
	add_child(body)


## 平らな所に、飾りを並べる。道路・街灯・足場の柱などのそばは避ける。
func _place_decor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _no * 77
	var busy := {}
	for s in _map.spawns:
		var c := _map.column(s.pos.x)
		var wide: int = {"X": 7, "x": 7, "G": 9, "P": 3, "Y": 4, "K": 3, "L": 2}.get(s.kind, 0)
		for i in range(c - wide, c + wide + 1):
			busy[i] = true
	var names: Array = StageCatalog.DECOR[_no]
	var at := 6
	while at < _map.width - 8:
		var tex := load("res://assets/decor/%d_%s.png" % [_no, names[rng.randi() % names.size()]]) as Texture2D
		var cols := ceili(tex.get_width() / float(Config.TILE))
		var ok := true
		for i in cols:
			ok = ok and _map.heights[at + i] == _map.heights[at] and not busy.has(at + i) and _map.ice[at + i] == 0
		if ok:
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.position = Vector2(at * Config.TILE, -_map.heights[at] * Config.TILE - tex.get_height() + 1)
			s.z_index = -3
			add_child(s)
			at += cols + rng.randi_range(DECOR_GAP.x, DECOR_GAP.y)
		else:
			at += 1
