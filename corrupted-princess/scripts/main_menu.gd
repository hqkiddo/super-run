extends Control

const LevelData = preload("res://scripts/level_data.gd")

@onready var coin_label: Label = $CoinLabel
@onready var level_buttons: VBoxContainer = $Panel/VBox/LevelScroll/LevelButtons


func _ready() -> void:
	$Panel/VBox/ShopButton.pressed.connect(func(): GameManager.go_to_shop())
	$Panel/VBox/QuitButton.pressed.connect(func(): get_tree().quit())
	SaveData.coins_changed.connect(_update_coins)
	_update_coins(SaveData.get_coins())
	_build_level_buttons()


func _update_coins(amount: int) -> void:
	if amount < 0:
		coin_label.text = "Coins: %d (in debt!)" % amount
		coin_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
	else:
		coin_label.text = "Coins: %d" % amount
		coin_label.remove_theme_color_override("font_color")


func _build_level_buttons() -> void:
	for child in level_buttons.get_children():
		child.queue_free()

	for level in range(1, LevelData.MAX_LEVEL + 1):
		var info := LevelData.get_level(level)
		var btn := Button.new()
		var unlocked := SaveData.is_level_unlocked(level)
		var done := SaveData.get_levels_completed() >= level
		var status := " ✓" if done else ""
		btn.text = "Level %d: %s%s" % [level, info["title"], status]
		btn.disabled = not unlocked
		if not unlocked:
			btn.text += " (locked)"
		var lvl := level
		btn.pressed.connect(func(): GameManager.start_level(lvl))
		level_buttons.add_child(btn)
