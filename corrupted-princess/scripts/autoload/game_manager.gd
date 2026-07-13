extends Node

const LevelData = preload("res://scripts/level_data.gd")

signal level_completed(level: int)
signal player_died
signal coins_changed(amount: int)

var current_level: int = 1


func _ready() -> void:
	SaveData.coins_changed.connect(func(amount): coins_changed.emit(amount))


func start_level(level: int = 1) -> void:
	current_level = clampi(level, 1, LevelData.MAX_LEVEL)
	get_tree().change_scene_to_file("res://scenes/intro.tscn")


func start_gameplay() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func restart_level() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func go_to_shop() -> void:
	get_tree().change_scene_to_file("res://scenes/shop.tscn")


func on_level_won() -> void:
	var info := LevelData.get_level(current_level)
	SaveData.mark_level_complete(current_level, info["cure_name"], info["coin_reward"])
	level_completed.emit(current_level)


func get_current_level_info() -> Dictionary:
	return LevelData.get_level(current_level)
