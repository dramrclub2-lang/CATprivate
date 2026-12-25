class_name Config
extends RefCounted
## ゲームの数値を、1か所に集めたファイル。
## 数値を変えたい時は、ここだけを直す。コードには数字を直接書かない。
## 「仮置き」は、試作版を遊んでから決める数値。

# --- 画面(仕様書 §3) ---
const BASE_WIDTH: int = 480
const BASE_HEIGHT: int = 270

# --- HP(仕様書 §10) ---
const MAX_HP: int = 9

# --- 手紙(仕様書 §11) ---
const LETTER_TIME_SEC: float = 10.0  # 仮置き
const LETTER_ROLL_DISTANCE: float = 40.0  # 落とした手紙が、猫の向きへ転がる距離(px)。仮置き

# --- ゲームの流れ(仕様書 §12) ---
const CHECKPOINT_COUNT_PER_STAGE: int = 1

# --- 猫の移動(タスク2)。仮置き ---
const CAT_WALK_SPEED: float = 120.0  # 横に走る速さ(px/秒)
const CAT_AIR_SPEED: float = 30.0  # 空中で左右を押した時の、目標の横の速さ(px/秒)。落下地点が少し変わる程度。仮置き
const CAT_AIR_STEER: float = 60.0  # 空中で横の速さが目標へ近づく速さ(px/秒²)。仮置き
const CAT_GRAVITY: float = 980.0  # 落ちる力(px/秒の2乗)
const CAT_JUMP_VELOCITY: float = -350.0  # ジャンプの初速(上向きがマイナス)。仮置き(旧: -300)
const CAT_DASH_JUMP_VELOCITY: float = -400.0  # ダッシュジャンプの初速。通常より高く飛ぶ。仮置き
const CAT_JUMP_BUFFER_SEC: float = 0.12  # ジャンプを押してから、この秒数の間は着地した時に跳べる。仮置き

# --- ノックバック(仕様書 §10)。仮置き ---
const KNOCKBACK_SEC: float = 0.2  # ノックバックが続く秒数。この間に別の敵に当たっても被弾

# --- 野良犬(仕様書 §15)。仮置き ---
const DOG_CHARGE_SPEED: float = 70.0  # 突進の速さ(px/秒)。走る速さ120より遅い
const DOG_TRIGGER_DISTANCE: float = 160.0  # 猫がこの距離(px)より近づくと、突進を始める
const DOG_KNOCKBACK: float = 40.0  # ノックバックの強さ(押し戻す距離 px)
const DOG_HALF_SIZE: Vector2 = Vector2(14.0, 8.0)  # 当たり判定の半分の大きさ(px)

# --- 倒れるゴミ箱(仕様書 §14)。仮置き ---
const TRASH_TRIGGER_DISTANCE: float = 60.0  # 猫がこの距離(px)より近づくと、倒れ始める
const TRASH_FALL_SPEED_DEG: float = 180.0  # 倒れる速さ(度/秒)
const TRASH_FALL_ANGLE_DEG: float = 90.0  # ここまで倒れたら止まる(度)
const TRASH_KNOCKBACK: float = 20.0  # ノックバックの強さ(押し戻す距離 px)。犬より弱い
const TRASH_HALF_SIZE: Vector2 = Vector2(8.0, 12.0)  # 当たり判定の半分の大きさ(px)

# --- 大人(道具なし)の罵声(仕様書 §15) ---
const FORCED_STOP_SEC: float = 1.0  # 仮置き

# --- スタミナ(仕様書 §8、変更メモ 2026-11-18) ---
# スタミナが0になった後、この割合まで回復するまでダッシュ不可。仮置き
const DASH_RESUME_PERCENT: int = 20
const STAMINA_MAX: float = 100.0  # 仮置き
const STAMINA_DRAIN_PER_SEC: float = 15.0  # ダッシュ中に1秒で減る量。仮置き(0まで約6.7秒。旧: 25)
const STAMINA_RECOVER_PER_SEC: float = 5.0  # 時間経過で1秒に回復する量。仮置き(旧: 10)
const CAT_DASH_SPEED: float = 240.0  # ダッシュの速さ(px/秒)。走る速さ120の2倍。仮置き(旧: 220)

# --- 回復アイテム(仕様書 §9)。スタミナの回復量(%) ---
const ITEM_CHICKEN_PERCENT: int = 10
const ITEM_SALMON_PERCENT: int = 30
const ITEM_CATFOOD_PERCENT: int = 100

# --- 当たり判定と、手紙を拾う距離。仮置き ---
const CAT_HALF_SIZE: Vector2 = Vector2(7.0, 7.0)  # 猫の当たり判定の半分の大きさ(px)
const LETTER_PICKUP_RADIUS: float = 16.0  # 猫と手紙の中心がこの距離(px)以内なら拾える
const LETTER_ENEMY_MARGIN: float = 2.0  # 手紙を敵の手前に置く時の、すき間(px)。猫が手紙の上に立っても敵に触れない。仮置き

# --- 空中の足場(塀・軒) ---
const PLATFORM_REACH_MARGIN: float = 6.0  # 足場の上面は、ジャンプの頂点より、これだけ低く置く(px)。着地できる余裕。仮置き
const PLATFORM_DROP_SEC: float = 0.25  # 下+ジャンプで足場をすり抜ける間、足場に当たらない秒数。この間に足場の下まで落ちきる。仮置き
const RESTART_WAIT_SEC: float = 0.5  # ゲームオーバーの後、この秒数が過ぎるまで、やり直しの操作を受け付けない

# --- 被弾の手応え(Sakurai-skill: specs.md ヒットストップ、effects.md 画面振動・フラッシュ)。仮置き ---
const HIT_STOP_SEC: float = 0.08  # 被弾した時、世界を止める秒数(ヒットストップ)
const HIT_SHAKE_SEC: float = 0.25  # 被弾した時、画面が揺れる秒数。最初が一番強く、だんだん弱くなる
const HIT_SHAKE_PX: float = 4.0  # 揺れの最大の大きさ(px)
const HIT_FLASH_SEC: float = 0.3  # 被弾した時、猫が点滅する秒数
const HIT_FLASH_BLINK_SEC: float = 0.05  # 点滅の間隔(秒)。見える・見えないを、この間隔で切り替える

# ======== ここから下は、製品版で足した数値(すべて仮置き。遊んで調整) ========

# --- 地形 ---
const TILE: int = 16  # 地面の1マスの大きさ(px)
const CAMERA_FLOOR_Y: float = 214.0  # 猫が立つ地面を、画面の上から何pxの所に映すか
const CAMERA_LOOK_AHEAD: float = 56.0  # 進む向きの先を、どれだけ広く映すか(px)
const CAMERA_LOOK_SPEED: float = 90.0  # 先を映す位置へ動く速さ(px/秒)
const CAMERA_RISE_RATE: float = 6.0  # 高さが変わった時に、画面がついていく速さ

# --- 氷の床(仕様書 §14) ---
const ICE_BRAKE: float = 170.0  # 氷の上で止まる強さ(px/秒²)。小さいほど、よく滑る

# --- ノックバックの見た目 ---
const KNOCKBACK_HOP: float = -110.0  # 押し戻される時に、少し浮く初速

# --- 手紙(仕様書 §11・§14) ---
const LETTER_FLY_SEC: float = 0.35  # 手紙が転がる動きの秒数。この間は拾えない
const WIND_LETTER_SCALE: float = 2.0  # 風のあるステージでは、手紙の飛ぶ距離が2倍
const LETTER_HURRY_SEC: float = 3.0  # 残りがこの秒数を切ると、急ぐ音と色になる

# --- 子供と石(仕様書 §15) ---
const KID_TRIGGER_DISTANCE: float = 210.0  # 猫がこの距離に入ると、投げ始める
const KID_WINDUP_SEC: float = 0.5  # 振りかぶる秒数(予告)
const KID_INTERVAL_SEC: float = 2.4  # 投げる間隔
const STONE_ARC_RATE: float = 0.7  # 山なりに投げる割合(残りは、まっすぐ)
const STONE_ARC_SEC: float = 0.95  # 山なりの石が落ちるまでの秒数
const STONE_ARC_HEIGHT: float = 62.0  # 山なりの高さ(px)
const STONE_STRAIGHT_SPEED: float = 190.0  # まっすぐの石の速さ(px/秒)
const STONE_HALF_SIZE: Vector2 = Vector2(4.0, 4.0)
const STONE_KNOCKBACK: float = 24.0

# --- カラス(仕様書 §15) ---
const CROW_TRIGGER_DISTANCE: float = 190.0
const CROW_CALL_SEC: float = 0.55  # 鳴いてから飛び立つまで(予告)
const CROW_SPEED: float = 150.0  # 犬(70)より速い
const CROW_HALF_SIZE: Vector2 = Vector2(9.0, 5.0)
const CROW_KNOCKBACK: float = 28.0

# --- 大人(仕様書 §15) ---
const BROOM_TRIGGER_DISTANCE: float = 66.0
const BROOM_WINDUP_SEC: float = 0.55  # 振りかぶる秒数(予告)
const BROOM_SWING_SEC: float = 0.18
const BROOM_REST_SEC: float = 1.2  # 振った後のすき。この間に通り抜ける
const BROOM_REACH: float = 26.0  # 当たる範囲の中心が、大人から何px先か
const BROOM_HALF_SIZE: Vector2 = Vector2(20.0, 14.0)
const BROOM_KNOCKBACK: float = 72.0  # 敵の中で一番強い
const SCOLD_TRIGGER_DISTANCE: float = 44.0
const SCOLD_WINDUP_SEC: float = 0.45
const SCOLD_SHOUT_SEC: float = 0.35
const SCOLD_REST_SEC: float = 2.2
const SCOLD_HALF_SIZE: Vector2 = Vector2(30.0, 28.0)

# --- 自動車と信号(仕様書 §14・§15) ---
const ROAD_TILES: int = 7  # 道路の幅(マス)
const CAR_HALF_SIZE: Vector2 = Vector2(28.0, 36.0)
const CAR_APPROACH_SEC: float = 1.3  # 奥に見えてから、猫のいる所へ来るまで(予告)
const CAR_HIT_SEC: float = 0.28  # 猫のいる所を通る秒数。この間だけ当たる
const CAR_INTERVAL_SEC: float = 3.4  # 信号のない道路に、車が来る間隔
const SIGNAL_STOP_SEC: float = 3.2  # 赤(渡れない)の秒数
const SIGNAL_GO_SEC: float = 4.4  # 青(渡れる)の秒数。点滅を含む
const SIGNAL_BLINK_SEC: float = 1.3  # 青の終わりの、点滅の秒数
const SIGNAL_CAR_TIMES: Array[float] = [0.7, 1.7, 2.6]  # 赤の間に、車が猫の所を通る時刻
const CAR_NOTICE_DISTANCE: float = 260.0  # この距離に入ると、車の音が聞こえる

# --- 雪(仕様書 §14) ---
const SNOW_TRIGGER_DISTANCE: float = 84.0
const SNOW_SHAKE_SEC: float = 0.5  # 木がゆれる秒数(予告)
const SNOW_DROP_HEIGHT: float = 74.0  # 雪が落ち始める高さ(px)
const SNOW_HALF_SIZE: Vector2 = Vector2(12.0, 8.0)
const SNOW_KNOCKBACK: float = 24.0
const BLIZZARD_FADE_SEC: float = 0.7
const BLIZZARD_HOLD_SEC: float = 2.4  # 一番見えづらい時間
const BLIZZARD_ALPHA: float = 0.84  # 見えづらさ(1で真っ白)

# --- 視界をさえぎる紙・洗濯物(仕様書 §14) ---
const PAPER_CROSS_SEC: float = 2.6  # 画面を横切る秒数

# --- 暗闇(仕様書 §14) ---
const NIGHT_COLOR: Color = Color(0.54, 0.56, 0.74)  # 夜の明るさ。1に近いほど明るい
const LAMP_LIGHT_SCALE: float = 1.7  # 街灯のあかりの大きさ

# --- 回復アイテムの出方(仕様書 §9) ---
const ITEM_SPOT_RATE: float = 0.6  # 置ける地点のうち、実際に出る割合
const ITEM_WEIGHTS: Array[int] = [50, 35, 15]  # チキン・シャケ・キャットフードの出やすさ
const ITEM_HALF_SIZE: Vector2 = Vector2(8.0, 8.0)
