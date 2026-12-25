extends Node2D
## 確認用のテストルーム。猫のスタミナを画面左上に数字で出す(仮の表示)。


var _hud: StaminaHud


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = StaminaHud.new()
	_hud.position = Vector2(8, 8)
	layer.add_child(_hud)


func _process(_delta: float) -> void:
	var cat := get_node_or_null("Cat") as Cat
	if cat != null:
		_hud.show_stamina(cat.stamina)
