class_name ScreenCover
extends CanvasLayer
## 画面をさえぎるもの(仕様書 §14)。新聞紙・洗濯物・吹雪。当たり判定はない。

var _white: ColorRect
var _streaks: Array[Vector3] = []  # 吹雪のすじ(x, y, 速さ)
var _streak_view: Control
var _blizzard_t: float = -1.0  # 吹雪が始まってからの秒数。負なら、吹いていない


func _ready() -> void:
	layer = 5
	_white = ColorRect.new()
	_white.color = Color(0.93, 0.96, 1.0, 0.0)
	_white.size = Vector2(Config.BASE_WIDTH, Config.BASE_HEIGHT)
	add_child(_white)
	_streak_view = Control.new()
	_streak_view.draw.connect(_draw_streaks)
	add_child(_streak_view)
	for i in 90:
		_streaks.append(Vector3(randf() * 560.0, randf() * 280.0, randf_range(300.0, 640.0)))


## 吹雪の濃さ(0〜BLIZZARD_ALPHA)。だんだん濃くなり、しばらく続いて、晴れる。
static func blizzard_alpha(t: float) -> float:
	var fade := Config.BLIZZARD_FADE_SEC
	var total := fade * 2.0 + Config.BLIZZARD_HOLD_SEC
	if t < 0.0 or t >= total:
		return 0.0
	return Config.BLIZZARD_ALPHA * minf(minf(t / fade, (total - t) / fade), 1.0)


func start_blizzard() -> void:
	if _blizzard_t < 0.0:
		_blizzard_t = 0.0
		Sound.loop("blizzard_loop", true)


## 新聞紙か洗濯物を、右から左へ飛ばす。
func fly_paper(laundry: bool) -> void:
	Sound.play("paper")
	for i in 2:
		var s := Sprite2D.new()
		s.texture = preload("res://assets/sprites/laundry.png") if laundry else preload("res://assets/sprites/newspaper.png")
		s.hframes = 2
		add_child(s)
		var y := randf_range(70.0, 110.0) + i * 75.0
		var tw := create_tween()
		tw.tween_method(_move_paper.bind(s, y, randf() * 6.0), -0.35 * i, 1.0 + 0.0, Config.PAPER_CROSS_SEC * (1.0 + 0.35 * i))
		tw.tween_callback(s.queue_free)


func _move_paper(u: float, s: Sprite2D, y: float, phase: float) -> void:
	s.position = Vector2(lerpf(Config.BASE_WIDTH + 70.0, -70.0, u), y + sin(u * 9.0 + phase) * 24.0).round()
	s.frame = int(u * 14.0 + 10.0) % 2


func clear() -> void:
	_blizzard_t = -1.0
	_white.color.a = 0.0
	Sound.loop("blizzard_loop", false)
	_streak_view.queue_redraw()


func _process(delta: float) -> void:
	if _blizzard_t < 0.0:
		return
	_blizzard_t += delta
	_white.color.a = blizzard_alpha(_blizzard_t)
	for i in _streaks.size():
		_streaks[i].x -= _streaks[i].z * delta
		if _streaks[i].x < -20.0:
			_streaks[i].x += 540.0
	_streak_view.queue_redraw()
	if _blizzard_t > Config.BLIZZARD_FADE_SEC * 2.0 + Config.BLIZZARD_HOLD_SEC:
		clear()


func _draw_streaks() -> void:
	if _blizzard_t < 0.0:
		return
	var a := _white.color.a
	for s in _streaks:
		_streak_view.draw_line(Vector2(s.x, s.y), Vector2(s.x + s.z * 0.04, s.y - 5.0), Color(0.62, 0.72, 0.88, a), 1.0)
