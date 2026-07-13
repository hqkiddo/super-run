extends Node2D

const CharacterVisual = preload("res://scripts/character_visual.gd")
const PrinceScene: PackedScene = preload("res://scenes/prince.tscn")
const VillainScene: PackedScene = preload("res://scenes/villain.tscn")
const MinionScene: PackedScene = preload("res://scenes/minion.tscn")

const SPAWN := Vector2(200, 580)
const FALL_Y := 720.0

var _player: CharacterBody2D
var _enemies: Array = []
var _won: bool = false
var _princess_visual: Node2D
var _cured: bool = false

@onready var world: Node2D = $World
@onready var princess_cage: Node2D = $World/PrincessCage
@onready var status_label: Label = $UI/StatusLabel
@onready var health_label: Label = $UI/HealthLabel


func _ready() -> void:
	GameManager.player_died.connect(_on_player_died)
	$UI/RestartButton.pressed.connect(func(): GameManager.restart_level())
	$UI/MenuButton.pressed.connect(func(): GameManager.go_to_menu())
	_build_arena()
	_spawn_prince()
	_spawn_enemies()
	_build_corrupted_princess(false)
	status_label.text = "Defeat the sorcerer and his minions to steal the Alligator Cure!"


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		GameManager.restart_level()
	if _won:
		return
	_prune_enemies()
	if _enemies.is_empty():
		_on_victory()
	if _player and not _player.is_dead and _player.global_position.y > FALL_Y:
		_player.take_damage(_player.health)


func _build_arena() -> void:
	_add_platform(Vector2(640, 600), Vector2(900, 40), Color(0.25, 0.2, 0.28))
	_add_platform(Vector2(200, 480), Vector2(120, 20), Color(0.3, 0.25, 0.32))
	_add_platform(Vector2(1080, 480), Vector2(120, 20), Color(0.3, 0.25, 0.32))
	# Cage bars
	for x in [980, 1000, 1020, 1040, 1060]:
		_add_decor(Vector2(x, 420), Vector2(6, 120), Color(0.5, 0.5, 0.55, 0.8))
	_add_decor(Vector2(1020, 360), Vector2(80, 8), Color(0.5, 0.5, 0.55))


func _build_corrupted_princess(cured: bool) -> void:
	if _princess_visual:
		_princess_visual.queue_free()
	_princess_visual = Node2D.new()
	_princess_visual.position = Vector2(0, -20)
	princess_cage.add_child(_princess_visual)
	CharacterVisual.build_corrupted_princess(_princess_visual, cured)


func _spawn_prince() -> void:
	_player = PrinceScene.instantiate()
	_player.add_to_group("player")
	_player.position = SPAWN
	world.add_child(_player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	_player.add_child(camera)
	camera.make_current()


func _spawn_enemies() -> void:
	_spawn_enemy(MinionScene, Vector2(500, 580))
	_spawn_enemy(MinionScene, Vector2(780, 580))
	_spawn_enemy(VillainScene, Vector2(640, 540))


func _spawn_enemy(scene: PackedScene, pos: Vector2) -> void:
	var enemy := scene.instantiate()
	enemy.position = pos
	enemy.add_to_group("enemy")
	if enemy.has_signal("defeated"):
		enemy.defeated.connect(_on_enemy_defeated.bind(enemy))
	_enemies.append(enemy)
	world.add_child(enemy)


func _on_enemy_defeated(enemy: Node) -> void:
	_enemies.erase(enemy)
	_update_enemy_count()


func _prune_enemies() -> void:
	var living: Array = []
	for enemy in _enemies:
		if not is_instance_valid(enemy):
			continue
		if enemy.has_method("is_defeated") and enemy.is_defeated():
			continue
		living.append(enemy)
	_enemies = living
	_update_enemy_count()


func _update_enemy_count() -> void:
	if _won:
		return
	health_label.text = "Enemies left: %d | HP: %d" % [_enemies.size(), _player.health if _player else 0]


func _on_victory() -> void:
	if _won:
		return
	_won = true
	_cured = true
	GameManager.on_level_won()
	_build_corrupted_princess(true)
	status_label.text = "You got the Alligator Cure! Her legs are human again — but more curse remains..."
	_show_win_screen()


func _show_win_screen() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.7)
	$UI.add_child(overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -260.0
	panel.offset_top = -130.0
	panel.offset_right = 260.0
	panel.offset_bottom = 130.0
	overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "ALLIGATOR CURE OBTAINED!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	vbox.add_child(title)

	var body := Label.new()
	body.text = "You beat Sorcerer Malvorn!\nThe princess is partly restored.\n(Future levels will have worse curses...)"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(body)

	var menu_btn := Button.new()
	menu_btn.text = "BACK TO MENU"
	menu_btn.pressed.connect(func(): GameManager.go_to_menu())
	vbox.add_child(menu_btn)

	var again_btn := Button.new()
	again_btn.text = "PLAY AGAIN"
	again_btn.pressed.connect(func(): GameManager.restart_level())
	vbox.add_child(again_btn)


func _on_player_died() -> void:
	status_label.text = "You fell! Press R to try again."
	await get_tree().create_timer(0.8).timeout
	if _player:
		_player.respawn(SPAWN)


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
