class_name ActorFactory
extends RefCounted
## 地図の文字から、敵・ギミック・小物を作る。絵の置き方は、すべてここに集める。

const SPRITES := "res://assets/sprites/"


static func _sprite(file: String, frames: int, feet_from_bottom: float, name: String = "Sprite") -> Sprite2D:
	var s := Sprite2D.new()
	s.name = name
	s.texture = load(SPRITES + file)
	s.hframes = frames
	s.offset.y = feet_from_bottom - s.texture.get_height() / 2.0  # 足元を、位置に合わせる
	return s


## 作れない文字なら null。feet は、足元の位置。
static func make(kind: String, feet: Vector2, map: StageMap) -> Node2D:
	var node: Node2D = null
	match kind:
		"D":
			var dog := StrayDog.new()
			var span := map.level_span(feet.x)
			dog.min_x = span.x + Config.DOG_HALF_SIZE.x
			dog.max_x = span.y - Config.DOG_HALF_SIZE.x
			node = dog
			feet.y -= Config.DOG_HALF_SIZE.y
			dog.add_child(_sprite("dog.png", 6, Config.DOG_HALF_SIZE.y + 1.0))
		"T":
			node = TrashCan.new()
			feet.y -= Config.TRASH_HALF_SIZE.y
			node.add_child(_sprite("trash.png", 4, Config.TRASH_HALF_SIZE.y + 1.0))
		"B", "S":
			var adult := Adult.new()
			adult.with_broom = kind == "B"
			node = adult
			adult.add_child(_sprite("adult_broom.png" if kind == "B" else "adult_scold.png", 4, 1.0))
			if kind == "S":
				var ring := _sprite("shout.png", 2, 6.0, "Ring")
				ring.visible = false
				adult.add_child(ring)
		"K":
			node = Kid.new()
			node.z_index = -1
			node.add_child(_sprite("kid.png", 3, 0.0))
		"C":
			node = Crow.new()
			var perch := _sprite("lamp.png", 1, 0.0, "Perch")
			perch.top_level = true
			perch.z_index = -3
			perch.modulate = Color(0.8, 0.82, 0.9)
			perch.position = feet
			node.add_child(perch)
			node.add_child(_sprite("crow.png", 6, 10.0))
			feet += Vector2(4.0, -112.0)
		"Y":
			node = SnowTree.new()
			node.z_index = -1
			node.add_child(_sprite("snow_tree.png", 3, 1.0, "Tree"))
			var clump := Sprite2D.new()
			clump.name = "Clump"
			clump.texture = load(SPRITES + "snow_clump.png")
			clump.visible = false
			clump.z_index = 5
			node.add_child(clump)
		"L":
			node = Node2D.new()
			node.z_index = -1
			node.add_child(_sprite("lamp.png", 1, 1.0))
			var light := PointLight2D.new()
			light.texture = load(SPRITES + "light.png")
			light.color = Color(1.0, 0.94, 0.78)
			light.energy = 0.9
			light.texture_scale = Config.LAMP_LIGHT_SCALE
			light.position = Vector2(5.0, -44.0)
			node.add_child(light)
	if node != null:
		node.position = feet
	return node


static func make_crossing(feet: Vector2, with_signal: bool, no: int) -> Crossing:
	var x := Crossing.new()
	x.has_signal = with_signal
	x.at_night = no == StageCatalog.NIGHT
	x.position = feet
	var road := Sprite2D.new()
	road.texture = load(SPRITES + "road_%d.png" % no)
	road.offset.y = -5.0  # 絵の、上から110ドット目が地面
	road.z_index = 1  # 地面のタイルより手前、猫より奥
	x.add_child(road)
	if with_signal:
		var s := _sprite("signal.png", 3, 0.0, "Signal")
		s.position.x = 78.0
		s.z_index = 3
		x.add_child(s)
	return x


## 1回だけの、短いエフェクト。
static func effect(parent: Node, file: String, frames: int, pos: Vector2, sec: float) -> void:
	var s := Sprite2D.new()
	s.texture = load(SPRITES + file)
	s.hframes = frames
	s.position = pos
	s.z_index = 9
	parent.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "frame", frames - 1, sec)
	tw.tween_callback(s.queue_free)
