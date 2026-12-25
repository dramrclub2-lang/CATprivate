class_name KeyBinds
extends RefCounted
## ボタンの割り当て。動作ごとに、キー1つとパッドのボタン1つを、差しかえられる。

const ACTIONS: Dictionary = {
	"move_left": "左へ動く", "move_right": "右へ動く", "move_down": "足場から降りる(+ジャンプ)",
	"jump": "ジャンプ", "dash": "ダッシュ",
}
const PAD_NAMES: Dictionary = {
	0: "A", 1: "B", 2: "X", 3: "Y", 4: "Back", 6: "Start", 7: "Lスティック", 8: "Rスティック",
	9: "LB", 10: "RB", 11: "十字上", 12: "十字下", 13: "十字左", 14: "十字右",
}


## 保存ファイルの中身を確かめて、正しいものだけ残す。
static func sanitize(raw: Dictionary) -> Dictionary:
	var out := {}
	for action: String in ACTIONS:
		var v: Variant = raw.get(action)
		if not v is Dictionary:
			continue
		var one := {}
		for part: String in ["key", "pad"]:
			var n: Variant = (v as Dictionary).get(part)
			if (n is float or n is int) and int(n) >= (1 if part == "key" else 0):
				one[part] = int(n)
		if not one.is_empty():
			out[action] = one
	return out


## 初期の割り当てに戻してから、keys の分だけ差しかえる。
static func apply(keys: Dictionary) -> void:
	InputMap.load_from_project_settings()
	for action: String in keys:
		var one: Dictionary = keys[action]
		if one.has("key"):
			var e := InputEventKey.new()
			e.physical_keycode = one["key"] as Key
			_replace(action, e)
		if one.has("pad"):
			var b := InputEventJoypadButton.new()
			b.button_index = one["pad"] as JoyButton
			b.device = -1
			_replace(action, b)


## 同じ種類(キー、またはパッドのボタン)の割り当てを、全部この1つにする。
static func _replace(action: String, event: InputEvent) -> void:
	for old in InputMap.action_get_events(action):
		if old.get_class() == event.get_class():
			InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, event)


## 画面に出す、キーの名前。
static func key_name(action: String) -> String:
	var names: PackedStringArray = []
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			names.append(_nice(OS.get_keycode_string((e as InputEventKey).physical_keycode)))
	return "/".join(names)


static func pad_name(action: String) -> String:
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton:
			var i := (e as InputEventJoypadButton).button_index
			return PAD_NAMES.get(i, "ボタン%d" % i)
	return "-"


static func _nice(n: String) -> String:
	return {"Space": "スペース", "Left": "←", "Right": "→", "Up": "↑", "Down": "↓", "Shift": "シフト"}.get(n, n)


## そのキー(またはパッドのボタン)を、今使っている動作の名前。なければ空。
static func user_of(part: String, code: int) -> String:
	for action: String in ACTIONS:
		for e in InputMap.action_get_events(action):
			if part == "key" and e is InputEventKey and (e as InputEventKey).physical_keycode == code:
				return action
			if part == "pad" and e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == code:
				return action
	return ""
