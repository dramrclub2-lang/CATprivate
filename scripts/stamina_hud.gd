class_name StaminaHud
extends Label
## スタミナの数字と状態を画面に出す(作者の確認用の仮の表示)。
## 文字を作る計算は、static な関数に集め、テストで守る。


## 例: "スタミナ: 73 / 100"。回復待ちの時は後ろに「回復待ち」を付ける。
static func status_text(value: float, resting: bool) -> String:
	var text := "スタミナ: %d / %d" % [roundi(value), int(Config.STAMINA_MAX)]
	if resting:
		text += "  回復待ち"
	return text


## 消費と回復の速さ(1秒あたり)。数値を見て判断できるように出す。
static func rates_text() -> String:
	return "消費 %d/秒 ・ 回復 %d/秒" % [int(Config.STAMINA_DRAIN_PER_SEC), int(Config.STAMINA_RECOVER_PER_SEC)]


## 猫のスタミナを毎フレーム読んで、表示を更新する。
func show_stamina(stamina: Stamina) -> void:
	text = status_text(stamina.value, stamina.is_resting()) + "\n" + rates_text()
