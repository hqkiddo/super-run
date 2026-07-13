extends Node

## Global game state, scene transitions, and math streak tracking.

signal player_died
signal math_solved(correct: bool)
signal coins_changed(amount: int)
signal chapter_completed(chapter: int)

const STREAK_BONUS_THRESHOLD := 3
const STREAK_BONUS_COINS := 25
const DEATH_COIN_PENALTY := 5
const DEATH_COIN_PENALTY_RICH := 50
const RICH_COIN_THRESHOLD := 500

var current_chapter: int = 1
var math_streak: int = 0
var run_active: bool = false
var pending_respawn: bool = false
var cutscene_mode: String = "intro"
var death_reason: String = "combat"  # "combat" or "fall"
var respawn_in_arena: bool = false
var last_death_penalty: int = 0

var _math_quiz_scene: PackedScene = preload("res://scenes/math_quiz.tscn")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_chapter(chapter: int) -> void:
	current_chapter = chapter
	math_streak = SaveData.get_profile().get("math_streak", 0)
	cutscene_mode = "intro"
	get_tree().change_scene_to_file("res://scenes/cutscene.tscn")


func show_chapter_outro() -> void:
	cutscene_mode = "outro"
	get_tree().change_scene_to_file("res://scenes/cutscene.tscn")


func start_level_after_cutscene() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func restart_current_chapter() -> void:
	dismiss_overlays()
	pending_respawn = false
	respawn_in_arena = false
	death_reason = "combat"
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func dismiss_overlays() -> void:
	get_tree().paused = false
	for node in get_tree().get_nodes_in_group("math_quiz_overlay"):
		if is_instance_valid(node):
			node.queue_free()


func is_arena_only_chapter() -> bool:
	return current_chapter >= 4


func is_super_arena() -> bool:
	return is_arena_only_chapter()


func get_chapter_power(chapter: int = -1) -> String:
	var ch := chapter if chapter > 0 else current_chapter
	match ch:
		1: return "speed"
		2: return "ice"
		3: return "fire"
		4: return "laser"
		5: return "weather"
		6: return "fly"
		_: return "speed"


func get_super_arena_type() -> String:
	return get_chapter_power()


func go_to_element_lab() -> void:
	get_tree().change_scene_to_file("res://scenes/element_lab.tscn")


func go_to_main_menu() -> void:
	dismiss_overlays()
	pending_respawn = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func on_player_died(reason: String = "combat") -> void:
	if pending_respawn:
		return
	dismiss_overlays()
	death_reason = reason
	respawn_in_arena = false
	pending_respawn = true
	if reason == "combat":
		var coins: int = SaveData.get_profile().get("coins", 0)
		last_death_penalty = _get_death_coin_penalty(coins)
		lose_coins(last_death_penalty)
	get_tree().paused = true
	player_died.emit()
	var quiz := _math_quiz_scene.instantiate()
	get_tree().root.add_child(quiz)


func on_player_fell() -> void:
	if pending_respawn:
		return
	dismiss_overlays()
	death_reason = "fall"
	respawn_in_arena = true
	pending_respawn = true
	get_tree().paused = true
	player_died.emit()
	var quiz := _math_quiz_scene.instantiate()
	get_tree().root.add_child(quiz)


func on_math_answered(correct: bool) -> void:
	math_solved.emit(correct)
	if correct:
		math_streak += 1
		if math_streak >= STREAK_BONUS_THRESHOLD:
			add_coins(STREAK_BONUS_COINS)
			math_streak = 0
		SaveData.update_profile({"math_streak": math_streak})
		pending_respawn = false
		respawn_in_arena = false
		death_reason = "combat"
		get_tree().paused = false
	else:
		math_streak = 0
		SaveData.update_profile({"math_streak": 0})


func add_coins(amount: int) -> void:
	var profile := SaveData.get_profile()
	var new_coins: int = profile.get("coins", 0) + amount
	SaveData.update_profile({"coins": new_coins})
	coins_changed.emit(new_coins)


func lose_coins(amount: int) -> void:
	var profile := SaveData.get_profile()
	var new_coins: int = maxi(0, profile.get("coins", 0) - amount)
	SaveData.update_profile({"coins": new_coins})
	coins_changed.emit(new_coins)


func _get_death_coin_penalty(coins: int) -> int:
	if coins > RICH_COIN_THRESHOLD:
		return DEATH_COIN_PENALTY_RICH
	return DEATH_COIN_PENALTY


func complete_chapter() -> void:
	var profile := SaveData.get_profile()
	var completed: int = profile.get("chapters_completed", 0)
	if current_chapter > completed:
		SaveData.update_profile({"chapters_completed": current_chapter})
		_unlock_chapter_power(current_chapter)
	chapter_completed.emit(current_chapter)


func _unlock_chapter_power(chapter: int) -> void:
	var profile := SaveData.get_profile()
	var powers: Array = profile.get("unlocked_powers", ["speed"])
	var power := get_chapter_power(chapter)
	if power not in powers:
		powers.append(power)
	SaveData.update_profile({"unlocked_powers": powers})


func has_power(power_name: String) -> bool:
	var profile_powers: Array = SaveData.get_profile().get("unlocked_powers", ["speed"])
	if power_name in profile_powers:
		return true
	# Trial the chapter's featured power while playing that chapter
	return get_chapter_power() == power_name


func get_power_level(power_name: String) -> int:
	var levels: Dictionary = SaveData.get_profile().get("power_levels", {})
	return levels.get(power_name, 1)


func get_chapter_theme() -> Dictionary:
	match current_chapter:
		1:
			return {"name": "Speed — Neutral Zone", "bg": Color(0.55, 0.55, 0.6), "ground": Color(0.4, 0.4, 0.45)}
		2:
			return {"name": "Ice — Aqua District", "bg": Color(0.2, 0.45, 0.65), "ground": Color(0.15, 0.35, 0.5)}
		3:
			return {"name": "Fire — Ember Heights", "bg": Color(0.65, 0.3, 0.15), "ground": Color(0.5, 0.2, 0.1)}
		4:
			return {"name": "Laser — Laser Citadel", "bg": Color(0.15, 0.05, 0.2), "ground": Color(0.45, 0.35, 0.5)}
		5:
			return {"name": "Weather — Storm Spire", "bg": Color(0.12, 0.15, 0.28), "ground": Color(0.25, 0.3, 0.45)}
		6:
			return {"name": "Fly — Sky Colosseum", "bg": Color(0.45, 0.65, 0.95), "ground": Color(0.85, 0.9, 1.0)}
		_:
			return {"name": "Neutral Zone", "bg": Color(0.55, 0.55, 0.6), "ground": Color(0.4, 0.4, 0.45)}
