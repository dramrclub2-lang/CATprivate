class_name Hud
extends Control
## 画面の表示(HP・スタミナ・手紙の残り時間)。仕様書 §10・§8・§11 の値を出すだけ。
## 文字や割合を作る計算は static な関数に集め、テストで守る(tests/test_hud.gd)。
## 値は毎フレーム、外から渡される(計算はしない)。


@onready var _hp_label: Label = $HpLabel
@onready var _stamina_bar: ProgressBar = $StaminaBar
@onready var _letter_label: Label = $LetterLabel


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
func show_values(hp: int, stamina_value: float, letter: Letter) -> void:
	_hp_label.text = hp_text(hp)
	_stamina_bar.value = stamina_percent(stamina_value)
	if letter == null:
		_letter_label.text = letter_text(false, false, 0.0)
	else:
		_letter_label.text = letter_text(letter.is_on_ground(), letter.expired, letter.time_left())
