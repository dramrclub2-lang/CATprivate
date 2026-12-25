# ねこのてがみ(題名は仮)

手紙をくわえた猫を、左から右へ。5つの町をぬけて、おばあさんの家まで届ける2Dアクションです。
Godot 4.7.2(標準版)で動きます。

## 遊び方
| 動き | キーボード | パッド |
|---|---|---|
| 左右 | A・D / ← → | 左スティック / 十字キー |
| ジャンプ | スペース | A |
| ダッシュ(押している間) | シフト | X |
| 足場から降りる | S か ↓ を押しながらジャンプ | 下を押しながらA |
| 一時停止 | Esc / P | Start |

- 当たると体力が1減り、手紙を落とします。10秒のうちに拾えないと、やり直しです。
- 車だけは、体力が残っていても、一度でおしまいです。
- 赤いポストが中間地点。手紙をくわえて通ると、そこから再開できます。
- 体力は、5ステージ通して持ちこし。ゴールの時の残りで、結末が4つに分かれます。

## 中身の場所
| 場所 | 中身 |
|---|---|
| `config.gd` | 速さ・秒数など、すべての数値 |
| `data/stages/` | 5ステージの地図(文字の絵)。直し方は `docs/ステージの作り方.md` |
| `assets/` | 絵と音。差し替え方は `docs/絵と音の差し替え方.md` |
| `scripts/story_text.gd` | はじまりと結末の文章 |
| `scripts/stage_catalog.gd` | ステージの名前、案内板の言葉、飾り |
| `docs/spec.md`・`docs/spec-changes.md` | 仕様書と、その後の変更 |
| `tools/` | 絵・音・地図を作ったプログラム(ゲーム本体には入らない) |

## 確かめ方
```
godot --headless --path . --import
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json -gexit
godot --headless --fixed-fps 60 --path . res://tests/autoplay.tscn -- 1
```
2行目が自動テスト、3行目は「ロボットがステージ1を最後まで歩けるか」の確認です(数字はステージ番号)。

## 書き出し
Godotの「プロジェクト」→「エクスポート」→「Windows」。設定は `export_presets.cfg` に入っています。

## 使わせてもらったもの
- 文字: DotGothic16(SIL Open Font License 1.1。全文は `assets/fonts/DotGothic16-OFL.txt`)
- エンジン: Godot Engine(MIT License)
- 参考にした資料: [sakurai-skill](https://github.com/kociden/sakurai-skill)(kociden、CC BY 4.0。非公式のまとめ)
- 絵・音・プログラムは、AI(Claude)で作りました。Steamで売る時は、申告が必要です。
