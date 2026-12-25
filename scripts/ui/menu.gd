class_name Menu
extends Control
## 縦に並んだ選択肢。上下で選び、決定か戻るを知らせる。選んでいる項目の説明を、下に出す。

signal chosen(id: String)
signal adjusted(id: String, dir: int)  # 左右を押した時(音量など)
signal cancelled

var row: float = 22.0
const SELECTED := Color("ffd24a")

var heading: String = ""
var entries: Array[Dictionary] = []  # { id, text, help, value(右側に出す文字), locked(選べない) }
var index: int = 0
var box := Rect2(120, 60, 240, 150)
var active: bool = true  # キーの割り当て待ちの間は false


func _ready() -> void:
	size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(title: String, items: Array[Dictionary], area: Rect2, start: int = 0) -> Menu:
	heading = title
	entries = items
	box = area
	index = clampi(start, 0, items.size() - 1)
	return self


## 次の項目の番号。端まで行ったら、反対の端へ回る。
static func wrap_index(now: int, step: int, count: int) -> int:
	return posmod(now + step, count)


func _input(event: InputEvent) -> void:
	if not active or not visible:
		return
	if event is InputEventMouse:
		_on_mouse(event as InputEventMouse)
		return
	if event.is_action_pressed("ui_down", true):
		_select(wrap_index(index, 1, entries.size()))
	elif event.is_action_pressed("ui_up", true):
		_select(wrap_index(index, -1, entries.size()))
	elif event.is_action_pressed("ui_left", true):
		adjusted.emit(entries[index].id, -1)
	elif event.is_action_pressed("ui_right", true):
		adjusted.emit(entries[index].id, 1)
	elif event.is_action_pressed("ui_accept"):
		_decide()
	elif event.is_action_pressed("ui_cancel"):
		Sound.play("cancel")
		cancelled.emit()
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _on_mouse(event: InputEventMouse) -> void:
	for i in entries.size():
		if _row_rect(i).has_point(event.position):
			if i != index:
				_select(i)
			if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				_decide()
			return


func _select(i: int) -> void:
	if i != index:
		Sound.play("select")
	index = i
	queue_redraw()


func _decide() -> void:
	if entries[index].get("locked", false):
		Sound.play("cancel")
		return
	Sound.play("decide")
	chosen.emit(entries[index].id)


func _row_rect(i: int) -> Rect2:
	var top := box.position.y + (30.0 if heading != "" else 8.0)
	return Rect2(box.position.x + 6.0, top + i * row, box.size.x - 12.0, row)


func _draw() -> void:
	var font := get_theme_default_font()
	Paper.panel(self, box)
	if heading != "":
		draw_string(font, box.position + Vector2(0, 21), heading, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 16, Paper.ACCENT)
	for i in entries.size():
		var e := entries[i]
		var r := _row_rect(i)
		if i == index:
			draw_rect(r.grow_individual(0, -1, 0, -1), SELECTED)
		var col := Color("a89a8c") if e.get("locked", false) else Paper.TEXT
		draw_string(font, r.position + Vector2(10, row - 5), e.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
		if e.has("value"):
			draw_string(font, r.position + Vector2(0, row - 5), e.value, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 10, 16, col)
	var help: String = entries[index].get("help", "")
	if help != "":
		draw_rect(Rect2(0, 246, 480, 24), Hud.INK)
		draw_string(font, Vector2(0, 264), help, HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color.WHITE)
