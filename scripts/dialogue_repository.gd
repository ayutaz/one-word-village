class_name DialogueRepository
extends RefCounted

const REQUIRED_KEYS: Array[String] = ["id", "npc_id", "turns"]
const GameLog := preload("res://scripts/game_logger.gd")

var dialogues: Array[Dictionary] = []
var fallback_dialogue: Dictionary = {
	"id": "fallback_default",
	"npc_id": "fallback",
	"location": "square",
	"topic": "general",
	"turns":
	[
		{
			"player_line_id": "fallback",
			"player_text": "こんにちは。",
			"npc_text": "今日はいい日だね。",
			"audio": "",
			"effects": {"relation": 0, "mood": 0, "village_tone": 0}
		}
	]
}


func load_from_directory(directory_path: String = "res://data/dialogues") -> void:
	dialogues.clear()

	var dir: DirAccess = DirAccess.open(directory_path)
	if dir == null:
		GameLog.warn(GameLog.CAT_DIALOGUE, "Dialogue directory not found: %s" % directory_path)
		return

	dir.list_dir_begin()
	while true:
		var filename: String = dir.get_next()
		if filename == "":
			break
		if dir.current_is_dir():
			continue
		if not filename.ends_with(".json"):
			continue

		var dialogue: Dictionary = _read_dialogue_file(directory_path.path_join(filename))
		if dialogue.is_empty():
			continue
		dialogues.append(dialogue)
	dir.list_dir_end()
	GameLog.info(
		GameLog.CAT_DIALOGUE, "loaded dialogues=%d from %s" % [dialogues.size(), directory_path]
	)


func _read_dialogue_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		GameLog.warn(GameLog.CAT_DIALOGUE, "Dialogue file does not exist: %s" % file_path)
		return {}

	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		GameLog.warn(GameLog.CAT_DIALOGUE, "Dialogue file open failed: %s" % file_path)
		return {}

	var text: String = file.get_as_text()
	var json: JSON = JSON.new()
	var parse_result: int = json.parse(text)
	if parse_result != OK:
		GameLog.warn(GameLog.CAT_DIALOGUE, "Dialogue JSON parse failed: %s" % file_path)
		return {}

	var data: Variant = json.get_data()
	if typeof(data) != TYPE_DICTIONARY:
		GameLog.warn(
			GameLog.CAT_DIALOGUE, "Dialogue JSON root must be a dictionary: %s" % file_path
		)
		return {}

	var dialogue: Dictionary = data
	if not _is_valid_dialogue(dialogue):
		GameLog.warn(GameLog.CAT_DIALOGUE, "Dialogue JSON validation failed: %s" % file_path)
		return {}

	return dialogue


func _is_valid_dialogue(dialogue: Dictionary) -> bool:
	for key: String in REQUIRED_KEYS:
		if not dialogue.has(key):
			return false

	var turns: Variant = dialogue.get("turns", [])
	if typeof(turns) != TYPE_ARRAY:
		return false

	var turn_list: Array = turns
	if turn_list.is_empty():
		return false

	return true


func find_dialogues(
	npc_id: String = "", location: String = "", topic: String = ""
) -> Array[Dictionary]:
	var results: Array[Dictionary] = []

	for dialogue: Dictionary in dialogues:
		if npc_id != "" and String(dialogue.get("npc_id", "")) != npc_id:
			continue
		if location != "" and String(dialogue.get("location", "")) != location:
			continue
		if topic != "" and String(dialogue.get("topic", "")) != topic:
			continue
		results.append(dialogue)

	return results


func get_dialogue(npc_id: String, location: String = "", topic: String = "") -> Dictionary:
	var candidates: Array[Dictionary] = find_dialogues(npc_id, location, topic)
	if candidates.is_empty():
		GameLog.warn(
			GameLog.CAT_DIALOGUE,
			"fallback dialogue used npc_id=%s location=%s topic=%s" % [npc_id, location, topic]
		)
		return fallback_dialogue.duplicate(true)

	return candidates[0].duplicate(true)


func get_locations() -> Array[String]:
	return _collect_unique_values("location")


func get_topics() -> Array[String]:
	return _collect_unique_values("topic")


func _collect_unique_values(key_name: String) -> Array[String]:
	var unique_values: Dictionary = {}

	for dialogue: Dictionary in dialogues:
		var value: String = String(dialogue.get(key_name, "")).strip_edges()
		if value == "":
			continue
		unique_values[value] = true

	var results: Array[String] = []
	for key_variant: Variant in unique_values.keys():
		results.append(String(key_variant))

	results.sort()
	return results
