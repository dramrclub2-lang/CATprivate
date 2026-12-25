class_name StoryView
extends Control
## 1枚の絵と、下の文章。はじまりと、4つの結末で使う。決定で次の行、戻るで全部とばす。

signal finished

const LETTERS_PER_SEC := 28.0
const PICTURE_UP := 56.0  # 絵を、上へずらす量(px)

var _picture: Texture2D
var _pages: Array = []
var _page: int = 0
var _shown: float = 0.0
var _title: String = ""


func _ready() -> void:
	size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)


func setup(picture: String, pages: Array, title: String = "") -> StoryView:
	_picture = load("res://assets/endings/%s.png" % picture)
	_pages = pages
	_title = title
	return self


func _process(delta: float) -> void:
	_shown += LETTERS_PER_SEC * delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
	elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.is_pressed()):
		get_viewport().set_input_as_handled()
		if _shown < (_pages[_page] as String).length():
			_shown = 9999.0
		elif _page + 1 < _pages.size():
			_page += 1
			_shown = 0.0
			Sound.play("select")
		else:
			_finish()


func _finish() -> void:
	set_process_input(false)
	finished.emit()


func _draw() -> void:
	var font := get_theme_default_font()
	draw_texture_rect(_picture, Rect2(0, -PICTURE_UP, 480, 270), false)  # 文章の箱に、人物が隠れないように
	draw_rect(Rect2(0, 198, 480, 72), Hud.INK)
	draw_rect(Rect2(0, 198, 480, 2), Color("ffe27a"))
	var text := (_pages[_page] as String).left(int(_shown))
	var y := 221.0
	for line in text.split("\n"):
		draw_string(font, Vector2(24, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		y += 22.0
	if _title != "":
		var w := font.get_string_size(_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 20.0
		Paper.panel(self, Rect2(8, 8, w, 26))
		draw_string(font, Vector2(18, 27), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paper.ACCENT)
	if _shown >= (_pages[_page] as String).length() and fmod(_shown / LETTERS_PER_SEC, 0.8) < 0.5:
		draw_colored_polygon(PackedVector2Array([Vector2(456, 254), Vector2(466, 254), Vector2(461, 261)]), Color("ffe27a"))
