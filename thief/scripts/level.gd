extends Node2D

const LevelData = preload("res://scripts/level_data.gd")
const ThiefVisual = preload("res://scripts/thief_visual.gd")
const MallVisual = preload("res://scripts/mall_visual.gd")
const CopScene: PackedScene = preload("res://scenes/cop.tscn")
const ThiefScene: PackedScene = preload("res://scenes/thief.tscn")
const PoliceCarScene: PackedScene = preload("res://scenes/police_car.tscn")

var _level_info: Dictionary = {}
var _time_left: float = LevelData.TIME_LIMIT
var _caught_count: int = 0
var _total_thieves: int = 0
var _ended: bool = false

var _cop: CharacterBody2D
var _police_car: Area2D
var _police_boat: CharacterBody2D = null

@onready var world: Node2D = $World
@onready var ui: CanvasLayer = $UI
@onready var timer_label: Label = $UI/TimerLabel
@onready var status_label: Label = $UI/StatusLabel
@onready var caught_label: Label = $UI/CaughtLabel
@onready var level_label: Label = $UI/LevelLabel


func _ready() -> void:
	_level_info = GameManager.get_current_level_info()
	_total_thieves = _level_info["thief_count"]
	_time_left = LevelData.TIME_LIMIT

	$UI/MenuButton.pressed.connect(func(): GameManager.go_to_menu())
	$UI/RestartButton.pressed.connect(func(): GameManager.restart_level())
	_add_help_button()

	level_label.text = "Level %d — %s" % [GameManager.current_level, _level_info["title"]]
	status_label.text = _level_info["subtitle"]
	_setup_first_person_ui()
	_update_hud()

	_build_arena()
	_spawn_police_car()
	if _level_info.get("behavior", "") == "boat":
		_spawn_boat_level()
		_add_boat_dock_zone()
	elif _level_info.get("behavior", "") == "roller_coaster":
		_spawn_cop()
		_add_coaster_exit_zone()
	else:
		_spawn_cop()
	_spawn_thieves()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		GameManager.restart_level()
		return
	if _ended:
		return

	_time_left -= delta
	if _time_left <= 0.0:
		_time_left = 0.0
		_lose("Time's up! The thieves got away!")
	_update_hud()
	_update_thief_radar()

	if Input.is_action_just_pressed("interact"):
		_handle_interact()


func _update_thief_radar() -> void:
	if _ended or _cop == null:
		return
	var nearest := 99999.0
	var active := 0
	for node in get_tree().get_nodes_in_group("thief"):
		if not is_instance_valid(node):
			continue
		if node.get("is_caught") or node.get("is_in_car"):
			continue
		active += 1
		var dist: float = _cop.global_position.distance_to(node.global_position)
		nearest = minf(nearest, dist)
	if active == 0:
		return
	var base := "Caught: %d / %d" % [_caught_count, _total_thieves]
	if nearest < 120.0:
		caught_label.text = "%s | Thief very close!" % base
	elif nearest < 300.0:
		caught_label.text = "%s | Follow the red ! markers" % base
	else:
		caught_label.text = "%s | %d thieves hiding — keep searching!" % [base, active]


func _handle_interact() -> void:
	if _cop == null:
		return
	if _cop.escorting != null and is_instance_valid(_cop.escorting):
		if _cop.try_deposit_at_car(_police_car):
			_caught_count += 1
			_update_hud()
			status_label.text = "Thief in the car! %d / %d caught." % [_caught_count, _total_thieves]
			if _caught_count >= _total_thieves:
				_win()
		elif _level_info.get("behavior", "") == "boat":
			status_label.text = "Sail to the dock (left side) and press E to load the thief into your car!"
		else:
			status_label.text = "Walk the handcuffed thief to your police car!"
	else:
		var thief = _cop.try_handcuff()
		if thief:
			if _level_info.get("behavior", "") == "boat":
				status_label.text = "Got one! Sail to the DOCK on the left and press E to deliver them to your car."
			else:
				status_label.text = "Handcuffed! Drag them to your police car and press E."
		elif _level_info.get("behavior", "") == "hide_behind_cover":
			if GameManager.current_level == 8:
				status_label.text = "They're hiding behind the dogs! Walk around to spot them."
			elif GameManager.current_level == 9:
				status_label.text = "They're behind the jail cells! Walk around the bars to catch them."
			elif GameManager.current_level == 4:
				status_label.text = "Walk around the umbrella or chair — get close and press E!"
			else:
				status_label.text = "They're hiding! Walk around the cover to spot them."
		elif _level_info.get("behavior", "") == "hide_in_rooms":
			status_label.text = "Search the rooms — thieves are invisible until you enter!"
		elif _level_info.get("behavior", "") == "roller_coaster":
			status_label.text = "Wait at the COASTER EXIT — catch them when they get off!"
		elif _level_info.get("behavior", "") == "boat":
			status_label.text = "Sail your police boat close to a thief boat and press E!"
		else:
			status_label.text = "Get closer to a thief in front of you and press E!"


func _setup_first_person_ui() -> void:
	if _level_info.get("behavior", "") == "boat":
		$UI/HintLabel.text = "Arrow keys move boat | E catch thief | sail to DOCK | E deliver | R restart"
		return
	if _level_info.get("camera_mode", "") == "topdown":
		if _level_info.get("behavior", "") == "roller_coaster":
			$UI/HintLabel.text = "Arrow keys move | wait at EXIT | E handcuff | R restart"
		else:
			$UI/HintLabel.text = "Arrow keys move | walk around umbrellas | E handcuff | R restart"
		return
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.set_script(load("res://scripts/fp_vision_overlay.gd"))
	ui.add_child(overlay)
	$UI/HintLabel.text = "A/D turn | W walk forward | S backward | E handcuff | R restart"


func _add_help_button() -> void:
	var help_btn := Button.new()
	help_btn.text = "Help"
	help_btn.position = Vector2(240, 52)
	help_btn.size = Vector2(80, 32)
	help_btn.pressed.connect(func(): status_label.text = _get_help_text())
	ui.add_child(help_btn)


func _get_help_text() -> String:
	var behavior: String = _level_info.get("behavior", "default")
	if behavior == "boat":
		return "ARROW KEYS move your boat. Sail to a red ! and press E to catch a thief. Sail to the DOCK on the left and press E to deliver them to your car. Catch every thief before time runs out! Press R to restart."
	if behavior == "roller_coaster":
		return "ARROW KEYS move. Walk to the yellow COASTER EXIT on the right. Wait for thieves to get off the ride one at a time. Press E to handcuff, then bring them to your CAR on the left and press E again. Press R to restart."
	if behavior == "hide_in_rooms":
		return "ARROW KEYS move. Walk into each room to find hidden thieves. Follow the red ! markers. Press E when close to handcuff, then walk to your CAR on the left and press E to deliver. Press R to restart."
	if behavior == "hide_behind_cover":
		return "ARROW KEYS move. Thieves hide behind objects — walk AROUND them to get close. Follow the red ! markers. Press E to handcuff, then bring them to your CAR on the left and press E again. Press R to restart."
	return "Level 1 Mall: A/D to turn, W to walk forward, S backward. Find thieves and press E to handcuff. Walk to your CAR on the left and press E to deliver. You have 3 minutes! Press R to restart."


func _build_arena() -> void:
	if _level_info.get("theme", "") == "mall":
		MallVisual.build(world, _level_info)
		for room in _level_info.get("rooms", []):
			_add_room_label(room)
		return

	var floor_visual := ColorRect.new()
	floor_visual.position = Vector2.ZERO
	floor_visual.size = Vector2(1280, 720)
	floor_visual.color = _level_info["floor_color"]
	floor_visual.z_index = -10
	world.add_child(floor_visual)

	for wall_data in _level_info.get("walls", []):
		var wall_color: Color = wall_data.get("color", Color.TRANSPARENT)
		_add_wall(wall_data["pos"], wall_data["size"], wall_color)

	for decor in _level_info.get("decor", []):
		_add_decor(decor)

	for cover in _level_info.get("covers", []):
		_add_cover_prop(cover)

	for room in _level_info.get("rooms", []):
		_add_room_label(room)


func _add_wall(center: Vector2, size: Vector2, color: Color = Color.TRANSPARENT) -> void:
	var wall := StaticBody2D.new()
	wall.position = center
	wall.collision_layer = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	wall.add_child(shape)
	var visual := ColorRect.new()
	visual.size = size
	visual.position = Vector2(-size.x / 2, -size.y / 2)
	visual.color = color if color != Color.TRANSPARENT else _level_info["wall_color"]
	wall.add_child(visual)
	world.add_child(wall)


func _add_cover_prop(cover: Dictionary) -> void:
	var size: Vector2 = cover["size"]
	var prop := ColorRect.new()
	prop.size = size + Vector2(8, 8)
	prop.position = cover["pos"] - prop.size / 2
	prop.color = Color(0.55, 0.45, 0.35, 0.55)
	prop.z_index = -1
	world.add_child(prop)


func _add_decor(data: Dictionary) -> void:
	var prop_type: String = data.get("type", "")
	if prop_type == "dog":
		var dog := Node2D.new()
		dog.position = data["pos"]
		ThiefVisual.build_dog(dog)
		world.add_child(dog)
		return
	if prop_type == "jail_cell":
		var cell := Node2D.new()
		cell.position = data["pos"]
		ThiefVisual.build_jail_cell(cell)
		world.add_child(cell)
		return

	var box := ColorRect.new()
	var size: Vector2 = data["size"]
	box.size = size
	box.position = data["pos"] - size / 2
	box.color = data["color"]
	world.add_child(box)
	var label_text: String = data.get("label", "")
	if label_text != "":
		var lbl := Label.new()
		lbl.text = label_text
		lbl.position = box.position + Vector2(8, size.y / 2 - 12)
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		world.add_child(lbl)


func _add_room_label(room: Dictionary) -> void:
	var lbl := Label.new()
	lbl.text = room.get("label", "Room")
	var size: Vector2 = room["size"]
	lbl.position = room["pos"] - size / 2 + Vector2(8, 8)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.35, 0.28, 0.22))
	world.add_child(lbl)


func _spawn_police_car() -> void:
	_police_car = PoliceCarScene.instantiate()
	_police_car.position = _level_info["car_pos"]
	world.add_child(_police_car)

	var zone := ColorRect.new()
	zone.size = Vector2(120, 80)
	zone.position = Vector2(-60, -40)
	zone.color = Color(0.2, 0.5, 0.9, 0.15)
	_police_car.add_child(zone)

	var hint := Label.new()
	hint.text = "CAR"
	hint.position = Vector2(-16, -50)
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	_police_car.add_child(hint)


func _spawn_cop() -> void:
	_cop = CopScene.instantiate()
	_cop.position = _level_info["cop_spawn"]
	_cop.facing_angle = 0.0
	world.add_child(_cop)

	var camera_mode: String = _level_info.get("camera_mode", "first_person")
	if camera_mode == "topdown":
		_cop.set_topdown_mode(true)
		var camera := Camera2D.new()
		camera.set_script(load("res://scripts/boat_camera.gd"))
		_cop.add_child(camera)
		camera.make_current()
		return

	_cop.visual.visible = false
	var camera := Camera2D.new()
	camera.set_script(load("res://scripts/first_person_camera.gd"))
	_cop.add_child(camera)
	camera.make_current()
	camera.position = Vector2(0, -4)


func _spawn_boat_level() -> void:
	var boat_pos: Vector2 = _level_info.get("police_boat_pos", _level_info["cop_spawn"])
	_police_boat = CharacterBody2D.new()
	_police_boat.position = boat_pos
	_police_boat.collision_layer = 1
	_police_boat.collision_mask = 2
	_police_boat.set_script(load("res://scripts/police_boat.gd"))

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(80, 44)
	shape.shape = rect
	_police_boat.add_child(shape)

	var boat_visual := Node2D.new()
	_police_boat.add_child(boat_visual)
	ThiefVisual.build_boat(boat_visual, Color(0.15, 0.28, 0.55), true)

	var mount := Node2D.new()
	mount.name = "CopMount"
	mount.position = Vector2(0, -8)
	_police_boat.add_child(mount)

	world.add_child(_police_boat)

	_cop = CopScene.instantiate()
	mount.add_child(_cop)
	_cop.position = Vector2.ZERO
	_cop.set_movement_enabled(false)
	_cop.visual.visible = false

	var camera := Camera2D.new()
	camera.set_script(load("res://scripts/boat_camera.gd"))
	_police_boat.add_child(camera)
	camera.make_current()


func _spawn_thief_boat(pos: Vector2, thief: CharacterBody2D) -> void:
	world.add_child(thief)
	thief.global_position = pos + Vector2(0, -6)

	var boat := CharacterBody2D.new()
	boat.position = pos
	boat.collision_layer = 4
	boat.collision_mask = 2
	boat.set_script(load("res://scripts/thief_boat.gd"))

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72, 40)
	shape.shape = rect
	boat.add_child(shape)

	var boat_visual := Node2D.new()
	boat.add_child(boat_visual)
	ThiefVisual.build_boat(boat_visual, Color(0.55, 0.35, 0.2))

	world.add_child(boat)
	if boat.has_method("bind_thief"):
		boat.bind_thief(thief)


func _add_boat_dock_zone() -> void:
	var dock := ColorRect.new()
	dock.position = Vector2(40, 280)
	dock.size = Vector2(140, 160)
	dock.color = Color(0.2, 0.55, 0.95, 0.2)
	dock.z_index = -5
	world.add_child(dock)
	var lbl := Label.new()
	lbl.text = "DOCK — press E here to deliver thieves"
	lbl.position = Vector2(48, 340)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	world.add_child(lbl)


func _add_coaster_exit_zone() -> void:
	var exit_pos: Vector2 = _level_info.get("coaster_exit", Vector2(900, 380))
	var zone := ColorRect.new()
	zone.position = exit_pos - Vector2(90, 70)
	zone.size = Vector2(180, 140)
	zone.color = Color(0.95, 0.85, 0.2, 0.18)
	zone.z_index = -5
	world.add_child(zone)
	var lbl := Label.new()
	lbl.text = "COASTER EXIT — wait here!"
	lbl.position = exit_pos - Vector2(80, 55)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.7))
	world.add_child(lbl)


func _spawn_thieves() -> void:
	var behavior: String = _level_info.get("behavior", "default")
	if behavior == "boat":
		var boat_positions: Array = _level_info.get("thief_boat_positions", [])
		var count: int = _level_info["thief_count"]
		for i in mini(count, boat_positions.size()):
			var thief := ThiefScene.instantiate()
			thief.setup(_level_info, i)
			_spawn_thief_boat(boat_positions[i], thief)
		return

	var spawns: Array = _level_info.get("thief_spawns", [])
	var thief_count: int = _level_info["thief_count"]
	for i in mini(thief_count, spawns.size()):
		var thief := ThiefScene.instantiate()
		thief.setup(_level_info, i)
		if behavior == "default":
			thief.position = spawns[i]
		world.add_child(thief)


func _update_hud() -> void:
	var mins := int(_time_left) / 60
	var secs := int(_time_left) % 60
	timer_label.text = "Time: %d:%02d" % [mins, secs]
	if _time_left < 30.0:
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		timer_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	caught_label.text = "Caught: %d / %d" % [_caught_count, _total_thieves]


func _win() -> void:
	_ended = true
	GameManager.on_level_won()
	status_label.text = "All thieves in custody! Great work, officer!"
	_show_end_screen(true)


func _lose(reason: String) -> void:
	_ended = true
	GameManager.on_level_lost()
	status_label.text = reason
	_show_end_screen(false)


func _show_end_screen(won: bool) -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.72)
	ui.add_child(overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -260.0
	panel.offset_top = -130.0
	panel.offset_right = 260.0
	panel.offset_bottom = 130.0
	overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "LEVEL CLEAR!" if won else "YOU LOSE!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	vbox.add_child(title)

	var body := Label.new()
	if won:
		body.text = "You caught all %d thieves!\nTime left: %d:%02d" % [
			_total_thieves, int(_time_left) / 60, int(_time_left) % 60
		]
	else:
		body.text = "You only caught %d / %d thieves.\nPress R to try again!" % [_caught_count, _total_thieves]
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(body)

	if won and GameManager.current_level < LevelData.MAX_LEVEL:
		var next_btn := Button.new()
		next_btn.text = "NEXT LEVEL"
		next_btn.pressed.connect(func(): GameManager.start_level(GameManager.current_level + 1))
		vbox.add_child(next_btn)

	var again_btn := Button.new()
	again_btn.text = "PLAY AGAIN"
	again_btn.pressed.connect(func(): GameManager.restart_level())
	vbox.add_child(again_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.pressed.connect(func(): GameManager.go_to_menu())
	vbox.add_child(menu_btn)
