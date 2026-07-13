extends Node2D

enum Phase { RUN, ARENA, DONE }

var _phase: Phase = Phase.RUN
var _player_scene: PackedScene = preload("res://scenes/player.tscn")
var _bot_scene: PackedScene = preload("res://scenes/bot.tscn")
var _boss_scene: PackedScene = preload("res://scenes/boss.tscn")

var _player: CharacterBody2D
var _spawn_point: Vector2 = Vector2(100, 580)
var _scroll_speed: float = 200.0
var _run_distance: float = 0.0
var _run_goal: float = 1200.0
var _obstacle_timer: float = 0.0
var _bot_timer: float = 0.0
const ARENA_SPAWN := Vector2(640, 580)
const FALL_Y_LIMIT := 720.0

var _arena_left: float = 480.0
var _arena_right: float = 800.0
var _victory_handled: bool = false
var _arena_enemies: Array = []
var _victory_overlay: Control = null
var _going_to_menu: bool = false

@onready var world: Node2D = $World
@onready var ground: StaticBody2D = $World/Ground
@onready var ui: CanvasLayer = $UI
@onready var phase_label: Label = $UI/PhaseLabel
@onready var coin_label: Label = $UI/CoinLabel
@onready var health_label: Label = $UI/HealthLabel
@onready var restart_button: Button = $UI/RestartButton
@onready var menu_button: Button = $UI/MenuButton


func _ready() -> void:
	_apply_theme()
	GameManager.player_died.connect(_on_player_died)
	GameManager.math_solved.connect(_on_math_solved)
	GameManager.coins_changed.connect(_update_coin_label)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	_update_coin_label(SaveData.get_profile().get("coins", 0))

	if GameManager.is_arena_only_chapter():
		_start_power_arena()
	else:
		_start_run_phase()


func _apply_theme() -> void:
	var theme: Dictionary = GameManager.get_chapter_theme()
	$Background.color = theme["bg"]
	if GameManager.is_arena_only_chapter():
		ground.visible = false
		ground.collision_layer = 0
	else:
		var ground_rect: ColorRect = ground.get_node("GroundVisual")
		ground_rect.color = theme["ground"]


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		_on_restart_pressed()
	if _phase == Phase.RUN:
		_process_run(delta)
	elif _phase == Phase.ARENA:
		_process_arena(delta)
	_check_player_fall()
	_update_hud()


func _process_run(delta: float) -> void:
	_run_distance += _scroll_speed * delta
	_obstacle_timer -= delta
	_bot_timer -= delta
	var progress := clampi(int(_run_distance / _run_goal * 100.0), 0, 100)
	phase_label.text = "RUN! (%d%%) Keep going to reach the BOSS arena!" % progress
	if _obstacle_timer <= 0:
		_spawn_obstacle()
		_obstacle_timer = randf_range(1.5, 3.0)
	if _bot_timer <= 0:
		_spawn_run_bot()
		_bot_timer = randf_range(2.0, 4.0)
	if _run_distance >= _run_goal:
		_start_arena_phase()


func _process_arena(_delta: float) -> void:
	_prune_arena_enemies()
	_cleanup_fallen_enemies()
	_prune_arena_enemies()
	_update_enemy_label()
	if _victory_handled:
		return
	if _arena_enemies.is_empty() and _phase == Phase.ARENA:
		_on_arena_won()


func _prune_arena_enemies() -> void:
	var living: Array = []
	for enemy in _arena_enemies:
		if not is_instance_valid(enemy):
			continue
		if enemy.has_method("is_defeated") and enemy.is_defeated():
			continue
		living.append(enemy)
	_arena_enemies = living


func _cleanup_fallen_enemies() -> void:
	for node in get_tree().get_nodes_in_group("enemy"):
		if not is_instance_valid(node):
			continue
		if node.global_position.y > FALL_Y_LIMIT:
			if node.has_method("defeat_from_fall"):
				node.defeat_from_fall()
			else:
				_arena_enemies.erase(node)
				node.queue_free()


func _start_run_phase() -> void:
	_phase = Phase.RUN
	phase_label.text = "RUN! Dodge and punch for coins"
	_spawn_player(_spawn_point)


func _start_power_arena() -> void:
	_phase = Phase.ARENA
	_arena_enemies.clear()
	_spawn_player(ARENA_SPAWN)
	_build_chapter_arena(GameManager.current_chapter)


func _start_arena_phase() -> void:
	_phase = Phase.ARENA
	_run_distance = 0.0
	_arena_enemies.clear()
	for child in world.get_children():
		if child != ground and child != _player:
			child.queue_free()
	for node in get_tree().get_nodes_in_group("run_bot"):
		if is_instance_valid(node):
			node.queue_free()
	ground.visible = false
	ground.collision_layer = 0
	_player.position = ARENA_SPAWN
	_build_chapter_arena(GameManager.current_chapter)
	phase_label.text = "ARENA! Defeat ALL enemies including the BOSS!"


func _build_chapter_arena(chapter: int) -> void:
	match chapter:
		1: _build_speed_arena()
		2: _build_ice_arena()
		3: _build_fire_arena()
		4: _build_laser_arena()
		5: _build_weather_arena()
		6: _build_sky_arena()


func _build_speed_arena() -> void:
	phase_label.text = "SPEED ARENA — Press Shift to dash past the buff bots!"
	_arena_left = 500.0
	_arena_right = 780.0
	_add_platform(Vector2(640, 600), Vector2(300, 40), Color(0.4, 0.4, 0.45))
	_add_decor(Vector2(580, 582), Vector2(80, 4), Color(0.6, 0.85, 1.0, 0.6))
	_add_decor(Vector2(700, 582), Vector2(80, 4), Color(0.6, 0.85, 1.0, 0.6))
	_spawn_enemy(_bot_scene, Vector2(820, 580))
	_spawn_enemy(_boss_scene, Vector2(700, 555))


func _build_ice_arena() -> void:
	phase_label.text = "ICE ARENA — Press K to freeze enemies! Beat ALL enemies + the BOSS!"
	_arena_left = 510.0
	_arena_right = 770.0
	_add_platform(Vector2(640, 600), Vector2(260, 40), Color(0.15, 0.35, 0.5))
	for x in [580, 700]:
		_add_decor(Vector2(x, 540), Vector2(12, 40), Color(0.6, 0.88, 1.0, 0.7))
	_spawn_enemy(_bot_scene, Vector2(580, 580))
	_spawn_enemy(_bot_scene, Vector2(700, 580))
	_spawn_enemy(_boss_scene, Vector2(640, 550))


func _build_fire_arena() -> void:
	phase_label.text = "FIRE ARENA — Press L to blast flames! Beat ALL enemies + the BOSS!"
	_arena_left = 500.0
	_arena_right = 780.0
	_add_platform(Vector2(640, 600), Vector2(280, 40), Color(0.5, 0.2, 0.1))
	for x in [560, 640, 720]:
		_add_decor(Vector2(x, 570), Vector2(16, 20), Color(1.0, 0.4, 0.1, 0.5))
	_spawn_enemy(_bot_scene, Vector2(560, 580))
	_spawn_enemy(_bot_scene, Vector2(720, 580))
	_spawn_enemy(_boss_scene, Vector2(640, 545))


func _spawn_player(pos: Vector2) -> void:
	_player = _player_scene.instantiate()
	_player.add_to_group("player")
	_player.position = pos
	_player.died.connect(func(): pass)
	world.add_child(_player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	_player.add_child(camera)
	camera.make_current()


func _spawn_enemy(scene: PackedScene, pos: Vector2) -> void:
	var enemy := scene.instantiate()
	enemy.position = pos
	enemy.add_to_group("enemy")
	if enemy.has_signal("defeated"):
		enemy.defeated.connect(_on_enemy_defeated.bind(enemy))
	_arena_enemies.append(enemy)
	world.add_child(enemy)


func _on_enemy_defeated(enemy: Node) -> void:
	_arena_enemies.erase(enemy)
	_update_enemy_label()
	if _arena_enemies.is_empty() and _phase == Phase.ARENA and not _victory_handled:
		_on_arena_won()


func _update_enemy_label() -> void:
	if _phase == Phase.ARENA:
		var left := _arena_enemies.size()
		health_label.text = "Enemies left: %d (beat them all!)" % left
	elif _player:
		health_label.text = "HP: %d" % _player.health


func _build_laser_arena() -> void:
	phase_label.text = "LASER ARENA — Press 1 for laser eyes!"
	_arena_left = 520.0
	_arena_right = 760.0
	_add_platform(Vector2(640, 600), Vector2(280, 40), Color(0.45, 0.35, 0.5))

	# Red laser mirror pillars
	for x in [560, 720]:
		_add_decor(Vector2(x, 520), Vector2(20, 80), Color(1.0, 0.15, 0.25, 0.8))
		_add_decor(Vector2(x - 4, 500), Vector2(28, 12), Color(1.0, 0.4, 0.5, 0.6))

	# Glow strips on floor
	_add_decor(Vector2(580, 582), Vector2(120, 4), Color(1.0, 0.2, 0.3, 0.7))
	_add_decor(Vector2(700, 582), Vector2(120, 4), Color(1.0, 0.2, 0.3, 0.7))

	# Bots lined up — perfect laser targets
	_spawn_enemy(_bot_scene, Vector2(820, 580))
	_spawn_enemy(_bot_scene, Vector2(920, 580))
	_spawn_enemy(_boss_scene, Vector2(700, 555))


func _build_weather_arena() -> void:
	phase_label.text = "STORM SPIRE — Press U for weather control!"
	_arena_left = 500.0
	_arena_right = 780.0

	# Main platform with gaps on sides (fall off!)
	_add_platform(Vector2(580, 600), Vector2(120, 40), Color(0.25, 0.3, 0.45))
	_add_platform(Vector2(700, 600), Vector2(120, 40), Color(0.25, 0.3, 0.45))

	# Storm cloud overhead
	_add_decor(Vector2(540, 200), Vector2(200, 60), Color(0.2, 0.22, 0.35, 0.9))
	_add_decor(Vector2(620, 170), Vector2(160, 50), Color(0.25, 0.28, 0.4, 0.85))

	# Rain lines
	for i in 6:
		_add_decor(Vector2(520 + i * 40, 250), Vector2(2, 60), Color(0.5, 0.65, 0.9, 0.4))

	_spawn_enemy(_bot_scene, Vector2(560, 580))
	_spawn_enemy(_bot_scene, Vector2(640, 580))
	_spawn_enemy(_bot_scene, Vector2(720, 580))
	_spawn_enemy(_boss_scene, Vector2(640, 550))


func _build_sky_arena() -> void:
	phase_label.text = "SKY COLOSSEUM — Space x2 fly, Space again SLAM!"
	_arena_left = 400.0
	_arena_right = 880.0

	# Floating platforms at different heights
	_add_platform(Vector2(640, 600), Vector2(200, 30), Color(0.85, 0.9, 1.0))
	_add_platform(Vector2(500, 480), Vector2(140, 25), Color(0.75, 0.85, 1.0))
	_add_platform(Vector2(780, 460), Vector2(140, 25), Color(0.75, 0.85, 1.0))
	_add_platform(Vector2(640, 350), Vector2(120, 22), Color(0.7, 0.82, 1.0))

	# Cloud decorations
	for cx in [450, 640, 830]:
		_add_decor(Vector2(cx, 150), Vector2(90, 35), Color(1.0, 1.0, 1.0, 0.7))
		_add_decor(Vector2(cx + 30, 140), Vector2(60, 28), Color(0.95, 0.97, 1.0, 0.6))

	_player.position = Vector2(640, 560)
	_spawn_enemy(_bot_scene, Vector2(500, 460))
	_spawn_enemy(_bot_scene, Vector2(780, 440))
	_spawn_enemy(_boss_scene, Vector2(640, 320))


func _add_platform(center: Vector2, size: Vector2, color: Color) -> void:
	var plat := StaticBody2D.new()
	plat.position = center
	plat.collision_layer = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	plat.add_child(shape)
	var visual := ColorRect.new()
	visual.size = size
	visual.position = Vector2(-size.x / 2, -size.y / 2)
	visual.color = color
	plat.add_child(visual)
	world.add_child(plat)


func _add_decor(pos: Vector2, size: Vector2, color: Color) -> void:
	var d := ColorRect.new()
	d.position = pos - size / 2
	d.size = size
	d.color = color
	world.add_child(d)


func _spawn_obstacle() -> void:
	var obstacle := StaticBody2D.new()
	obstacle.position = Vector2(_player.position.x + 800, 560)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 60)
	shape.shape = rect
	shape.position = Vector2(20, -30)
	obstacle.add_child(shape)
	var visual := ColorRect.new()
	visual.size = rect.size
	visual.position = Vector2(-20, -60)
	visual.color = Color(0.35, 0.25, 0.2)
	obstacle.add_child(visual)
	obstacle.set_meta("obstacle", true)
	world.add_child(obstacle)


func _spawn_run_bot() -> void:
	var bot := _bot_scene.instantiate()
	bot.position = Vector2(_player.position.x + 700, 580)
	bot.add_to_group("run_bot")
	world.add_child(bot)


func _on_arena_won() -> void:
	if _victory_handled:
		return
	_victory_handled = true
	_phase = Phase.DONE
	GameManager.dismiss_overlays()
	GameManager.pending_respawn = false
	GameManager.complete_chapter()
	_show_victory_screen()


func _show_victory_screen() -> void:
	if _victory_overlay:
		return

	_victory_overlay = Control.new()
	_victory_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_victory_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_victory_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(_victory_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.75)
	_victory_overlay.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -220.0
	panel.offset_top = -120.0
	panel.offset_right = 220.0
	panel.offset_bottom = 120.0
	_victory_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "YOU WIN!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "You beat every opponent!\nPower unlocked!"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)

	var menu_btn := Button.new()
	menu_btn.text = "BACK TO MENU"
	menu_btn.pressed.connect(_go_to_menu)
	vbox.add_child(menu_btn)

	var restart_btn := Button.new()
	restart_btn.text = "PLAY AGAIN"
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)

	phase_label.text = "Victory!"

	var timer := get_tree().create_timer(4.0, true, false, true)
	timer.timeout.connect(_go_to_menu, CONNECT_ONE_SHOT)


func _go_to_menu() -> void:
	if _going_to_menu:
		return
	_going_to_menu = true
	get_tree().paused = false
	GameManager.go_to_main_menu()


func _check_player_fall() -> void:
	if _player == null or _phase == Phase.DONE:
		return
	if GameManager.pending_respawn:
		return
	if _player.global_position.y > FALL_Y_LIMIT:
		_trigger_fall()
		return
	if _phase == Phase.ARENA or GameManager.is_arena_only_chapter():
		var off_side := _player.global_position.x < _arena_left or _player.global_position.x > _arena_right
		if off_side and _player.global_position.y > 500:
			_trigger_fall()


func _trigger_fall() -> void:
	_player.is_dead = true
	GameManager.on_player_fell()


func _on_math_solved(correct: bool) -> void:
	if correct and _player:
		var pos := ARENA_SPAWN
		if not GameManager.is_arena_only_chapter() and not GameManager.respawn_in_arena:
			pos = _spawn_point if _phase == Phase.RUN else ARENA_SPAWN
		if GameManager.respawn_in_arena and _phase == Phase.RUN:
			_start_arena_phase()
		_player.respawn(pos)


func _on_player_died() -> void:
	pass


func _on_restart_pressed() -> void:
	GameManager.restart_current_chapter()


func _on_menu_pressed() -> void:
	GameManager.go_to_main_menu()


func _update_hud() -> void:
	if _phase == Phase.ARENA:
		_update_enemy_label()
	elif _player:
		health_label.text = "HP: %d" % _player.health
	_update_coin_label(SaveData.get_profile().get("coins", 0))


func _update_coin_label(amount: int) -> void:
	coin_label.text = "Coins: %d" % amount
