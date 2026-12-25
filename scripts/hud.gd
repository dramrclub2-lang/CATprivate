class_name Hud
extends Control
## 画面の表示(HP・スタミナ・手紙の残り時間・タイム)。仕様書 §10・§8・§11 の値を出すだけ。
## 文字や割合を作る計算は static な関数に集め、テストで守る(tests/test_hud.gd)。
## 値は毎フレーム、外から渡される(計算はしない)。

const INK := Color("2a2030")
const HP_ICON := preload("res://assets/ui/paw.png")
const LETTER_ICON := preload("res://assets/sprites/letter.png")

var _hp: int = Config.MAX_HP
var _hp_pop: float = 0.0  # HPが減った直後の、強調の残り秒数
var _stamina: float = 100.0
var _resting: bool = false
var _letter: Letter = null
var _letter_side: float = 0.0  # 手紙が画面の外にある時の向き(-1=左、1=右、0=画面の中)
var _time_text: String = ""
var _best_text: String = ""
var _note: String = ""
var _note_left: float = 0.0


## 例: "HP: 7 / 9"
static func hp_text(hp: int) -> String:
	return "HP: %d / %d" % [hp, Config.MAX_HP]


## スタミナの割合(0〜100)。最大値をはみ出しても、0〜100に収める。
static func stamina_percent(value: float) -> float:
	return clampf(value / Config.STAMINA_MAX * 100.0, 0.0, 100.0)


## 手紙の表示。期限切れを最優先し、次に落ちている時の残り秒数、それ以外は運んでいる状態。
static func letter_text(on_ground: bool, expired: bool, time_left: float) -> String:
	if expired:
		return "手紙: 時間切れ"
	if on_ground:
		return "手紙: 残り %.1f 秒" % time_left
	return "手紙: 猫が運んでいる"


## 表示を更新する。letter が null(まだ手紙を落としていない)の時は、運んでいる状態として出す。
func show_values(hp: int, stamina: Stamina, letter: Letter, letter_side: float) -> void:
	if hp < _hp:
		_hp_pop = 0.4
	_hp = hp
	_stamina = stamina_percent(stamina.value)
	_resting = stamina.is_resting()
	_letter = letter
	_letter_side = letter_side
	queue_redraw()


func show_time(now: String, best: String) -> void:
	_time_text = now
	_best_text = best


## 画面の上に、短い知らせを出す。
func note(text: String, sec: float = 2.4) -> void:
	_note = text
	_note_left = sec


func _process(delta: float) -> void:
	_hp_pop = maxf(_hp_pop - delta, 0.0)
	_note_left = maxf(_note_left - delta, 0.0)


func _draw() -> void:
	_panel(Rect2(4, 4, 132, 32))
	for i in Config.MAX_HP:
		var full := i < _hp
		var pos := Vector2(9 + i * 14, 7 + (-2 if _hp_pop > 0.0 and i == _hp else 0))
		draw_texture_rect_region(HP_ICON, Rect2(pos, Vector2(12, 12)), Rect2(0 if full else 12, 0, 12, 12))
	var bar := Rect2(10, 24, 120, 7)
	draw_rect(bar.grow(1), INK)
	draw_rect(bar, Color("4a4456"))
	var col := Color("ff7a5a") if _resting else Color("ffd24a")
	draw_rect(Rect2(bar.position, Vector2(roundf(bar.size.x * _stamina / 100.0), bar.size.y)), col)
	draw_rect(Rect2(bar.position, Vector2(roundf(bar.size.x * _stamina / 100.0), 2)), col.lightened(0.45))
	if _resting:  # ここまで戻れば、またダッシュできる
		draw_rect(Rect2(bar.position.x + bar.size.x * Config.DASH_RESUME_PERCENT / 100.0, bar.position.y, 1, 7), Color.WHITE)
	_draw_letter()
	if _time_text != "":
		_panel(Rect2(364, 4, 112, 38 if _best_text != "" else 22))
		_text(Vector2(370, 20), _time_text, Color.WHITE)
		_text(Vector2(370, 37), _best_text, Color("a8c8f0"))
	if _note_left > 0.0:
		var w := _width(_note) + 20.0
		_panel(Rect2(240 - w / 2.0, 44, w, 22))
		_text(Vector2(250 - w / 2.0, 60), _note, Color("ffe27a"))


func _draw_letter() -> void:
	if _letter == null or not _letter.is_on_ground():
		return
	var left := _letter.time_left()
	var hurry := left <= Config.LETTER_HURRY_SEC
	var blink := hurry and fmod(left, 0.3) < 0.15
	_panel(Rect2(190, 4, 100, 30), Color("d8343c") if blink else Color(INK, 0.82))
	draw_texture_rect(LETTER_ICON, Rect2(197, 9, 24, 20), false)
	draw_set_transform(Vector2(230, 28), 0.0, Vector2(1.5, 1.5))
	_text(Vector2.ZERO, "%.1f" % left, Color("ffd24a") if hurry else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if _letter_side != 0.0:  # 手紙が画面の外にある時は、向きを矢印で出す
		var x := 240.0 + _letter_side * 62.0
		var d := _letter_side * 8.0
		draw_colored_polygon(PackedVector2Array([Vector2(x + d, 19), Vector2(x - d, 9), Vector2(x - d, 29)]), INK)
		draw_colored_polygon(PackedVector2Array([Vector2(x + d * 0.6, 19), Vector2(x - d * 0.7, 12), Vector2(x - d * 0.7, 26)]), Color("ffd24a"))


func _panel(r: Rect2, color: Color = Color(INK, 0.72)) -> void:
	draw_rect(Rect2(r.position + Vector2(1, 0), r.size - Vector2(2, 0)), color)
	draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(1, r.size.y - 2)), color)
	draw_rect(Rect2(r.position + Vector2(r.size.x - 1, 1), Vector2(1, r.size.y - 2)), color)


func _text(at: Vector2, text: String, color: Color) -> void:
	draw_string(get_theme_default_font(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)


func _width(text: String) -> float:
	return get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
