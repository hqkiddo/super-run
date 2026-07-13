extends Control

const POWER_INFO := {
	"speed": {"name": "Speed Dash", "element": "Air", "key": "Shift"},
	"ice": {"name": "Ice Trap", "element": "Water", "key": "K"},
	"fire": {"name": "Fire Burst", "element": "Fire", "key": "L"},
	"laser": {"name": "Laser Eyes", "element": "Light", "key": "1"},
	"weather": {"name": "Weather Control", "element": "Storm", "key": "U"},
	"fly": {"name": "Sky Crash", "element": "Air", "key": "Space x2 fly, x3 slam"},
}

@onready var coins_label: Label = $VBox/CoinsLabel
@onready var upgrade_list: ItemList = $VBox/UpgradeList
@onready var info_label: Label = $VBox/InfoLabel
@onready var upgrade_button: Button = $VBox/UpgradeButton
@onready var continue_button: Button = $VBox/ContinueButton


func _ready() -> void:
	_refresh()
	upgrade_list.item_selected.connect(_on_power_selected)
	upgrade_button.pressed.connect(_on_upgrade)
	continue_button.pressed.connect(_on_continue)


func _refresh() -> void:
	var profile := SaveData.get_profile()
	coins_label.text = "Coins: %d" % profile.get("coins", 0)
	upgrade_list.clear()
	var powers: Array = profile.get("unlocked_powers", ["speed"])
	for power in powers:
		var level: int = profile.get("power_levels", {}).get(power, 1)
		var info: Dictionary = POWER_INFO.get(power, {})
		upgrade_list.add_item("%s (Lv.%d) — %s" % [info.get("name", power), level, info.get("element", "")])


func _on_power_selected(index: int) -> void:
	var profile := SaveData.get_profile()
	var powers: Array = profile.get("unlocked_powers", ["speed"])
	if index < 0 or index >= powers.size():
		return
	var power: String = powers[index]
	var level: int = profile.get("power_levels", {}).get(power, 1)
	var cost: int = SaveData.get_upgrade_cost(power)
	var info: Dictionary = POWER_INFO.get(power, {})
	if level >= 5:
		info_label.text = "%s is MAX level!" % info.get("name", power)
	else:
		info_label.text = "%s [%s] — Level %d → %d. Cost: %d coins. Key: %s" % [
			info.get("name", power), info.get("element", ""), level, level + 1, cost, info.get("key", "")
		]


func _on_upgrade() -> void:
	var selected := upgrade_list.get_selected_items()
	if selected.is_empty():
		return
	var profile := SaveData.get_profile()
	var powers: Array = profile.get("unlocked_powers", ["speed"])
	var power: String = powers[selected[0]]
	var cost: int = SaveData.get_upgrade_cost(power)
	if SaveData.upgrade_power(power, cost):
		info_label.text = "Upgraded %s!" % power
	_refresh()


func _on_continue() -> void:
	var completed: int = SaveData.get_profile().get("chapters_completed", 0)
	var next_chapter: int = GameManager.current_chapter + 1
	if next_chapter <= 6 and next_chapter <= SaveData.get_profile().get("chapters_completed", 0) + 1:
		GameManager.start_chapter(next_chapter)
	else:
		GameManager.go_to_main_menu()
