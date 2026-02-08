class_name VillageScreen
extends Control

signal npc_selected(npc_id: String, location: String, topic: String)
signal save_requested
signal title_requested

const TOPIC_LABELS: Dictionary = {"weather": "天気", "festival": "祭り", "market": "市場", "town": "村"}

@onready var day_label: Label = $VBox/Status/DayLabel
@onready var tone_label: Label = $VBox/Status/ToneLabel
@onready var talks_label: Label = $VBox/Status/TalksLabel
@onready var location_filter: OptionButton = $VBox/Filters/LocationFilter
@onready var topic_filter: OptionButton = $VBox/Filters/TopicFilter
@onready var baker_button: Button = $VBox/NPCButtons/BakerButton
@onready var guard_button: Button = $VBox/NPCButtons/GuardButton
@onready var florist_button: Button = $VBox/NPCButtons/FloristButton
@onready var rumor_empty_label: Label = $VBox/RumorMap/Margin/VBox/EmptyLabel
@onready var rumor_rows: VBoxContainer = $VBox/RumorMap/Margin/VBox/Rows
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
	update_rumor_map({})
	clear_notice()


func update_status(day: int, tone: int, talks_today: int, max_talks: int) -> void:
	day_label.text = "Day: %d" % day
	tone_label.text = "Village Tone: %d" % tone
	talks_label.text = "Talks: %d/%d" % [talks_today, max_talks]


func update_rumor_map(rumor_values: Dictionary) -> void:
	_clear_rumor_rows()

	if rumor_values.is_empty():
		rumor_empty_label.visible = true
		return

	var topics: Array[String] = []
	for key_variant: Variant in rumor_values.keys():
		topics.append(String(key_variant))
	topics.sort()

	rumor_empty_label.visible = topics.is_empty()
	for topic: String in topics:
		var value: int = clampi(int(rumor_values.get(topic, 0)), 0, 100)
		var row: HBoxContainer = HBoxContainer.new()
		row.name = "Rumor_%s" % topic

		var topic_label: Label = Label.new()
		topic_label.name = "TopicLabel"
		topic_label.custom_minimum_size = Vector2(80, 0)
		topic_label.text = _format_topic_label(topic)

		var bar: ProgressBar = ProgressBar.new()
		bar.name = "Bar"
		bar.min_value = 0
		bar.max_value = 100
		bar.value = value
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.show_percentage = false

		var value_label: Label = Label.new()
		value_label.name = "ValueLabel"
		value_label.text = str(value)

		row.add_child(topic_label)
		row.add_child(bar)
		row.add_child(value_label)
		rumor_rows.add_child(row)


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


func _clear_rumor_rows() -> void:
	for child: Node in rumor_rows.get_children():
		rumor_rows.remove_child(child)
		child.free()


func _format_topic_label(topic: String) -> String:
	return String(TOPIC_LABELS.get(topic, topic))
