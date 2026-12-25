class_name GalleryView
extends Control
## 見た結末を、見返す画面。まだ見ていない結末は、条件だけを出す。

signal chosen(no: int)
signal cancelled

var seen: Array[bool] = []
var index: int = 0
var _pictures: Array[Texture2D] = []


func _ready() -> void:
	size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	for i in SaveData.ENDINGS:
		_pictures.append(load("res://assets/endings/end_%d.png" % (i + 1)))


static func card_rect(i: int) -> Rect2:
	return Rect2(28 + (i % 2) * 220, 34 + (i / 2) * 106, 204, 98)


func _input(event: InputEvent) -> void:
	var next := index
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		next = index ^ 1
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		next = index ^ 2
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.play("cancel")
		cancelled.emit()
		return
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_open()
		return
	elif event is InputEventMouseButton and event.is_pressed():
		for i in SaveData.ENDINGS:
			if card_rect(i).has_point((event as InputEventMouseButton).position):
				index = i
				_open()
				return
	if next != index:
		index = next
		Sound.play("select")
		queue_redraw()


func _open() -> void:
	if seen[index]:
		Sound.play("decide")
		chosen.emit(index + 1)
	else:
		Sound.play("cancel")
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(0, 0, 480, 270), Color("3a2c3c"))
	draw_string(font, Vector2(0, 23), "ギャラリー  %d / %d" % [seen.count(true), SaveData.ENDINGS], HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color("ffe27a"))
	for i in SaveData.ENDINGS:
		var r := card_rect(i)
		if i == index:
			draw_rect(r.grow(3), Menu.SELECTED)
		draw_rect(r, Color("1e1826"))
		if seen[i]:
			draw_texture_rect_region(_pictures[i], r.grow(-2), Rect2(40, 74, 400, 188))
		else:
			draw_string(font, r.position + Vector2(0, 56), "? ? ?", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, Color("8a7e94"))
	var note: String = StoryText.ENDING_TITLES[index] if seen[index] else "まだ見ていない結末。" + StoryText.ENDING_HINTS[index]
	draw_string(font, Vector2(0, 262), note, HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color.WHITE)
