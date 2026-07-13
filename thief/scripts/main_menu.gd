extends Control

const LevelData = preload("res://scripts/level_data.gd")


func _ready() -> void:
	$VBox/PlayButton.pressed.connect(func(): GameManager.start_level(1))
	$VBox/LevelList/Scroll/List.item_selected.connect(_on_level_selected)
	_build_level_list()


func _build_level_list() -> void:
	var list: ItemList = $VBox/LevelList/Scroll/List
	list.clear()
	for i in range(1, LevelData.MAX_LEVEL + 1):
		var info := LevelData.get_level(i)
		var locked := not SaveData.is_level_unlocked(i)
		var prefix := "🔒 " if locked else ""
		var bonus := " (Bonus)" if i >= 10 and i < LevelData.MAX_LEVEL else ""
		var finale := " — FINALE" if i == LevelData.MAX_LEVEL else ""
		list.add_item("%sLevel %d — %s%s%s (%d thieves)" % [
			prefix, i, info["title"], bonus, finale, info["thief_count"]
		])
		if locked:
			list.set_item_disabled(i - 1, true)


func _on_level_selected(index: int) -> void:
	var level := index + 1
	if SaveData.is_level_unlocked(level):
		GameManager.start_level(level)
