class_name ConversationPanel
extends Control

signal choice_selected(choice_id: String)
signal back_requested

var _choice_ids: Array[String] = []

@onready var npc_name_label: Label = $VBox/NPCNameLabel
@onready var turn_label: Label = $VBox/TurnLabel
@onready var log_label: RichTextLabel = $VBox/LogLabel
@onready var choice1_button: Button = $VBox/Choices/Choice1Button
@onready var choice2_button: Button = $VBox/Choices/Choice2Button
@onready var choice3_button: Button = $VBox/Choices/Choice3Button
@onready var audio_status_label: Label = $VBox/AudioStatusLabel
@onready var back_button: Button = $VBox/BackButton


func _ready() -> void:
	choice1_button.pressed.connect(func() -> void: _emit_choice(0))
	choice2_button.pressed.connect(func() -> void: _emit_choice(1))
	choice3_button.pressed.connect(func() -> void: _emit_choice(2))
	back_button.pressed.connect(func() -> void: emit_signal("back_requested"))
	audio_status_label.text = "音声: 待機"


func set_turn(turn_data: Dictionary, choices: Array[Dictionary]) -> void:
	_choice_ids.clear()
	for choice: Dictionary in choices:
		_choice_ids.append(String(choice.get("id", "")))

	npc_name_label.text = "NPC: %s" % String(turn_data.get("npc_id", ""))
	turn_label.text = (
		"Turn %d/%d"
		% [int(turn_data.get("turn_index", 0)) + 1, int(turn_data.get("total_turns", 0))]
	)

	var npc_text: String = String(turn_data.get("npc_text", ""))
	log_label.text = npc_text

	_set_choice_button(choice1_button, choices, 0)
	_set_choice_button(choice2_button, choices, 1)
	_set_choice_button(choice3_button, choices, 2)


func set_audio_status(text: String) -> void:
	audio_status_label.text = text


func _set_choice_button(button: Button, choices: Array[Dictionary], index: int) -> void:
	if index >= choices.size():
		button.disabled = true
		button.text = "-"
		return

	button.disabled = false
	button.text = String(choices[index].get("text", "選択肢"))


func _emit_choice(index: int) -> void:
	if index >= _choice_ids.size():
		return
	emit_signal("choice_selected", _choice_ids[index])
