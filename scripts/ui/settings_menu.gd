class_name SettingsMenu
extends Menu
## 設定(音量・画面の揺れ・全画面・ボタンの割り当て)。題名の画面と、一時停止の両方から開く。

signal closed

const RESERVED: Array[int] = [KEY_ESCAPE, KEY_ENTER, KEY_P]  # 決定・戻る・一時停止に使うので、割り当てられない

var save: SaveData
var _in_keys: bool = false
var _waiting: String = ""  # 新しいボタンを待っている動作


func _ready() -> void:
	super()
	chosen.connect(_on_chosen)
	adjusted.connect(_on_adjusted)
	cancelled.connect(_on_cancelled)
	_show_top()


func _show_top(at: int = 0) -> void:
	_in_keys = false
	setup("設定", [
		{"id": "bgm", "text": "音楽の大きさ", "value": "← %d →" % save.bgm_level, "help": "左右で変える(0で消える)"},
		{"id": "se", "text": "効果音の大きさ", "value": "← %d →" % save.se_level, "help": "左右で変える(0で消える)"},
		{"id": "shake", "text": "画面の揺れ", "value": "あり" if save.shake else "なし", "help": "画面酔いしやすい人は「なし」に"},
		{"id": "fullscreen", "text": "全画面", "value": "オン" if save.fullscreen else "オフ", "help": "画面いっぱいに映す"},
		{"id": "keys", "text": "ボタンの割り当て", "value": ">", "help": "キーボードとパッドのボタンを変える"},
		{"id": "back", "text": "もどる", "help": "設定は、自動で保存される"},
	] as Array[Dictionary], Rect2(90, 40, 300, 170), at)
	queue_redraw()


func _show_keys(at: int = 0) -> void:
	_in_keys = true
	var rows: Array[Dictionary] = []
	for action: String in KeyBinds.ACTIONS:
		var value := "キーかボタンを押す" if action == _waiting else "%s | %s" % [KeyBinds.key_name(action), KeyBinds.pad_name(action)]
		rows.append({"id": action, "text": KeyBinds.ACTIONS[action], "value": value, "help": "決定を押してから、新しいキーかボタンを押す"})
	rows.append({"id": "reset", "text": "最初の割り当てに戻す", "help": "すべて、買った時のままに戻る"})
	rows.append({"id": "back", "text": "もどる"})
	setup("ボタンの割り当て(キー | パッド)", rows, Rect2(30, 36, 420, 192), at)
	queue_redraw()


func _on_chosen(id: String) -> void:
	if _in_keys:
		match id:
			"back":
				_show_top(4)
			"reset":
				save.keys = {}
				KeyBinds.apply(save.keys)
				save.save_file()
				_show_keys(index)
			_:
				_waiting = id
				active = false
				_show_keys(index)
		return
	match id:
		"back":
			closed.emit()
		"keys":
			_show_keys()
		"shake", "fullscreen":
			_on_adjusted(id, 1)


func _on_adjusted(id: String, dir: int) -> void:
	match id:
		"bgm":
			save.bgm_level = clampi(save.bgm_level + dir, 0, 10)
		"se":
			save.se_level = clampi(save.se_level + dir, 0, 10)
		"shake":
			save.shake = not save.shake
		"fullscreen":
			save.fullscreen = not save.fullscreen
		_:
			return
	apply_settings(save)
	save.save_file()
	Sound.play("select")
	_show_top(index)


## 記録にある設定を、実際の音・画面・ボタンに反映する。
static func apply_settings(s: SaveData) -> void:
	Sound.set_volume("BGM", s.bgm_level)
	Sound.set_volume("SE", s.se_level)
	KeyBinds.apply(s.keys)
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if s.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	var now := DisplayServer.window_get_mode()
	if s.fullscreen != (now == DisplayServer.WINDOW_MODE_FULLSCREEN):  # 最大化した窓を、勝手に縮めない
		DisplayServer.window_set_mode(want)


func _on_cancelled() -> void:
	if _in_keys:
		_show_top(4)
	else:
		closed.emit()


## 割り当てを待っている間は、次に押したキーかボタンを受け取る。
func _input(event: InputEvent) -> void:
	if _waiting == "":
		super(event)
		return
	var is_key := event is InputEventKey
	if not (is_key or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	var code: int = (event as InputEventKey).physical_keycode if is_key else (event as InputEventJoypadButton).button_index
	var action := _waiting
	_waiting = ""
	if is_key and code == KEY_ESCAPE:
		Sound.play("cancel")
		_show_keys(index)
	else:
		var ok := _assign(action, "key" if is_key else "pad", code)
		_show_keys(index)
		if not ok:
			Sound.play("cancel")
			heading = "そのボタンは、もう使われている"
	set_deferred("active", true)  # 今押したキーで、選択肢まで動かないように


func _assign(action: String, part: String, code: int) -> bool:
	var user := KeyBinds.user_of(part, code)
	if (part == "key" and code in RESERVED) or (user != "" and user != action):
		return false
	var one: Dictionary = save.keys.get(action, {})
	one[part] = code
	save.keys[action] = one
	KeyBinds.apply(save.keys)
	save.save_file()
	Sound.play("decide")
	return true
