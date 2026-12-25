extends Node
## 音を鳴らす係(どこからでも Sound.play("jump") のように呼ぶ)。音のファイルは assets/bgm と assets/se。

const SE_VOICES := 12  # 同時に鳴らせる効果音の数

var _bgm: AudioStreamPlayer
var _bgm_name: String = ""
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0
var _loops: Dictionary = {}  # 名前 → くり返す音
var _cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["BGM", "SE"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_bgm = _new_player("BGM")
	for i in SE_VOICES:
		_voices.append(_new_player("SE"))


func _new_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


## 0〜10 の音量を、バスに反映する。
func set_volume(bus: String, level: int) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(i, level <= 0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(level / 10.0, 0.001)))


func play_bgm(track: String) -> void:
	if track == _bgm_name:
		return
	_bgm_name = track
	_bgm.stop()
	if track == "":
		return
	var stream := load("res://assets/bgm/%s.ogg" % track) as AudioStreamOggVorbis
	stream.loop = true
	_bgm.stream = stream
	_bgm.volume_db = 0.0
	_bgm.play()


## 手紙を落としている間などに、曲を小さくする。
func duck_bgm(on: bool) -> void:
	_bgm.volume_db = -9.0 if on else 0.0


func _se(se: String) -> AudioStream:
	if not _cache.has(se):
		_cache[se] = load("res://assets/se/%s.ogg" % se)
	return _cache[se]


func play(se: String, pitch: float = 1.0) -> void:
	var p := _voices[_next]
	_next = (_next + 1) % SE_VOICES
	p.stream = _se(se)
	p.pitch_scale = pitch
	p.play()


## くり返す音(風・吹雪)を、つける・消す。
func loop(se: String, on: bool) -> void:
	if on and not _loops.has(se):
		var p := _new_player("SE")
		var stream := _se(se) as AudioStreamOggVorbis
		stream.loop = true
		p.stream = stream
		p.play()
		_loops[se] = p
	elif not on and _loops.has(se):
		(_loops[se] as AudioStreamPlayer).queue_free()
		_loops.erase(se)


func stop_loops() -> void:
	for se: String in _loops.keys():
		loop(se, false)
