class_name Stone
extends Hazard
## 子供が投げた石。山なりか、まっすぐ。落ちる所に印を出す。

var arc: bool = true
var done: bool = false
var _from: Vector2
var _to: Vector2
var _sec: float = 1.0
var _t: float = 0.0


func launch(from: Vector2, to: Vector2, is_arc: bool) -> void:
	arc = is_arc
	_from = from
	_to = to
	_sec = Config.STONE_ARC_SEC if is_arc else maxf(from.distance_to(to) / Config.STONE_STRAIGHT_SPEED, 0.2)
	position = from


## 飛んでいる途中の位置。u は 0(手元)〜1(ねらった所)。1を超えても、まっすぐの石はそのまま進む。
static func path(from: Vector2, to: Vector2, u: float, is_arc: bool) -> Vector2:
	var p := from + (to - from) * u
	if is_arc:
		p.y -= 4.0 * Config.STONE_ARC_HEIGHT * u * (1.0 - u)
	return p


func hit_half() -> Vector2:
	return Config.STONE_HALF_SIZE


func has_hitbox() -> bool:
	return not done


func knockback_px() -> float:
	return Config.STONE_KNOCKBACK


func _ready() -> void:
	var s := Sprite2D.new()
	s.name = "Sprite"
	s.texture = preload("res://assets/sprites/stone.png")
	add_child(s)
	if arc:
		var mark := Sprite2D.new()
		mark.texture = preload("res://assets/sprites/landing_mark.png")
		mark.top_level = true
		mark.global_position = _to + Vector2(0.0, Config.CAT_HALF_SIZE.y)
		add_child(mark)


func _physics_process(delta: float) -> void:
	_t += delta
	var u := _t / _sec
	position = path(_from, _to, u, arc)
	(get_node("Sprite") as Sprite2D).rotation_degrees = snappedf(_t * 700.0, 90.0)
	if u >= 1.04:
		done = true
		Sound.play("stone_land")
		queue_free()
