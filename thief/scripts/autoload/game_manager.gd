extends Node

const LevelData = preload("res://scripts/level_data.gd")

var current_level: int = 1

signal level_won(level: int)
signal level_lost()


func get_current_level_info() -> Dictionary:
	return LevelData.get_level(current_level)


func start_level(level: int) -> void:
	current_level = clampi(level, 1, LevelData.MAX_LEVEL)
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func restart_level() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func on_level_won() -> void:
	SaveData.mark_level_complete(current_level)
	level_won.emit(current_level)


func on_level_lost() -> void:
	level_lost.emit(current_level)
