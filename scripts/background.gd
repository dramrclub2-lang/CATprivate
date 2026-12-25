class_name Background
extends CanvasLayer
## 奥行きのある背景。奥の絵ほど、ゆっくり動く。

const SPEEDS: Dictionary = {"far": 0.12, "mid": 0.3, "near": 0.55}

var _layers: Dictionary = {}  # 名前 → 絵
var _near_b: Sprite2D
var _switch_x: float = INF


## switch_x は、手前の絵が「後半の絵」に変わる所(チェックポイント)。
func build(no: int, switch_x: float) -> void:
	layer = -10
	_switch_x = switch_x
	_add("res://assets/bg/%d_sky.png" % no)
	_layers["far"] = _add("res://assets/bg/%d_far.png" % no)
	_layers["mid"] = _add("res://assets/bg/%d_mid.png" % no)
	_layers["near"] = _add("res://assets/bg/%d_near_a.png" % no)
	_near_b = _add("res://assets/bg/%d_near_b.png" % no)
	_near_b.modulate.a = 0.0


func _add(path: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, Config.BASE_WIDTH, Config.BASE_HEIGHT)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(s)
	return s


func scroll(camera_x: float, delta: float) -> void:
	for key: String in _layers:
		(_layers[key] as Sprite2D).region_rect.position.x = roundf(camera_x * SPEEDS[key])
	_near_b.region_rect.position.x = roundf(camera_x * SPEEDS["near"])
	var target := 1.0 if camera_x > _switch_x else 0.0
	_near_b.modulate.a = move_toward(_near_b.modulate.a, target, delta)
	(_layers["near"] as Sprite2D).modulate.a = 1.0 - _near_b.modulate.a
