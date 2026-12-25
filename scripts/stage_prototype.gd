extends Node2D
## 試作ステージ1つ。猫・敵・手紙・チェックポイント・ゴール・画面表示を、つなぐ。
## 流れの計算は StageRun(テスト済み)。ここは、画面の動きだけ。

enum Phase { PLAYING, GAME_OVER, GOAL }

# 当たり判定の層(ビットの値)。地面・段差は層1、空中の足場は層2。猫は両方に当たる
const GROUND_LAYER := 1
const PLATFORM_LAYER := 2

var _run: StageRun
var _start_pos: Vector2  # 猫のスタート位置(ゴールの後に、最初から始める時に使う)
var _phase: Phase = Phase.PLAYING
var _phase_time: float = 0.0  # ゲームオーバーになってからの秒数
var _facing: float = 1.0  # 猫の向き(最後に押した左右)
var _enemy_start: Dictionary = {}  # 敵 → 最初の位置(やり直しで戻す)
var _feedback := HitFeedback.new()  # 被弾の手応え(ヒットストップ・揺れ・点滅)

@onready var _cat: Cat = $Cat
@onready var _hud: Hud = $HudLayer/Hud
@onready var _message: Label = $HudLayer/MessageLabel
@onready var _letter_mark: ColorRect = $LetterMark
@onready var _checkpoint: Area2D = $Checkpoint
@onready var _goal: Area2D = $Goal
@onready var _camera: Camera2D = $Cat/Camera2D
@onready var _dogs: Node = $Dogs
@onready var _trash_cans: Node = $TrashCans


func _ready() -> void:
	_start_pos = _cat.global_position
	_run = StageRun.new(_start_pos)
	_camera.limit_left = 0
	_camera.limit_right = int(Config.STAGE_WIDTH)
	_camera.limit_top = 0
	_camera.limit_bottom = Config.BASE_HEIGHT
	_letter_mark.size = Config.LETTER_MARK_SIZE
	_message.visible = false
	for enemy: Node2D in _enemies():
		_enemy_start[enemy] = enemy.position
	_checkpoint.body_entered.connect(_on_checkpoint_entered)
	_goal.body_entered.connect(_on_goal_entered)


## 今、猫に当たる敵とギミック。倒れ切ったゴミ箱は、当たり判定がないので入らない。
func _hit_targets() -> Array[Node]:
	var targets: Array[Node] = _dogs.get_children()
	for can: TrashCan in _trash_cans.get_children():
		if can.has_hitbox():
			targets.append(can)
	return targets


func _enemies() -> Array[Node]:
	return _dogs.get_children() + _trash_cans.get_children()


func _physics_process(delta: float) -> void:
	_feedback.tick(delta)
	if _phase == Phase.PLAYING:
		_play(delta)
	elif _phase == Phase.GAME_OVER or _phase == Phase.GOAL:
		_phase_time += delta
		if StageRun.restart_ready(_phase_time) and Input.is_action_just_pressed("ui_accept"):
			_restart(_phase == Phase.GOAL)  # ゴール後は最初から。ゲームオーバー後はチェックポイントから
	_update_screen()


func _play(delta: float) -> void:
	# ヒットストップの間は、猫・敵・手紙の時間を止める
	if _feedback.is_frozen():
		_set_actors_active(false)
		return
	_set_actors_active(true)
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		_facing = dir
	_check_enemy_hits()
	if _feedback.is_frozen():
		return  # 今回被弾したら、この1フレームは、ここで止める
	_run.try_pick_up(_cat.global_position)
	if _run.tick(delta, get_window().has_focus()):
		_enter_game_over()


## 敵と猫の四角が重なったら被弾。ノックバックで押し戻し、手紙を落とす。
func _check_enemy_hits() -> void:
	for enemy: Node2D in _hit_targets():
		var half := _enemy_half_size(enemy)
		var touching := Knockback.overlaps(_cat.global_position, Config.CAT_HALF_SIZE, enemy.global_position, half)
		if _run.is_new_contact(enemy.get_instance_id(), touching):
			_on_hit(enemy)


func _enemy_half_size(enemy: Node2D) -> Vector2:
	return Config.DOG_HALF_SIZE if enemy is StrayDog else Config.TRASH_HALF_SIZE


func _enemy_knockback(enemy: Node2D) -> float:
	return Config.DOG_KNOCKBACK if enemy is StrayDog else Config.TRASH_KNOCKBACK


func _on_hit(enemy: Node2D) -> void:
	var dir := Knockback.push_direction(_cat.global_position.x, enemy.global_position.x)
	var target_x := Knockback.landing_x(_cat.global_position.x, dir, _enemy_knockback(enemy), 0.0, Config.STAGE_WIDTH)
	_cat.move_and_collide(Vector2(target_x - _cat.global_position.x, 0.0))  # 壁にはめり込まない
	_run.on_hit(_cat.global_position, _facing)
	_run.move_letter_clear_of_enemies(_cat.global_position.x, _enemy_spans())
	_settle_letter()
	_feedback.on_hit()
	_set_actors_active(false)


## 今、当たり判定のある敵の「中心のx」と「当たり判定の半分の幅」。手紙を敵の手前に置くために使う。
func _enemy_spans() -> Array[Vector2]:
	var spans: Array[Vector2] = []
	for enemy: Node2D in _hit_targets():
		spans.append(Vector2(enemy.global_position.x, _enemy_half_size(enemy).x))
	return spans


## 落ちた手紙を、置ける面の上に置く(空中や壁の中に残さない)。
## 地面や段差は、真上から見て最初にある面。空中の足場は、猫より下にあるものだけ
## (猫が足場の下にいる時に、手紙を上の足場へ置かないため)。高い方の面を選ぶ。
func _settle_letter() -> void:
	if not _run.letter.is_on_ground():
		return
	var x := clampf(_run.letter.position.x, 0.0, Config.STAGE_WIDTH)
	var bottom := float(Config.BASE_HEIGHT)
	var ground_y := _surface_y(Vector2(x, 0.0), bottom, GROUND_LAYER)
	var platform_y := _surface_y(Vector2(x, _cat.global_position.y), bottom, PLATFORM_LAYER)
	var surface_y := minf(ground_y, platform_y)
	if is_inf(surface_y):
		return
	_run.letter.position = Vector2(x, surface_y - Config.LETTER_MARK_SIZE.y / 2.0)


## 上から下へ線を引いて、最初に当たる面の y を返す。何にも当たらなければ INF。
func _surface_y(from: Vector2, bottom: float, layer_mask: int) -> float:
	var query := PhysicsRayQueryParameters2D.create(from, Vector2(from.x, bottom), layer_mask)
	query.exclude = [_cat.get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return INF if hit.is_empty() else hit.position.y


func _on_checkpoint_entered(body: Node2D) -> void:
	if body == _cat and _phase == Phase.PLAYING:
		_run.on_checkpoint($Checkpoint/RespawnPoint.global_position)


func _on_goal_entered(body: Node2D) -> void:
	if body == _cat and _phase == Phase.PLAYING:
		_phase = Phase.GOAL
		_phase_time = 0.0
		_set_actors_active(false)
		_message.text = "ゴール！\n残りHP: %d / %d\nEnter か Space で最初から" % [_run.on_goal(), Config.MAX_HP]
		_message.visible = true


func _enter_game_over() -> void:
	_phase = Phase.GAME_OVER
	_phase_time = 0.0
	_set_actors_active(false)
	_message.text = "ゲームオーバー\nEnter か Space でやり直し"
	_message.visible = true


## やり直し。from_start が true なら、チェックポイントも忘れて、最初から(ゴールの後)。
func _restart(from_start: bool = false) -> void:
	if from_start:
		_run = StageRun.new(_start_pos)
	_cat.global_position = _run.restart()
	_cat.velocity = Vector2.ZERO
	_cat.jump_buffer = 0.0
	_cat.air_speed_x = 0.0
	_cat.drop_timer = 0.0
	_cat.dash_jumping = false
	_cat.stamina = Stamina.new()
	for enemy: Node2D in _enemies():
		_reset_enemy(enemy)
	_message.visible = false
	_phase = Phase.PLAYING
	_set_actors_active(true)


func _reset_enemy(enemy: Node2D) -> void:
	enemy.position = _enemy_start[enemy]
	if enemy is StrayDog:
		(enemy as StrayDog).charging = false
	elif enemy is TrashCan:
		var can := enemy as TrashCan
		can.angle_deg = 0.0
		can.fall_dir = 0.0
		can.rotation = 0.0


## ゲームオーバーとゴールの間は、猫と敵を止める。
func _set_actors_active(active: bool) -> void:
	_cat.set_physics_process(active)
	_cat.set_process_unhandled_input(active)
	for enemy: Node2D in _enemies():
		enemy.set_physics_process(active)


func _update_screen() -> void:
	_camera.offset = _feedback.shake_offset()
	var visible_now := not _feedback.is_flashing() or HitFeedback.flash_visible(_feedback.flash_time_left())
	_cat.modulate = Color.WHITE if visible_now else Color(2.0, 2.0, 2.0)  # 点滅: 白く光る
	_hud.show_values(_run.health.hp, _cat.stamina.value, _run.letter)
	_letter_mark.visible = _run.letter.is_on_ground()
	_letter_mark.position = _run.letter.position - Config.LETTER_MARK_SIZE / 2.0
