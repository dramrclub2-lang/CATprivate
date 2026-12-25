# 猫の手紙ゲーム 試作版 実装計画(v1.1)

> 実行する人へ: タスクを順に進める。各タスクのチェックボックスで進み具合を追う。
> 進み具合: タスク0〜2は完了。タスク3は作者が確認済み(数値は調整済み)。タスク4と5は計算の部分を実装済み(GUTのテスト45本が通過)。タスク6〜8も実装済み(GUTのテスト138本が通過)。次はタスク9(作者の試遊)。

**ゴール:** 仮の四角(絵の代わり)だけで、1ステージを最初から最後まで遊べる試作版を作る。
**進め方:** Godot 4.7.2(GDScript)。ロジックはテストで守り、手触りは作者が遊んで決める。
**使う道具:** Godot 4.7.2(標準版・Windows 64ビット)、GUT 9.7.1(導入済み)、git。
**仕様書:** `docs/spec.md`(v1.4・承認済み)と、`docs/spec-changes.md`(ダッシュジャンプの追加・変更メモ)。特に §19(試作版の合格条件)。

## v1.1での変更(2026-11-19)
- ダッシュジャンプを、タスク3に追加した(変更メモ 2026-11-18 の反映)。
- `config.gd` に `DASH_RESUME_PERCENT = 20` を追加した(スタミナ0の後、20%まで回復するまでダッシュ不可。Claudeの仮置き。作者が直してよい)。
- 見直しの重点に、6と7を追加した。
- タスク0に、Godotの選び方(標準版・Windows 64ビット・ZIP展開)を追記した。
- タスク8と9に、ダッシュジャンプの確認を追記した。

## この計画の範囲
- 入る: 猫の操作、スタミナ、HPと被弾、手紙を落とす・拾う、チェックポイント、ゴール、ゲームオーバー、仮の画面表示、1ステージ。敵は野良犬とゴミ箱だけ。
- 入らない(試作版を遊んだ後に、別の計画を作る): 残り4ステージ、他の敵とギミック、エンディング、タイムアタック、ギャラリー、セーブ、音、メニュー、本番の絵。
- 理由: 仕様書の一部(§20)で、試作版の後に決める項目を分けてある。手触りが固まる前に全部を作ると、作り直しが増える。

## 全体に効くルール(仕様書から、そのまま)
- 画面: 基準解像度480×270、整数倍で拡大、ドットをぼかさない。
- 最大HP9。被弾は常に-1。無敵時間なし。ノックバックあり。HP回復なし。
- 手紙の制限時間: 10秒前後(仮置き)。時間切れでゲームオーバー。
- 自動車だけは即ゲームオーバー(試作版には出さない)。
- 数値(秒数、速さ、スタミナ量など)は、1つの設定ファイル `config.gd` に集める。コードに直接書かない。
- 入力: キーボードとゲームパッドの両方。ボタンの初期値は試作版で決める(変更メモの仮置き: A/D・矢印・Space(ジャンプ)・Shift(ダッシュ)、パッドはスティックか十字・Aボタン・Xボタン)。

## 見直しの重点(仕様書が触れていないが、起きそうなこと)
1. キーボードとパッドを同時に押した時: 二重に反応しない。
2. 手紙の時間切れとHP0が同じ瞬間に起きた時: ゲームオーバーは1回だけ。
3. スタミナ0でダッシュを押し続けた時: 走りに戻り、止まらない。
4. ノックバックで壁に押し込まれた時: 地形にめり込まない。
5. ウィンドウを切り替えて戻った時: 手紙のカウントが、勝手に進まない。
6. ダッシュジャンプ中に被弾した時: 仕様書にない。仮置きは「ダッシュジャンプを解除し、スタミナの凍結も解除する」。作者の確認待ち。
7. ダッシュジャンプ中に、スタミナが0になるはずの量だった時: 凍結中は減らないので、着地までは0にならない。着地後に通常へ戻る。

## 作業の分解とモデルの割り当て
モデルの方針(`../Instructions.md` より): 安い順に、Haiku(単純で繰り返しの作業)→ Sonnet(標準の実装・テスト・中程度のデバッグ)→ Fable 5.2(設計の根幹、難しい推論、あいまいな要件だけ)。

| # | タスク | 担当モデル | 理由 | 前提 | 合格条件 | 状態 |
|---|---|---|---|---|---|---|
| 0 | Godotを入れて、空の画面を出す手順書 | Haiku | 手順書の作成だけ。判断が要らない | なし | 作者がGodotを開き、空のウィンドウを出せる | 完了 |
| 1 | プロジェクトの土台 | Sonnet | 画面設定、設定ファイル、GUTの導入。標準の実装 | 0 | 480×270で表示され、`config.gd` を読め、テストが1本通る | 完了 |
| 2 | 猫の移動(走る・止まる・ジャンプ) | Sonnet | 標準の実装とテスト | 1 | キーボードとパッドで動き、離すとすぐ止まる | 完了 |
| 3 | スタミナ、ダッシュ、ダッシュジャンプ、回復アイテム | Sonnet | 標準の実装とテスト。ダッシュジャンプの状態管理が加わった | 2 | 下の「タスク3」の合格条件 | 実装済み(手動確認待ち) |
| 4 | HP・被弾・ノックバック・手紙を落とす/拾う/飛ばされる | Sonnet | 試作版の中心。ただし仕様が細かく決まっている | 2 | 下の「タスク4」の合格条件 | 計算は実装済み(テスト通過)。被弾・拾うの接続は、タスク6・8で行う |
| 5 | チェックポイント・ゴール・ゲームオーバー・やり直し | Sonnet | 状態の切り替えの実装 | 3, 4 | 下の「タスク5」の合格条件 | 計算は実装済み(テスト通過)。画面への接続は、タスク8で行う |
| 6 | 敵2種(野良犬・倒れるゴミ箱) | Sonnet | 当たり判定と動き。標準の実装 | 4 | 当たると被弾し、ノックバックする | 完了(野良犬・ゴミ箱。倒れ切ったゴミ箱は当たり判定なし) |
| 7 | 画面の表示(HP・スタミナ・手紙の残り時間) | Haiku | 数字と棒を出すだけ。単純 | 3, 4 | 3つの値が、画面に出て更新される | 完了(d2fea51。GUTテスト通過。画面の手触りは作者確認待ち) |
| 8 | 試作ステージ1つ(仮の四角で組む) | Sonnet | 部品を組み合わせて、遊べる長さにする | 5, 6, 7 | スタートからゴールまで遊べ、途中にチェックポイントが1つある | 完了(幅6000px・空中の足場12か所。長さは約50秒で、目標の約5分には未達。試遊後に決める) |
| 9 | 作者の試遊と数値調整 | 作者が遊ぶ+Sonnetが数値を直す | 手触りは、遊ぶ人にしか決められない | 8 | 作者が「ここが変」と言った点が、設定ファイルの調整で直る | 未着手 |

Fable 5.2は、この計画では使いません。理由: 設計の根幹は、仕様書で決め切ってあります。Sonnetが同じタスクで2回つまずいたら、そのタスクだけFable 5.2に上げます。

並行できる作業: タスク3とタスク4は、タスク2の後に同時に進められる。

## ファイルの置き方
- `project.godot`(画面設定)
- `config.gd`(全部の数値)
- `scripts/cat.gd`(猫の移動とダッシュ)
- `scripts/stamina.gd`(スタミナの計算。画面と切り離す)
- `scripts/health.gd`(HPの計算。画面と切り離す)
- `scripts/letter.gd`(手紙の状態と時間切れ)
- `scripts/game_flow.gd`(チェックポイント、ゴール、ゲームオーバー)
- `scripts/enemies/stray_dog.gd`、`scripts/enemies/trash_can.gd`
- `scenes/`(猫、手紙、敵、HUD、ステージ1)
- `tests/`(GUTのテスト。計算の部分だけ)
- 理由: 計算(スタミナ・HP・手紙)を画面から切り離すと、テストで守りやすい。

---

### タスク0: Godotの導入手順書(Haiku)【完了】
- Godot 4.7.2 標準版を導入済み。手順書(`docs/setup-godot.md`)は作らずに、作者が直接導入した。

### タスク1: プロジェクトの土台(Sonnet)【完了】
- `project.godot`、`config.gd`、`tests/test_config.gd` を作成。GUT 9.7.1を導入し、テスト4本が通過(Pass 4 / Fail 0)。
- GUTの置き場所の設定は `.gut_editor_config.json`(エディタ内のパネル用)と `.gutconfig.json`(コマンドライン用)。

### タスク2: 猫の移動(Sonnet)【完了】
- 完了メモ(2026-11-19): 空中の左右操作・マリオ風の空中の勢い・入力バッファ(0.12秒)を追加。作者が「今はこれでいい」と確認。コミットは、gitが未導入のため未実施。
**Files:** Create `scripts/cat.gd`、`scenes/cat.tscn`、`tests/test_cat_input.gd`
**Interfaces — Produces:** `Cat.velocity_for(input_dir: float, on_floor: bool) -> Vector2`、`Cat.jump_requested -> bool`
- [ ] 失敗するテスト: `test_release_stops_immediately`(入力0で横速度が0)、`test_left_move_allowed`(入力-1で横速度が負)
- [ ] 実装: 離すとすぐ止まる(滑らない)。左へ戻れる。キーボードとパッドを、入力アクションで1本にまとめる
- [ ] テストを通し、手で動かして確認し、コミット

### タスク3: スタミナ、ダッシュ、ダッシュジャンプ(Sonnet)
**Files:** Create `scripts/stamina.gd`、`tests/test_stamina.gd`。Modify `scripts/cat.gd`(ダッシュジャンプの速度保持)
**Interfaces — Produces:** `Stamina.tick(delta: float, dashing: bool, frozen: bool = false) -> void`、`Stamina.can_dash() -> bool`、`Stamina.restore(percent: float) -> void`
**仕様の出どころ:** `docs/spec-changes.md`(2026-11-18)。ダッシュ中にジャンプすると、ダッシュ速度を空中で保つ。空中でダッシュボタンを離しても、着地まで速度を保つ。飛んでいる間、スタミナは減らず、回復もしない(凍結)。スタミナ切れの時は、通常ジャンプ。
- [ ] 失敗するテスト:
  - 既存: `test_dash_drains`、`test_zero_blocks_dash`(0でdashing=trueでも `can_dash()==false`)、`test_item_restores_30_percent`(シャケ=30)、`test_restore_caps_at_100`
  - 追加: `test_resume_dash_needs_20_percent`(0になった後、20%未満ではダッシュ不可。20%以上で可)
  - 追加: `test_frozen_stamina_does_not_drain_or_recover`(`frozen=true` で値が変わらない)
  - 追加: `test_dashjump_keeps_dash_speed_in_air`(ダッシュ中のジャンプで、空中の横速度がダッシュ速度のまま)
  - 追加: `test_dashjump_keeps_speed_after_release`(空中でダッシュを離しても、着地までダッシュ速度)
  - 追加: `test_no_dashjump_when_exhausted`(スタミナ切れでは、通常ジャンプの速度)
  - 追加: `test_dashjump_returns_to_normal_on_landing`(着地で凍結が解け、通常の消費・回復に戻る)
- [ ] 実装、通す、コミット
- 注意: 見直しの重点3(0でダッシュ押しっぱなし)、6、7
- 合格条件: 押している間だけ減り、0でダッシュ不可。20%回復で再開。アイテムで回復する。ダッシュジャンプで飛距離が伸び、飛行中はスタミナが動かない。

### タスク4: HPと手紙(Sonnet)
**Files:** Create `scripts/health.gd`、`scripts/letter.gd`、`tests/test_health.gd`、`tests/test_letter.gd`
**Interfaces — Produces:** `Health.hit() -> void`(常に-1)、`Health.is_dead() -> bool`、`Letter.drop(pos: Vector2) -> void`、`Letter.tick(delta: float) -> void`、`Letter.picked_up() -> void`、`Letter.expired -> bool`
- [ ] 失敗するテスト: `test_hit_always_minus_one`、`test_hp_zero_is_dead`、`test_no_invincibility`(連続で2回当たると-2)、`test_letter_expires_after_limit`、`test_pickup_stops_timer`、`test_game_over_once_when_both`(見直しの重点2)、`test_timer_pauses_when_window_unfocused`(見直しの重点5)
- [ ] 実装、通す、コミット
- 合格条件: 被弾でHP-1、手紙を落とす、少し転がる、10秒以内に拾えば続行、拾えなければゲームオーバー

### タスク5: チェックポイントとゲームの流れ(Sonnet)
**Files:** Create `scripts/game_flow.gd`、`tests/test_game_flow.gd`
**Interfaces — Consumes:** `Health`、`Letter`。**Produces:** `GameFlow.on_checkpoint(hp: int)`、`GameFlow.on_game_over() -> Vector2`(再開位置)、`GameFlow.on_goal() -> int`(残りHP)
- [ ] 失敗するテスト: `test_respawn_at_checkpoint_with_hp_at_checkpoint`、`test_respawn_at_start_before_checkpoint`、`test_goal_returns_remaining_hp`
- [ ] 実装、通す、コミット

### タスク6: 敵2種(Sonnet)
**Files:** Create `scripts/enemies/stray_dog.gd`、`scripts/enemies/trash_can.gd`、`tests/test_knockback.gd`
- [ ] 失敗するテスト: `test_knockback_not_into_wall`(見直しの重点4)、`test_hit_during_knockback_counts`
- [ ] 実装: 野良犬は遅く突進。ゴミ箱は猫が近づくと倒れる。どちらも、当たると被弾+ノックバック。通す、コミット

### タスク7: 画面の表示(Haiku)
**Files:** Create `scenes/hud.tscn`、`scripts/hud.gd`
- [ ] HP(数字)、スタミナ(棒)、手紙の残り時間(数字)を表示。値が変わったら更新
- [ ] 手で動かして確認し、コミット

### タスク8: 試作ステージ(Sonnet)
**Files:** Create `scenes/stage_prototype.tscn`
- [ ] 仮の四角で、地面・段差・スタート・チェックポイント1つ・ゴールを置く。野良犬とゴミ箱を数個、回復アイテムの置ける地点を数か所置く。長さは、ノーミスで約5分を目標にする(仕様書 §13)
- [ ] ダッシュジャンプで、飛距離が約1.7倍になる(変更メモ)。段差と敵の配置が、これで崩れないか確認する
- [ ] スタートからゴールまで、通しで遊べることを確認し、コミット

### タスク9: 試遊と数値調整(作者+Sonnet)
- [ ] 作者が遊ぶ。気になる点を伝える(例: 「手紙の10秒は短い」「ダッシュが減りすぎる」「ダッシュジャンプが強すぎる」)
- [ ] Sonnetが `config.gd` の数値だけを直す。直らない時だけ、コードを変える
- [ ] 試作版の合格条件(仕様書 §19)を、全部チェックする

---

## 見直し(自己チェック)
- 仕様書 §19 の4項目: 移動(タスク2)、被弾と手紙(4)、チェックポイントと再開(5)、設定ファイル(1)に対応している。
- 変更メモのダッシュジャンプ6項目は、タスク3のテスト名に1対1で対応させた。
- 型と名前: `Health.hit()`、`Letter.drop()`、`GameFlow.on_goal()` は、タスク間で同じ名前にした。`Stamina.tick` は引数 `frozen` を足したが、既定値ありなので、呼び出し側は壊れない。
- 範囲外のもの(残り4ステージ、エンディングなど)は、この計画に入れていない。試作版を遊んだ後に、別の計画を作る。
