class_name Weather
extends Node2D
## 舞う葉っぱ(風のあるステージ)と、雪(雪山)。見た目だけ。

var stage_no: int = 1
var _bits: Array[Dictionary] = []
var _leaf := preload("res://assets/sprites/leaf.png")


func _ready() -> void:
	z_index = -1
	var count := 0
	if stage_no == StageCatalog.SNOWY:
		count = 70
	elif StageCatalog.has_wind(stage_no):
		count = 14
	for i in count:
		_bits.append({"p": Vector2(randf() * 480.0, randf() * 270.0), "s": randf_range(0.5, 1.0), "k": i % 3})


func _process(delta: float) -> void:
	var snow := stage_no == StageCatalog.SNOWY
	var wind := Vector2(-34.0, 46.0) if snow else Vector2(-190.0, 34.0)
	for b in _bits:
		b.p += wind * b.s * delta
		b.p.x = fposmod(b.p.x, 490.0)
		b.p.y = fposmod(b.p.y + sin(b.p.x * 0.05) * 0.3, 280.0)
	queue_redraw()


func _draw() -> void:
	for b in _bits:
		var p: Vector2 = (b.p as Vector2).round()
		if stage_no == StageCatalog.SNOWY:
			var s := 2.0 if b.s > 0.75 else 1.0
			draw_rect(Rect2(p, Vector2(s, s)), Color(1, 1, 1, 0.85))
		else:
			draw_texture_rect_region(_leaf, Rect2(p, Vector2(8, 8)), Rect2(b.k * 8, 0, 8, 8))
