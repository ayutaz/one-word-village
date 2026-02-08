class_name DialogueController
extends Node

signal turn_presented(turn_data: Dictionary, choices: Array[Dictionary])
signal conversation_finished(npc_id: String)
signal fallback_used(reason: String)

const CHOICE_SET: Array[Dictionary] = [
	{"id": "greet_soft", "text": "やさしく挨拶する", "effects": {"relation": 1, "mood": 1}},
	{"id": "ask_news", "text": "近況を聞く", "effects": {"rumor_town": 1}},
	{"id": "compliment", "text": "褒める", "effects": {"relation": 2, "village_tone": 1}}
]

var repository: Variant
var game_state: Node

var current_dialogue: Dictionary = {}
var current_npc_id: String = ""
var turn_index: int = 0
var active: bool = false


func setup(repository_ref: Variant, game_state_ref: Node) -> void:
	repository = repository_ref
	game_state = game_state_ref


func begin_conversation(npc_id: String, location: String = "", topic: String = "") -> void:
	if repository == null or game_state == null:
		push_error("DialogueController is not initialized.")
		return

	current_npc_id = npc_id
	current_dialogue = repository.get_dialogue(npc_id, location, topic)
	turn_index = 0
	active = true

	if String(current_dialogue.get("npc_id", "")) == "fallback":
		emit_signal("fallback_used", "Dialogue fallback was used for npc_id=%s" % npc_id)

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
	return CHOICE_SET.duplicate(true)


func _present_current_turn() -> void:
	var turns: Array = current_dialogue.get("turns", [])
	if turns.is_empty():
		emit_signal("fallback_used", "Conversation has no turn data.")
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
	for choice: Dictionary in CHOICE_SET:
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
