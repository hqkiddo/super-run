extends Node2D

const CharacterVisual = preload("res://scripts/character_visual.gd")
const LevelData = preload("res://scripts/level_data.gd")
const WeaponData = preload("res://scripts/weapon_data.gd")
const PotionData = preload("res://scripts/potion_data.gd")
const PrinceScene: PackedScene = preload("res://scenes/prince.tscn")
const VillainScene: PackedScene = preload("res://scenes/villain.tscn")
const MinionScene: PackedScene = preload("res://scenes/minion.tscn")
const HostilePrincessScene: PackedScene = preload("res://scenes/hostile_princess.tscn")

const SPAWN := Vector2(200, 580)
const FALL_Y := 720.0
const HEAL_RANGE := 150.0
const POTION_PICKUP_POS := Vector2(900, 560)
const POTION_PICKUP_RANGE := 70.0

var _level_info: Dictionary = {}
var _potion_id: String = ""
var _player: CharacterBody2D
var _enemies: Array = []
var _won: bool = false
var _enemies_cleared: bool = false
var _princess_healed: bool = false
var _princess_visual: Node2D
var _is_finale: bool = false
var _finale_intro_done: bool = false
var _hostile_princess: CharacterBody2D = null
var _finale_sorcerer: CharacterBody2D = null
var _level_potion: Node2D = null

@onready var world: Node2D = $World
@onready var princess_cage: Node2D = $World/PrincessCage
@onready var background: ColorRect = $Background
@onready var ui: CanvasLayer = $UI
@onready var status_label: Label = $UI/StatusLabel
@onready var health_label: Label = $UI/HealthLabel
@onready var coin_label: Label = $UI/CoinLabel
@onready var weapon_label: Label = $UI/WeaponLabel
@onready var potion_label: Label = $UI/PotionLabel


func _ready() -> void:
	_level_info = GameManager.get_current_level_info()
	_is_finale = GameManager.current_level == LevelData.MAX_LEVEL
	_potion_id = PotionData.get_potion_for_corruption(_level_info["corruption"])
	GameManager.player_died.connect(_on_player_died)
	SaveData.coins_changed.connect(_update_coin_label)
	SaveData.potions_changed.connect(_update_potion_label)
	$UI/RestartButton.pressed.connect(func(): GameManager.restart_level())
	$UI/MenuButton.pressed.connect(func(): GameManager.go_to_menu())
	$UI/ShopButton.pressed.connect(func(): GameManager.go_to_shop())

	background.color = _level_info["bg_color"]
	_update_coin_label(SaveData.get_coins())
	_update_potion_label()
	weapon_label.text = "Weapon: %s (%d dmg)" % [WeaponData.get_equipped_name(), WeaponData.get_equipped_damage()]
	status_label.text = _level_info["mission"]

	_build_arena()
	_spawn_level_potion()
	_spawn_prince()
	_spawn_enemies()
	if _is_finale:
		_build_corrupted_princess(false)
		_start_finale_intro()
	else:
		_build_corrupted_princess(false)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		GameManager.restart_level()
	if _won:
		return
	if _is_finale and not _finale_intro_done:
		return
	if not _enemies_cleared:
		_prune_enemies()
		if _enemies.is_empty():
			_on_enemies_cleared()
	elif not _princess_healed:
		if _level_potion != null and is_instance_valid(_level_potion):
			_try_collect_potion()
		_try_heal_princess()
	if _player and not _player.is_dead and _player.global_position.y > FALL_Y:
		_player.take_damage(_player.health)


func _start_finale_intro() -> void:
	_finale_sorcerer = VillainScene.instantiate()
	_finale_sorcerer.position = Vector2(940, 560)
	_finale_sorcerer.set_passive(true)
	world.add_child(_finale_sorcerer)
	if _player:
		_player.set_input_locked(true)
	status_label.text = "Malvorn: You think you will defeat me?!"
	await get_tree().create_timer(2.8).timeout
	status_label.text = "Malvorn: I have one final trick up my sleeve!"
	await get_tree().create_timer(2.8).timeout
	_play_sorcerer_pour_vfx()
	status_label.text = "He poured a rage potion on the princess! DODGE HER — beat the minions!"
	await get_tree().create_timer(1.5).timeout
	if _finale_sorcerer and is_instance_valid(_finale_sorcerer):
		_finale_sorcerer.queue_free()
		_finale_sorcerer = null
	_release_hostile_princess()
	_finale_intro_done = true
	if _player:
		_player.set_input_locked(false)


func _play_sorcerer_pour_vfx() -> void:
	var origin := princess_cage.global_position + Vector2(0, -60)
	for i in 6:
		var drop := ColorRect.new()
		drop.size = Vector2(6, 10)
		drop.color = Color(0.65, 0.15, 0.85, 0.9)
		drop.position = origin + Vector2(randf_range(-20, 20), -40 - i * 8)
		world.add_child(drop)
		var tween := drop.create_tween()
		tween.tween_property(drop, "position:y", origin.y, 0.35 + i * 0.05)
		tween.parallel().tween_property(drop, "modulate:a", 0.0, 0.5)
		tween.finished.connect(drop.queue_free)
	if _princess_visual:
		var flash := create_tween()
		flash.tween_property(_princess_visual, "modulate", Color(0.9, 0.3, 1.0), 0.15)
		flash.tween_property(_princess_visual, "modulate", Color(1.5, 0.4, 0.4), 0.2)


func _release_hostile_princess() -> void:
	for child in princess_cage.get_children():
		child.queue_free()
	_princess_visual = null
	_hostile_princess = HostilePrincessScene.instantiate()
	_hostile_princess.add_to_group("hostile_princess")
	_hostile_princess.position = princess_cage.global_position + Vector2(0, 80)
	if _hostile_princess.has_method("setup"):
		_hostile_princess.setup(_level_info["corruption"])
	world.add_child(_hostile_princess)


func _on_finale_minions_cleared() -> void:
	if _hostile_princess and is_instance_valid(_hostile_princess):
		if _hostile_princess.has_method("calm_down"):
			_hostile_princess.calm_down()
	status_label.text = "The minions are gone! The princess is calming down — grab the cure potion!"


func _get_potion_name() -> String:
	return PotionData.get_potion(_potion_id)["name"]


func _on_enemies_cleared() -> void:
	_enemies_cleared = true
	if _is_finale:
		_on_finale_minions_cleared()
	else:
		status_label.text = "Minions defeated! Grab the cure potion on the right!"


func _try_collect_potion() -> void:
	if _player == null or _level_potion == null:
		return
	var near := _player.global_position.distance_to(_level_potion.global_position) < POTION_PICKUP_RANGE
	if near:
		_collect_potion()
	elif _enemies_cleared:
		status_label.text = "Walk to the glowing cure potion — minions were guarding it!"


func _collect_potion() -> void:
	if _level_potion == null:
		return
	SaveData.add_potion(_potion_id)
	_level_potion.queue_free()
	_level_potion = null
	_update_potion_label()
	status_label.text = "You grabbed the %s! Run to the princess and press H!" % _get_potion_name()


func _try_heal_princess() -> void:
	if _player == null or not SaveData.has_potion(_potion_id):
		return
	var heal_pos := princess_cage.global_position
	if _hostile_princess and is_instance_valid(_hostile_princess):
		heal_pos = _hostile_princess.global_position
	var near := _player.global_position.distance_to(heal_pos) < HEAL_RANGE
	if near:
		status_label.text = "Press H to pour the %s on the princess!" % _get_potion_name()
		if Input.is_action_just_pressed("heal"):
			_heal_princess()
	elif _enemies_cleared:
		if _is_finale and _hostile_princess and is_instance_valid(_hostile_princess):
			status_label.text = "Walk to the princess with your potion!"
		else:
			status_label.text = "Walk to the princess cage (right side) with your potion!"


func _heal_princess() -> void:
	if not SaveData.use_potion(_potion_id):
		status_label.text = "You need the %s! Beat the minions and grab the potion, or buy one in the shop." % _get_potion_name()
		return
	_princess_healed = true
	_won = true
	if _hostile_princess and is_instance_valid(_hostile_princess):
		_hostile_princess.queue_free()
		_hostile_princess = null
	_build_corrupted_princess(true)
	_spawn_heal_vfx()
	_update_potion_label()
	GameManager.on_level_won()
	status_label.text = "The potion worked! The princess is healing!"
	await get_tree().create_timer(1.2).timeout
	_show_win_screen()


func _spawn_heal_vfx() -> void:
	for i in 8:
		var spark := ColorRect.new()
		spark.size = Vector2(8, 8)
		spark.color = Color(0.5, 0.95, 0.7, 0.9)
		spark.position = princess_cage.global_position + Vector2(randf_range(-40, 40), randf_range(-80, 20))
		world.add_child(spark)
		var tween := spark.create_tween()
		tween.tween_property(spark, "position:y", spark.position.y - 50, 0.5)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.5)
		tween.finished.connect(spark.queue_free)


func _build_arena() -> void:
	var floor_color: Color = _level_info["floor_color"]
	_add_platform(Vector2(640, 600), Vector2(900, 40), floor_color)
	_add_platform(Vector2(200, 480), Vector2(120, 20), floor_color.lightened(0.08))
	_add_platform(Vector2(1080, 480), Vector2(120, 20), floor_color.lightened(0.08))
	for x in [980, 1000, 1020, 1040, 1060]:
		_add_decor(Vector2(x, 420), Vector2(6, 120), Color(0.5, 0.5, 0.55, 0.8))
	_add_decor(Vector2(1020, 360), Vector2(80, 8), Color(0.5, 0.5, 0.55))
	# Glowing cure potion — guarded by minions until they are defeated
	var potion_glow := ColorRect.new()
	potion_glow.size = Vector2(100, 20)
	potion_glow.position = Vector2(970, 500)
	potion_glow.color = Color(0.4, 0.9, 0.6, 0.35)
	world.add_child(potion_glow)


func _spawn_level_potion() -> void:
	_level_potion = Node2D.new()
	_level_potion.position = POTION_PICKUP_POS
	world.add_child(_level_potion)

	var glow := ColorRect.new()
	glow.size = Vector2(56, 56)
	glow.position = Vector2(-28, -48)
	glow.color = Color(0.35, 0.95, 0.55, 0.25)
	_level_potion.add_child(glow)

	var bottle := ColorRect.new()
	bottle.size = Vector2(18, 28)
	bottle.position = Vector2(-9, -38)
	bottle.color = Color(0.45, 0.85, 0.55)
	_level_potion.add_child(bottle)

	var cork := ColorRect.new()
	cork.size = Vector2(10, 6)
	cork.position = Vector2(-5, -42)
	cork.color = Color(0.55, 0.35, 0.2)
	_level_potion.add_child(cork)

	var label_hint := Label.new()
	label_hint.text = "CURE"
	label_hint.position = Vector2(-18, -58)
	label_hint.add_theme_font_size_override("font_size", 10)
	label_hint.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	_level_potion.add_child(label_hint)


func _build_corrupted_princess(cured: bool) -> void:
	if _princess_visual:
		_princess_visual.queue_free()
	_princess_visual = Node2D.new()
	_princess_visual.position = Vector2(0, -20)
	princess_cage.add_child(_princess_visual)
	CharacterVisual.build_corrupted_princess(_princess_visual, _level_info["corruption"], cured)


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
	var count: int = _level_info["minion_count"]
	# Minions block the path from the prince to the cure potion on the right
	var spots := [Vector2(460, 580), Vector2(580, 580), Vector2(700, 580), Vector2(820, 580), Vector2(760, 480)]
	for i in mini(count, spots.size()):
		_spawn_enemy(MinionScene, spots[i])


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
	if _won or _enemies_cleared:
		return
	var hint := ""
	if _is_finale and _finale_intro_done and _hostile_princess and _hostile_princess.has_method("is_enraged"):
		if _hostile_princess.is_enraged():
			hint = " | DODGE THE PRINCESS!"
	health_label.text = "Minions: %d | HP: %d%s" % [_enemies.size(), _player.health if _player else 0, hint]


func _update_coin_label(amount: int) -> void:
	if amount < 0:
		coin_label.text = "Coins: %d (in debt!)" % amount
		coin_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	else:
		coin_label.text = "Coins: %d" % amount
		coin_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))


func _update_potion_label() -> void:
	var count: int = SaveData.get_potion_count(_potion_id)
	if count > 0:
		potion_label.text = "Potion: %s x%d" % [_get_potion_name(), count]
		potion_label.add_theme_color_override("font_color", Color(0.5, 0.95, 0.65))
	else:
		potion_label.text = "Potion: none (beat minions or shop)"
		potion_label.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))


func _show_win_screen() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.7)
	ui.add_child(overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280.0
	panel.offset_top = -150.0
	panel.offset_right = 280.0
	panel.offset_bottom = 150.0
	overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "PRINCESS HEALED!" if not _is_finale else "YOU SAVED THE KINGDOM!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	vbox.add_child(title)

	var body := Label.new()
	body.text = _level_info["victory_msg"]
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(body)

	if GameManager.current_level < LevelData.MAX_LEVEL:
		var next_btn := Button.new()
		next_btn.text = "NEXT LEVEL"
		next_btn.pressed.connect(func(): GameManager.start_level(GameManager.current_level + 1))
		vbox.add_child(next_btn)

	var shop_btn := Button.new()
	shop_btn.text = "SHOP"
	shop_btn.pressed.connect(func(): GameManager.go_to_shop())
	vbox.add_child(shop_btn)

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
