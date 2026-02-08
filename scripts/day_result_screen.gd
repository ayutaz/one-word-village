class_name DayResultScreen
extends Control

signal next_day_requested

@onready var result_label: Label = $VBox/ResultLabel
@onready var next_button: Button = $VBox/NextButton


func _ready() -> void:
	next_button.pressed.connect(func() -> void: emit_signal("next_day_requested"))


func set_message(text: String) -> void:
	result_label.text = text
