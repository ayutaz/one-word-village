class_name TitleScreen
extends Control

signal start_requested
signal continue_requested
signal quit_requested

@onready var start_button: Button = $VBox/StartButton
@onready var continue_button: Button = $VBox/ContinueButton
@onready var quit_button: Button = $VBox/QuitButton
@onready var notice_label: Label = $VBox/NoticeLabel


func _ready() -> void:
	start_button.pressed.connect(func() -> void: emit_signal("start_requested"))
	continue_button.pressed.connect(func() -> void: emit_signal("continue_requested"))
	quit_button.pressed.connect(func() -> void: emit_signal("quit_requested"))
	clear_notice()


func set_notice(text: String) -> void:
	notice_label.text = text


func clear_notice() -> void:
	notice_label.text = ""
