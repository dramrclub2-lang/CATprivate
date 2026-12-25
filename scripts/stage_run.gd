class_name StageRun
extends RefCounted
## ステージ1回分の流れ(画面と切り離す)。HP・手紙・ゲームオーバー・チェックポイントを、つなぐ。
## 画面の動き(猫を動かす、四角を出す)は、stage.gd が行う。

var health: Health
var letter: Letter
var game_over: GameOver
var _flow: GameFlow
var _touching: Dictionary = {}  # 敵のID → 今、猫と重なっているか


## start_hp は、ストーリーモードで前のステージから持ち越したHP(仕様書 §5)。
func _init(start_pos: Vector2, start_hp: int = Config.MAX_HP) -> void:
	_flow = GameFlow.new(start_pos, start_hp)
	_reset(start_hp)


## HP・手紙・ゲームオーバー判定を新しくする。ゲームオーバー判定は、やり直しのたびに作り直す。
func _reset(hp: int) -> void:
	health = Health.new()
	health.hp = hp
	letter = Letter.new()
	game_over = GameOver.new()
	_touching.clear()


## 被弾。HPが1減り、手紙を落とす。
func on_hit(cat_pos: Vector2, facing: float, letter_scale: float = 1.0) -> void:
	health.hit()
	letter.drop(cat_pos, facing, letter_scale)


## 同じ敵には、猫がいったん離れるまで、もう一度は当たらない(壁際で1フレームごとに被弾するのを防ぐ)。
## 今回、新しく当たった時だけ true。
func is_new_contact(enemy_id: int, touching: bool) -> bool:
	var was_touching: bool = _touching.get(enemy_id, false)
	_touching[enemy_id] = touching
	return touching and not was_touching


## 手紙の x を、敵の上や向こう側に落とさない位置へ直す。
## 猫と手紙の間に敵がいる、または手紙が敵に重なる時は、猫に近い敵の、猫の側の手前へ置く
## (そのまま置くと、拾いに行く時に敵にまた当たってしまい、拾えない)。
## enemies は Vector2(中心のx, 当たり判定の半分の幅) の配列。
static func letter_x_clear_of_enemies(cat_x: float, letter_x: float, enemies: Array[Vector2]) -> float:
	var low := minf(cat_x, letter_x)
	var high := maxf(cat_x, letter_x)
	var best_x := letter_x
	var best_gap := INF
	for enemy in enemies:
		var reach := enemy.y + Config.CAT_HALF_SIZE.x + Config.LETTER_ENEMY_MARGIN
		if enemy.x + reach < low or enemy.x - reach > high:
			continue  # 猫と手紙の間にも、手紙の位置にもかからない
		var edge := enemy.x - reach if cat_x < enemy.x else enemy.x + reach
		var gap := absf(edge - cat_x)
		if gap < best_gap:
			best_gap = gap
			best_x = edge
	return best_x


## 落ちた手紙を、敵に重ならない・向こう側にならない位置へ動かす。落ちていなければ何もしない。
func move_letter_clear_of_enemies(cat_x: float, enemies: Array[Vector2]) -> void:
	if not letter.is_on_ground():
		return
	letter.position.x = letter_x_clear_of_enemies(cat_x, letter.position.x, enemies)


## 手紙を拾う。猫が近くにいて、制限時間内の手紙だけ拾える。拾えたら true。
func try_pick_up(cat_pos: Vector2) -> bool:
	if not letter.is_on_ground():
		return false
	if cat_pos.distance_to(letter.position) > Config.LETTER_PICKUP_RADIUS:
		return false
	return letter.picked_up()


## 1フレーム分。今回ゲームオーバーになった時だけ true。
func tick(delta: float, window_focused: bool) -> bool:
	letter.tick(delta, window_focused)
	return game_over.check(health.is_dead(), letter.expired)


## チェックポイントを通った。今のHPと一緒に覚える。
func on_checkpoint(pos: Vector2) -> void:
	_flow.on_checkpoint(pos, health.hp)


## やり直し。再開する位置を返す。HP・手紙・ゲームオーバー判定は新しくなる。
func restart() -> Vector2:
	var pos := _flow.on_game_over()
	_reset(_flow.respawn_hp())
	return pos


## ゴール。残りHPを返す。
func on_goal() -> int:
	return _flow.on_goal(health)


## ゲームオーバーになってから、やり直しの操作を受け付けてよいか(押しっぱなしで、すぐ再開しないため)。
static func restart_ready(seconds_since_game_over: float) -> bool:
	return seconds_since_game_over >= Config.RESTART_WAIT_SEC
