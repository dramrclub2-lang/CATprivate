class_name Paper
extends RefCounted
## 便せんのような見た目の、共通の箱と色。

const TEXT := Color("4a3020")
const ACCENT := Color("c0392b")
const FILL := Color("fff6e0")
const EDGE := Color("7b5438")


static func panel(on: CanvasItem, r: Rect2) -> void:
	on.draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0, 0, 0, 0.3))
	on.draw_rect(r, EDGE)
	on.draw_rect(r.grow(-2), FILL)
	on.draw_rect(r.grow(-4), Color("ecd9b0"), false, 1.0)
