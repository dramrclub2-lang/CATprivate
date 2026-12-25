class_name BoardLabel
extends Control
## 案内板の言葉。画面の下に出す。

var _text: String = ""


func _ready() -> void:
	size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_text(text: String) -> void:
	if text != _text:
		_text = text
		queue_redraw()


func _draw() -> void:
	if _text == "":
		return
	var font := get_theme_default_font()
	var w := minf(font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 24.0, 476.0)
	var r := Rect2(240 - w / 2.0, 238, w, 26)
	draw_rect(r, Color("7b5438"))
	draw_rect(r.grow(-2), Color("fff1d0"))
	draw_string(font, Vector2(r.position.x, 256), _text, HORIZONTAL_ALIGNMENT_CENTER, w, 16, Color("4a3020"))
