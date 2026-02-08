class_name VillageScreen
extends Control

signal npc_selected(npc_id: String)
signal save_requested
signal title_requested

@onready var day_label: Label = $VBox/Status/DayLabel
@onready var tone_label: Label = $VBox/Status/ToneLabel
@onready var talks_label: Label = $VBox/Status/TalksLabel
@onready var baker_button: Button = $VBox/NPCButtons/BakerButton
@onready var guard_button: Button = $VBox/NPCButtons/GuardButton
@onready var florist_button: Button = $VBox/NPCButtons/FloristButton
@onready var save_button: Button = $VBox/MenuButtons/SaveButton
@onready var title_button: Button = $VBox/MenuButtons/TitleButton
@onready var notice_label: Label = $VBox/NoticeLabel


func _ready() -> void:
	baker_button.pressed.connect(func() -> void: emit_signal("npc_selected", "baker"))
	guard_button.pressed.connect(func() -> void: emit_signal("npc_selected", "guard"))
	florist_button.pressed.connect(func() -> void: emit_signal("npc_selected", "florist"))
	save_button.pressed.connect(func() -> void: emit_signal("save_requested"))
	title_button.pressed.connect(func() -> void: emit_signal("title_requested"))
	clear_notice()


func update_status(day: int, tone: int, talks_today: int, max_talks: int) -> void:
	day_label.text = "Day: %d" % day
	tone_label.text = "Village Tone: %d" % tone
	talks_label.text = "Talks: %d/%d" % [talks_today, max_talks]


func set_notice(text: String) -> void:
	notice_label.text = text


func clear_notice() -> void:
	notice_label.text = ""
