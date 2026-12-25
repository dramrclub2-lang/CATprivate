class_name StageMap
extends RefCounted
## ステージの地図。data/stages/stage1.txt などの文字の絵を読む(画面と切り離す)。
## 書き方は docs/ステージの作り方.md を見る。1文字=16ドット。

const SOLID := "#"
const ICE := "="
const PLATFORM := "-"

var width: int = 0  # 横のマス数
var heights: PackedInt32Array = []  # 列ごとの、地面の高さ(マス)
var ice: PackedByteArray = []  # 列ごとに、氷なら1
var platforms: Array[Vector3i] = []  # 足場(左の列, 上面の高さ, 幅)
var spawns: Array[Dictionary] = []  # 置くもの { kind: 文字, pos: 足元の位置 }
var errors: PackedStringArray = []


static func load_stage(no: int) -> StageMap:
	var map := StageMap.new()
	map.parse(FileAccess.get_file_as_string("res://data/stages/stage%d.txt" % no))
	return map


## 「@数字」で始まる行から、次の「@」までが1枚。数字は、一番下の行の高さ(マス)。
func parse(text: String) -> void:
	var base := 0
	var rows: PackedStringArray = []
	for line in text.split("\n"):
		line = line.strip_edges(false, true)
		if line.begins_with(";"):
			continue
		if line.begins_with("@"):
			_add_block(rows, base)
			base = line.substr(1).to_int()
			rows.clear()
		else:
			rows.append(line)  # 空の行も、高さ1マスとして数える
	_add_block(rows, base)


func _add_block(rows: PackedStringArray, base: int) -> void:
	while not rows.is_empty() and rows[-1] == "":  # 地面より下の空の行は、数えない
		rows.remove_at(rows.size() - 1)
	if rows.is_empty():
		return
	var cols := 0
	for r in rows:
		cols = maxi(cols, r.length())
	for c in cols:
		var h := 0
		var top := ""
		while h < rows.size() and _cell(rows, c, h) in [SOLID, ICE]:
			top = _cell(rows, c, h)
			h += 1
		if h == 0:
			errors.append("%d列目に地面がない" % (width + c))
		heights.append(base + h)
		ice.append(1 if top == ICE else 0)
	for r in rows.size():
		var run := 0
		for c in cols + 1:
			var ch := _cell(rows, c, r)
			if ch == PLATFORM:
				run += 1
				continue
			if run > 0:
				platforms.append(Vector3i(width + c - run, base + r + 1, run))
				run = 0
			if not ch in [" ", ".", SOLID, ICE]:
				spawns.append({"kind": ch, "pos": Vector2((width + c + 0.5) * Config.TILE, -(base + r) * Config.TILE)})
	width += cols


## r は、下から数えた行。
static func _cell(rows: PackedStringArray, c: int, r: int) -> String:
	if r < 0 or r >= rows.size():
		return " "
	var row := rows[rows.size() - 1 - r]
	return row[c] if c < row.length() else " "


func pixel_width() -> float:
	return width * Config.TILE


func column(x: float) -> int:
	return clampi(int(x / Config.TILE), 0, width - 1)


## その x の、地面の上面の y。
func floor_y(x: float) -> float:
	return -heights[column(x)] * Config.TILE


func is_ice(x: float) -> bool:
	return ice[column(x)] == 1


## その x と同じ高さで続く地面の、左端と右端の x。犬が段差で止まるために使う。
func level_span(x: float) -> Vector2:
	var c := column(x)
	var a := c
	var b := c
	while a > 0 and heights[a - 1] == heights[c]:
		a -= 1
	while b < width - 1 and heights[b + 1] == heights[c]:
		b += 1
	return Vector2(a * Config.TILE, (b + 1) * Config.TILE)


## 段差のそばの x を、同じ高さの地面の中で、gap だけ段差から離す。
func away_from_step(x: float, gap: float) -> float:
	var span := level_span(x)
	return clampf(x, span.x + gap, span.y - gap) if span.y - span.x >= gap * 2.0 else x


## 種類ごとの置き場所。
func positions_of(kind: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for s in spawns:
		if s.kind == kind:
			out.append(s.pos)
	return out
