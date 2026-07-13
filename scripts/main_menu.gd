extends Control

const ChapterData = preload("res://scripts/chapter_data.gd")

@onready var profile_option: OptionButton = $VBox/ProfileHBox/ProfileOption
@onready var grade_option: OptionButton = $VBox/GradeHBox/GradeOption
@onready var chapter_list: ItemList = $VBox/ChapterList
@onready var play_button: Button = $VBox/PlayButton
@onready var coins_label: Label = $VBox/CoinsLabel
@onready var powers_label: Label = $VBox/PowersLabel

const CHAPTER_IDS := ChapterData.CHAPTER_IDS


func _ready() -> void:
	_setup_profiles()
	_setup_grades()
	_setup_chapters()
	play_button.pressed.connect(_on_play_pressed)
	profile_option.item_selected.connect(_on_profile_changed)
	grade_option.item_selected.connect(_on_grade_changed)
	_refresh_profile_info()


func _setup_profiles() -> void:
	profile_option.clear()
	for i in SaveData.get_all_profiles().size():
		profile_option.add_item(SaveData.get_all_profiles()[i].get("name", "Player %d" % (i + 1)))
	profile_option.select(SaveData.get_active_index())


func _setup_grades() -> void:
	grade_option.clear()
	for grade in MathBank.get_grade_options():
		grade_option.add_item(grade)
	var profile := SaveData.get_profile()
	var idx := MathBank.get_grade_options().find(profile.get("grade", "Early (1-2)"))
	if idx >= 0:
		grade_option.select(idx)


func _setup_chapters() -> void:
	chapter_list.clear()
	var completed: int = SaveData.get_profile().get("chapters_completed", 0)
	for ch in CHAPTER_IDS:
		var req: int = ch.get("requires", 0)
		if req == 0 or completed >= req:
			chapter_list.add_item(ch["label"])
			chapter_list.set_item_metadata(chapter_list.item_count - 1, ch["id"])
	chapter_list.select(0)


func _on_profile_changed(index: int) -> void:
	SaveData.set_active_profile(index)
	_setup_grades()
	_setup_chapters()
	_refresh_profile_info()


func _on_grade_changed(index: int) -> void:
	SaveData.set_profile_grade(SaveData.get_active_index(), grade_option.get_item_text(index))
	_refresh_profile_info()


func _refresh_profile_info() -> void:
	var profile := SaveData.get_profile()
	coins_label.text = "Coins: %d" % profile.get("coins", 0)
	powers_label.text = "Powers: %s" % ", ".join(profile.get("unlocked_powers", ["speed"]))


func _on_play_pressed() -> void:
	var selected := chapter_list.get_selected_items()
	if selected.is_empty():
		return
	var chapter_id: int = chapter_list.get_item_metadata(selected[0])
	GameManager.start_chapter(chapter_id)
