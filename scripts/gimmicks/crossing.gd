class_name Crossing
extends Node2D
## 道路の交差点(仕様書 §14)。信号があれば、赤の間だけ車が通る。なければ、一定の間隔で車が来る。
## 位置は、道路の中心・地面の高さ。

signal car_spawned(car: Car)

enum Light { GO, BLINK, STOP }

const CAR_SCENE_TEXTURE := preload("res://assets/sprites/car.png")

var has_signal: bool = false
var at_night: bool = false
var _t: float = 0.0
var _was: Light = Light.STOP

@onready var _signal_sprite: Sprite2D = get_node_or_null("Signal")


static func cycle_sec() -> float:
	return Config.SIGNAL_STOP_SEC + Config.SIGNAL_GO_SEC


## 歩行者用の信号の色。赤 → 青 → 青の点滅 → 赤。
static func light_at(t: float) -> Light:
	var c := fposmod(t, cycle_sec())
	if c < Config.SIGNAL_STOP_SEC:
		return Light.STOP
	return Light.BLINK if c >= cycle_sec() - Config.SIGNAL_BLINK_SEC else Light.GO


## 1周期の中で、車が猫のいる所を通る時刻。
static func car_times(with_signal: bool) -> Array[float]:
	if with_signal:
		return Config.SIGNAL_CAR_TIMES
	return [Config.CAR_APPROACH_SEC + 0.8]


## 前の時刻 t0 から今 t1 までの間に、車が奥に現れるか。
static func car_appears(t0: float, t1: float, with_signal: bool) -> bool:
	var period := cycle_sec() if with_signal else Config.CAR_INTERVAL_SEC
	var hits := car_times(with_signal)
	for hit in hits:
		var appear := hit - Config.CAR_APPROACH_SEC
		if floorf((t1 - appear) / period) > floorf((t0 - appear) / period):
			return true
	return false


func _physics_process(delta: float) -> void:
	var before := _t
	_t += delta
	if car_appears(before, _t, has_signal):
		_spawn_car()
	if _signal_sprite != null:
		var now := light_at(_t)
		var blink_on := fmod(_t, 0.3) < 0.15
		_signal_sprite.frame = 2 if now == Light.STOP else (0 if now == Light.GO or blink_on else 1)
		if now == Light.GO and _was == Light.STOP and _cat_near():
			Sound.play("walk_signal")
		_was = now


func _cat_near() -> bool:
	var cat := get_tree().get_first_node_in_group("cat") as Node2D
	return cat != null and absf(cat.global_position.x - global_position.x) < Config.CAR_NOTICE_DISTANCE


func _spawn_car() -> void:
	var car := Car.new()
	car.position.y = Car.FAR_Y
	var s := Sprite2D.new()
	s.name = "Sprite"
	s.texture = CAR_SCENE_TEXTURE
	s.hframes = 8
	s.offset.y = -40.0
	car.add_child(s)
	if at_night:
		car.add_headlight()
	add_child(car)
	car_spawned.emit(car)
	if _cat_near():
		Sound.play("car_pass")
