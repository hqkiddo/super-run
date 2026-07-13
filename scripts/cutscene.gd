extends Control

var _dialogue: Array = []
var _index: int = 0
var _is_outro: bool = false

@onready var speaker_label: Label = $Panel/VBox/SpeakerLabel
@onready var text_label: Label = $Panel/VBox/TextLabel
@onready var next_button: Button = $Panel/VBox/NextButton
@onready var chapter_title: Label = $Panel/VBox/ChapterTitle


func _ready() -> void:
	_is_outro = GameManager.cutscene_mode == "outro"
	_load_dialogue(_is_outro)
	next_button.pressed.connect(_on_next)
	if _is_outro:
		next_button.text = "Back to Menu >>"
	_show_line()


func _load_dialogue(outro: bool) -> void:
	_is_outro = outro
	var file := FileAccess.open("res://data/story_dialogue.json", FileAccess.READ)
	var json := JSON.new()
	json.parse(file.get_as_text())
	var key := "chapter_%d" % GameManager.current_chapter
	var chapter_data: Dictionary = json.data.get(key, {})
	chapter_title.text = chapter_data.get("title", "Chapter")
	_dialogue = chapter_data.get("outro" if outro else "intro", [])
	_index = 0


func _show_line() -> void:
	if _index >= _dialogue.size():
		_on_dialogue_done()
		return
	var line: Dictionary = _dialogue[_index]
	speaker_label.text = line.get("speaker", "")
	text_label.text = line.get("text", "")


func _on_next() -> void:
	_index += 1
	_show_line()


func _on_dialogue_done() -> void:
	if not _is_outro:
		GameManager.start_level_after_cutscene()
	else:
		GameManager.go_to_main_menu()
