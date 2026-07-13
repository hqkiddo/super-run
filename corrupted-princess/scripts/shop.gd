extends Control

const WeaponData = preload("res://scripts/weapon_data.gd")
const PotionData = preload("res://scripts/potion_data.gd")

@onready var coin_label: Label = $CoinLabel
@onready var item_list: VBoxContainer = $Panel/VBox/Scroll/ItemList
@onready var message_label: Label = $Panel/VBox/MessageLabel


func _ready() -> void:
	$Panel/VBox/BackButton.pressed.connect(func(): GameManager.go_to_menu())
	SaveData.coins_changed.connect(_update_coins)
	SaveData.potions_changed.connect(_refresh_shop)
	_update_coins(SaveData.get_coins())
	_refresh_shop()


func _update_coins(amount: int) -> void:
	if amount < 0:
		coin_label.text = "Your coins: %d (in debt!)" % amount
		coin_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
	else:
		coin_label.text = "Your coins: %d" % amount
		coin_label.remove_theme_color_override("font_color")


func _refresh_shop() -> void:
	_build_shop_list()


func _build_shop_list() -> void:
	for child in item_list.get_children():
		child.queue_free()

	_add_section_title("— WEAPONS —")
	_add_hands_row()
	for weapon in WeaponData.WEAPONS:
		_add_weapon_row(weapon)

	_add_section_title("— CURE POTIONS (heal the princess yourself!) —")
	for potion in PotionData.POTIONS:
		_add_potion_row(potion)


func _add_section_title(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(0.85, 0.75, 0.95))
	item_list.add_child(lbl)


func _add_hands_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	item_list.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)

	var name_lbl := Label.new()
	name_lbl.text = "Bare Hands — 1 damage"
	name_lbl.add_theme_font_size_override("font_size", 18)
	info.add_child(name_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = "You start with no sword — punch minions until you buy a weapon!"
	desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc_lbl)

	if WeaponData.is_bare_hands():
		var eq := Label.new()
		eq.text = "EQUIPPED"
		eq.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
		row.add_child(eq)
	else:
		var equip_btn := Button.new()
		equip_btn.text = "Equip"
		equip_btn.pressed.connect(_equip_hands)
		row.add_child(equip_btn)


func _equip_hands() -> void:
	SaveData.equip_weapon(WeaponData.BARE_HANDS_ID)
	message_label.text = "Fighting with bare hands again!"
	_refresh_shop()


func _add_weapon_row(weapon: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	item_list.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)

	var name_lbl := Label.new()
	name_lbl.text = "%s — %d damage" % [weapon["name"], weapon["damage"]]
	name_lbl.add_theme_font_size_override("font_size", 18)
	info.add_child(name_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = weapon["desc"]
	desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc_lbl)

	var owned: bool = SaveData.owns_weapon(weapon["id"])
	var equipped: bool = SaveData.get_equipped_weapon() == weapon["id"]

	if equipped:
		var eq := Label.new()
		eq.text = "EQUIPPED"
		eq.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
		row.add_child(eq)
	elif owned:
		var equip_btn := Button.new()
		equip_btn.text = "Equip"
		var wid: String = weapon["id"]
		equip_btn.pressed.connect(func(): _equip_weapon(wid))
		row.add_child(equip_btn)
	else:
		var buy_btn := Button.new()
		buy_btn.text = "Buy (%d)" % weapon["cost"]
		var wid2: String = weapon["id"]
		var cost: int = weapon["cost"]
		buy_btn.pressed.connect(func(): _buy_weapon(wid2, cost))
		row.add_child(buy_btn)


func _add_potion_row(potion: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	item_list.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)

	var name_lbl := Label.new()
	var owned_count: int = SaveData.get_potion_count(potion["id"])
	name_lbl.text = "%s (you have %d)" % [potion["name"], owned_count]
	name_lbl.add_theme_font_size_override("font_size", 18)
	info.add_child(name_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = potion["desc"]
	desc_lbl.add_theme_color_override("font_color", Color(0.6, 0.9, 0.7))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc_lbl)

	var unlocked: bool = SaveData.is_level_unlocked(potion["level"])
	var buy_btn := Button.new()
	if unlocked:
		buy_btn.text = "Buy (%d)" % potion["cost"]
		var pid: String = potion["id"]
		var pcost: int = potion["cost"]
		buy_btn.pressed.connect(func(): _buy_potion(pid, pcost))
	else:
		buy_btn.text = "Locked"
		buy_btn.disabled = true
	row.add_child(buy_btn)


func _buy_weapon(weapon_id: String, cost: int) -> void:
	if SaveData.buy_weapon(weapon_id, cost):
		SaveData.equip_weapon(weapon_id)
		message_label.text = "Bought and equipped %s!" % WeaponData.get_weapon(weapon_id)["name"]
		_refresh_shop()
	else:
		message_label.text = "Not enough coins!"


func _equip_weapon(weapon_id: String) -> void:
	if SaveData.equip_weapon(weapon_id):
		message_label.text = "Equipped %s!" % WeaponData.get_weapon(weapon_id)["name"]
		_refresh_shop()


func _buy_potion(potion_id: String, cost: int) -> void:
	if SaveData.buy_potion(potion_id, cost):
		message_label.text = "Bought %s! Use H near the princess in a level." % PotionData.get_potion(potion_id)["name"]
		_refresh_shop()
	else:
		message_label.text = "Not enough coins! Save the princess to earn more."
