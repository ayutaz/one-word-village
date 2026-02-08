class_name DebugOverlay
extends Control

@onready var summary_label: Label = $Panel/Margin/VBox/SummaryLabel
@onready var relation_label: Label = $Panel/Margin/VBox/RelationLabel
@onready var mood_label: Label = $Panel/Margin/VBox/MoodLabel


func _ready() -> void:
	visible = false


func set_snapshot(snapshot: Dictionary) -> void:
	var day: int = int(snapshot.get("day", 0))
	var talks_today: int = int(snapshot.get("talks_today", 0))
	var talks_per_day: int = int(snapshot.get("talks_per_day", 0))
	var tone: int = int(snapshot.get("village_tone", 0))
	summary_label.text = "Day %d  Talks %d/%d  Tone %d" % [day, talks_today, talks_per_day, tone]

	relation_label.text = "Relation: %s" % _format_dictionary(snapshot.get("relations", {}))
	mood_label.text = "Mood: %s" % _format_dictionary(snapshot.get("moods", {}))


func toggle_visibility() -> void:
	visible = not visible


func _format_dictionary(raw_value: Variant) -> String:
	if typeof(raw_value) != TYPE_DICTIONARY:
		return "-"

	var source: Dictionary = raw_value
	if source.is_empty():
		return "-"

	var keys: Array[String] = []
	for key_variant: Variant in source.keys():
		keys.append(String(key_variant))
	keys.sort()

	var chunks: Array[String] = []
	for key: String in keys:
		chunks.append("%s=%s" % [key, str(source[key])])
	return ", ".join(chunks)
