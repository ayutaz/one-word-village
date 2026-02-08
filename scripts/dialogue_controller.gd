class_name DialogueController
extends Node

signal turn_presented(turn_data: Dictionary, choices: Array[Dictionary])
signal conversation_finished(npc_id: String)
signal fallback_used(reason: String)

const BALANCE_PATH: String = "res://data/balance.json"
const GameLog := preload("res://scripts/game_logger.gd")
const CHOICE_SET_DEFAULT: Array[Dictionary] = [
	{"id": "greet_soft", "text": "やさしく挨拶する", "effects": {"relation": 1, "mood": 1}},
	{"id": "ask_news", "text": "近況を聞く", "effects": {"rumor_town": 1}},
	{"id": "compliment", "text": "褒める", "effects": {"relation": 2, "village_tone": 1}}
]

var repository: Variant
var game_state: GameStateModel
var choice_set: Array[Dictionary] = CHOICE_SET_DEFAULT.duplicate(true)

var current_dialogue: Dictionary = {}
var current_npc_id: String = ""
var turn_index: int = 0
var active: bool = false


func setup(repository_ref: Variant, game_state_ref: GameStateModel) -> void:
	repository = repository_ref
	game_state = game_state_ref
	_load_choice_set()


func begin_conversation(npc_id: String, location: String = "", topic: String = "") -> void:
	if repository == null or game_state == null:
		GameLog.error(GameLog.CAT_DIALOGUE, "DialogueController is not initialized.")
		return

	current_npc_id = npc_id
	current_dialogue = repository.get_dialogue(npc_id, location, topic)
	turn_index = 0
	active = true

	if String(current_dialogue.get("npc_id", "")) == "fallback":
		var reason: String = "Dialogue fallback was used for npc_id=%s" % npc_id
		emit_signal("fallback_used", reason)
		GameLog.warn(GameLog.CAT_DIALOGUE, reason)

	_present_current_turn()


func choose(choice_id: String) -> void:
	if not active:
		return

	var turns: Array = current_dialogue.get("turns", [])
	if turn_index >= turns.size():
		_finish_conversation()
		return

	var turn: Dictionary = turns[turn_index]
	var merged_effects: Dictionary = _merge_effects(
		turn.get("effects", {}), _choice_effects(choice_id)
	)
	var history_key: String = (
		"%s/%s/%s" % [current_npc_id, String(current_dialogue.get("id", "unknown")), choice_id]
	)
	game_state.apply_turn_effects(current_npc_id, merged_effects, history_key)

	turn_index += 1
	if turn_index >= turns.size():
		_finish_conversation()
	else:
		_present_current_turn()


func get_choices() -> Array[Dictionary]:
	return choice_set.duplicate(true)


func _present_current_turn() -> void:
	var turns: Array = current_dialogue.get("turns", [])
	if turns.is_empty():
		var reason: String = "Conversation has no turn data."
		emit_signal("fallback_used", reason)
		GameLog.warn(GameLog.CAT_DIALOGUE, reason)
		_finish_conversation()
		return

	if turn_index >= turns.size():
		_finish_conversation()
		return

	var turn: Dictionary = turns[turn_index]
	var payload: Dictionary = {
		"npc_id": current_npc_id,
		"dialogue_id": String(current_dialogue.get("id", "")),
		"turn_index": turn_index,
		"total_turns": turns.size(),
		"player_text": String(turn.get("player_text", "")),
		"npc_text": String(turn.get("npc_text", "")),
		"audio": String(turn.get("audio", ""))
	}

	emit_signal("turn_presented", payload, get_choices())


func _choice_effects(choice_id: String) -> Dictionary:
	for choice: Dictionary in choice_set:
		if String(choice.get("id", "")) == choice_id:
			return choice.get("effects", {}).duplicate(true)
	return {}


func _merge_effects(base: Dictionary, extra: Dictionary) -> Dictionary:
	var merged: Dictionary = {}

	for key_variant: Variant in base.keys():
		merged[key_variant] = int(base[key_variant])

	for key_variant: Variant in extra.keys():
		merged[key_variant] = int(merged.get(key_variant, 0)) + int(extra[key_variant])

	return merged


func _finish_conversation() -> void:
	active = false
	game_state.advance_talk()
	emit_signal("conversation_finished", current_npc_id)


func _load_choice_set() -> void:
	choice_set = CHOICE_SET_DEFAULT.duplicate(true)
	if not FileAccess.file_exists(BALANCE_PATH):
		return

	var file: FileAccess = FileAccess.open(BALANCE_PATH, FileAccess.READ)
	if file == null:
		return

	var json: JSON = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return

	var parsed: Variant = json.get_data()
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var root: Dictionary = parsed
	var choice_list_variant: Variant = root.get("choice_set", [])
	if typeof(choice_list_variant) != TYPE_ARRAY:
		return

	var loaded: Array[Dictionary] = []
	for item: Variant in choice_list_variant:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = item
		var choice_id: String = String(choice.get("id", "")).strip_edges()
		var choice_text: String = String(choice.get("text", "")).strip_edges()
		var effects_variant: Variant = choice.get("effects", {})
		if choice_id == "" or choice_text == "":
			continue
		if typeof(effects_variant) != TYPE_DICTIONARY:
			continue

		var effects: Dictionary = effects_variant
		loaded.append({"id": choice_id, "text": choice_text, "effects": effects.duplicate(true)})

	if loaded.is_empty():
		return

	choice_set = loaded
