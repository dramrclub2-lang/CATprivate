class_name MessagePanel
extends Control
## 画面の真ん中の大きな知らせ(ゲームオーバー・ゴール)。

var _title: String = ""
var _sub: String = ""


func _ready() -> void:
	size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func show_text(title: String, sub: String) -> void:
	_title = title
	_sub = sub
	visible = true
	queue_redraw()


func hide_panel() -> void:
	visible = false


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(0, 92, 480, 74), Color(Hud.INK, 0.86))
	draw_rect(Rect2(0, 92, 480, 2), Color("ffe27a"))
	draw_rect(Rect2(0, 164, 480, 2), Color("ffe27a"))
	draw_set_transform(Vector2(0, 126), 0.0, Vector2(1.5, 1.5))
	draw_string(font, Vector2.ZERO, _title, HORIZONTAL_ALIGNMENT_CENTER, 320, 16, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	draw_string(font, Vector2(0, 152), _sub, HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color("ffe27a"))
