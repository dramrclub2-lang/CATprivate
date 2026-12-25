class_name TitleView
extends Node2D
## 題名の画面の、動く背景と、歩く猫。

var _bg: Background
var _x: float = 240.0
var _cat: Sprite2D
var _t: float = 0.0
var _ground: TextureRect
var _logo := Sprite2D.new()
var show_logo: bool = true:
	set(on):
		show_logo = on
		_logo.visible = on


func _ready() -> void:
	_bg = Background.new()
	add_child(_bg)
	_bg.build(1, INF)
	var layer := CanvasLayer.new()
	layer.layer = -5
	add_child(layer)
	_ground = TextureRect.new()  # 1段目と、中身のタイルを並べる
	_ground.texture = _ground_texture()
	_ground.stretch_mode = TextureRect.STRETCH_TILE
	_ground.position = Vector2(0, 214)
	_ground.size = Vector2(544, 64)
	layer.add_child(_ground)
	_cat = Sprite2D.new()
	_cat.texture = preload("res://assets/sprites/cat.png")
	_cat.hframes = CatSprite.COLUMNS
	_cat.vframes = 2
	_cat.position = Vector2(76, 214 - 14)
	layer.add_child(_cat)
	_logo.texture = preload("res://assets/ui/logo.png")
	_logo.position = Vector2(240, 52)
	layer.add_child(_logo)


func _ground_texture() -> Texture2D:
	var tiles := (preload("res://assets/sprites/tiles.png") as Texture2D).get_image()
	var img := Image.create_empty(64, 64, false, tiles.get_format())
	for c in 4:
		for r in 4:
			var tile := c if r == 0 else 4 + (c * 7 + r * 3) % 3
			img.blit_rect(tiles, Rect2i(tile * 16, 0, 16, 16), Vector2i(c * 16, r * 16))
	return ImageTexture.create_from_image(img)


func _process(delta: float) -> void:
	_t += delta
	_x += 60.0 * delta
	_bg.scroll(_x, delta)
	_ground.position.x = -roundf(fmod(_x, 64.0))
	_cat.frame = CatSprite.RUN + int(_t * 9.0) % 6
