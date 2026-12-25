class_name SaveData
extends RefCounted
## 記録(進み具合・自己ベスト・見た結末・設定)。仕様書 §5・§6・§16。
## 保存先は user://save.json。壊れたファイルは save_broken.json に残して、新しく始める。

const PATH := "user://save.json"
const STAGES := 5
const ENDINGS := 4

var path: String = PATH  # 書きこむ先
var story_stage: int = 0  # 次に遊ぶステージ(1〜5)。0なら、途中の記録はない
var story_hp: int = Config.MAX_HP
var cleared: Array[bool] = [false, false, false, false, false]  # タイムアタックで選べるか
var best: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]  # 自己ベスト(秒)。0なら、記録なし
var best_check: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]  # 自己ベストの時の、チェックポイントの通過タイム
var endings: Array[bool] = [false, false, false, false]
var bgm_level: int = 7
var se_level: int = 8
var shake: bool = true
var fullscreen: bool = false
var keys: Dictionary = {}  # 動作の名前 → { "key": キーの番号, "pad": ボタンの番号 }


## 結末の番号(1〜4)。残りHPで決まる(仕様書 §16)。
static func ending_for(hp: int) -> int:
	if hp >= 9:
		return 1
	if hp >= 6:
		return 2
	return 3 if hp >= 2 else 4


## ストーリーでステージをクリアした。次のステージ番号を返す。全部終わったら 0。
func clear_story_stage(no: int, hp: int) -> int:
	cleared[no - 1] = true
	if no >= STAGES:
		endings[ending_for(hp) - 1] = true
		story_stage = 0
		story_hp = Config.MAX_HP
	else:
		story_stage = no + 1
		story_hp = hp
	return story_stage


func start_story() -> void:
	story_stage = 1
	story_hp = Config.MAX_HP


## タイムを記録する。自己ベストなら true。
func record_time(no: int, sec: float, check_sec: float) -> bool:
	if best[no - 1] > 0.0 and sec >= best[no - 1]:
		return false
	best[no - 1] = sec
	best_check[no - 1] = check_sec
	return true


func has_any_cleared() -> bool:
	return true in cleared


func to_dict() -> Dictionary:
	return {
		"version": 1, "story_stage": story_stage, "story_hp": story_hp, "cleared": cleared, "best": best,
		"best_check": best_check, "endings": endings, "bgm_level": bgm_level, "se_level": se_level,
		"shake": shake, "fullscreen": fullscreen, "keys": keys,
	}


## 読んだ値は、必ず範囲を確かめて使う(手で書きかえられたファイルでも、止まらないように)。
static func from_dict(d: Dictionary) -> SaveData:
	var s := SaveData.new()
	s.story_stage = clampi(_int(d, "story_stage", 0), 0, STAGES)
	s.story_hp = clampi(_int(d, "story_hp", Config.MAX_HP), 1, Config.MAX_HP)
	s.bgm_level = clampi(_int(d, "bgm_level", s.bgm_level), 0, 10)
	s.se_level = clampi(_int(d, "se_level", s.se_level), 0, 10)
	s.shake = _bool(d.get("shake"), true)
	s.fullscreen = _bool(d.get("fullscreen"), false)
	for i in STAGES:
		s.cleared[i] = _bool(_at(d, "cleared", i), false)
		s.best[i] = _sec(_at(d, "best", i))
		s.best_check[i] = _sec(_at(d, "best_check", i))
	for i in ENDINGS:
		s.endings[i] = _bool(_at(d, "endings", i), false)
	var k: Variant = d.get("keys", {})
	if k is Dictionary:
		s.keys = KeyBinds.sanitize(k)
	return s


static func _int(d: Dictionary, key: String, fallback: int) -> int:
	var v: Variant = d.get(key, fallback)
	return int(v) if v is float or v is int else fallback


static func _bool(v: Variant, fallback: bool) -> bool:
	return v if v is bool else fallback


static func _at(d: Dictionary, key: String, i: int) -> Variant:
	var v: Variant = d.get(key)
	return v[i] if v is Array and i < (v as Array).size() else null


static func _sec(v: Variant) -> float:
	return maxf(float(v), 0.0) if (v is float or v is int) and is_finite(float(v)) else 0.0


static func load_file(from: String = PATH) -> SaveData:
	var s := _read(from)
	s.path = from
	return s


static func _read(from: String) -> SaveData:
	if not FileAccess.file_exists(from):
		return SaveData.new()
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(from)) != OK or not json.data is Dictionary:
		DirAccess.copy_absolute(from, from.get_base_dir().path_join("save_broken.json"))
		push_warning("記録ファイルが読めないので、新しく始めます: %s" % from)
		return SaveData.new()
	return from_dict(json.data)


## 書いている途中で電源が切れても、前の記録が残るように、別名で書いてから置きかえる。
func save_file() -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("記録を保存できません: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_error("記録を保存できません: %s" % error_string(err))
	return err == OK
