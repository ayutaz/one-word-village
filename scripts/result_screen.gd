class_name ResultScreen
extends Control

signal back_to_title_requested

@onready var result_label: Label = $VBox/ResultLabel
@onready var back_button: Button = $VBox/BackButton


func _ready() -> void:
	back_button.pressed.connect(func() -> void: emit_signal("back_to_title_requested"))


func set_result_message(text: String) -> void:
	result_label.text = text
