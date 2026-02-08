class_name VillageScreen
extends Control

signal npc_selected(npc_id: String, location: String, topic: String)
signal save_requested
signal title_requested

@onready var day_label: Label = $VBox/Status/DayLabel
@onready var tone_label: Label = $VBox/Status/ToneLabel
@onready var talks_label: Label = $VBox/Status/TalksLabel
@onready var location_filter: OptionButton = $VBox/Filters/LocationFilter
@onready var topic_filter: OptionButton = $VBox/Filters/TopicFilter
@onready var baker_button: Button = $VBox/NPCButtons/BakerButton
@onready var guard_button: Button = $VBox/NPCButtons/GuardButton
@onready var florist_button: Button = $VBox/NPCButtons/FloristButton
@onready var save_button: Button = $VBox/MenuButtons/SaveButton
@onready var title_button: Button = $VBox/MenuButtons/TitleButton
@onready var notice_label: Label = $VBox/NoticeLabel


func _ready() -> void:
	_setup_default_filters()

	baker_button.pressed.connect(func() -> void: _emit_npc_selected("baker"))
	guard_button.pressed.connect(func() -> void: _emit_npc_selected("guard"))
	florist_button.pressed.connect(func() -> void: _emit_npc_selected("florist"))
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


func set_filter_options(locations: Array[String], topics: Array[String]) -> void:
	_fill_filter(location_filter, "場所: すべて", locations)
	_fill_filter(topic_filter, "話題: すべて", topics)


func get_selected_location() -> String:
	return _selected_value(location_filter)


func get_selected_topic() -> String:
	return _selected_value(topic_filter)


func _emit_npc_selected(npc_id: String) -> void:
	emit_signal("npc_selected", npc_id, get_selected_location(), get_selected_topic())


func _setup_default_filters() -> void:
	_fill_filter(location_filter, "場所: すべて", [])
	_fill_filter(topic_filter, "話題: すべて", [])


func _fill_filter(
	filter_button: OptionButton, default_label: String, values: Array[String]
) -> void:
	filter_button.clear()
	filter_button.add_item(default_label)
	filter_button.set_item_metadata(0, "")

	for value: String in values:
		filter_button.add_item(value)
		var index: int = filter_button.item_count - 1
		filter_button.set_item_metadata(index, value)

	filter_button.select(0)


func _selected_value(filter_button: OptionButton) -> String:
	var selected: int = filter_button.selected
	if selected < 0:
		return ""
	return String(filter_button.get_item_metadata(selected))
