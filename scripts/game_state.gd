class_name GameStateModel
extends Node

signal state_changed
signal day_finished(day: int)
signal game_cleared
signal game_failed

const SAVE_VERSION: int = 1
const BALANCE_PATH: String = "res://data/balance.json"
const GameLog := preload("res://scripts/game_logger.gd")

const MAX_DAYS: int = 7
const TALKS_PER_DAY: int = 3
const RELATION_MIN: int = -100
const RELATION_MAX: int = 100
const RUMOR_MIN: int = 0
const RUMOR_MAX: int = 100
const TONE_MIN: int = 0
const TONE_MAX: int = 100
const CLEAR_TONE_THRESHOLD: int = 70
const CLEAR_RELATION_THRESHOLD: int = 80

var day: int = 1
var talks_today: int = 0
var relation: Dictionary[String, int] = {}
var mood: Dictionary[String, int] = {}
var rumor: Dictionary[String, int] = {}
var village_tone: int = 50
var history: Array[String] = []

var _ended: bool = false
var _result: String = "running"
var _balance: Dictionary = {}


func _ready() -> void:
	_load_balance()
	if relation.is_empty():
		reset_state(["baker", "guard", "florist"])


func reset_state(npc_ids: Array) -> void:
	day = _balance_int("start_day", 1)
	talks_today = 0
	village_tone = clampi(_balance_int("start_village_tone", 50), _tone_min(), _tone_max())
	relation.clear()
	mood.clear()
	rumor.clear()
	history.clear()
	_ended = false
	_result = "running"

	for npc_id_variant: Variant in npc_ids:
		var npc_id: String = String(npc_id_variant)
		relation[npc_id] = 0
		mood[npc_id] = 0

	GameLog.info(
		GameLog.CAT_STATE,
		"state reset day=%d tone=%d talks_per_day=%d" % [day, village_tone, get_talks_per_day()]
	)
	emit_signal("state_changed")


func ensure_npc(npc_id: String) -> void:
	if not relation.has(npc_id):
		relation[npc_id] = 0
	if not mood.has(npc_id):
		mood[npc_id] = 0


func apply_turn_effects(npc_id: String, effects: Dictionary, history_key: String = "") -> void:
	if _ended:
		return

	ensure_npc(npc_id)
	relation[npc_id] = _clamp_relation(relation[npc_id] + int(effects.get("relation", 0)))
	mood[npc_id] = _clamp_relation(mood[npc_id] + int(effects.get("mood", 0)))
	village_tone = clampi(
		village_tone + int(effects.get("village_tone", 0)), _tone_min(), _tone_max()
	)

	for key_variant: Variant in effects.keys():
		var key: String = String(key_variant)
		if not key.begins_with("rumor_"):
			continue
		var topic: String = key.substr(6)
		rumor[topic] = clampi(
			int(rumor.get(topic, 0)) + int(effects[key]), _rumor_min(), _rumor_max()
		)

	if history_key != "":
		history.append("day%d:%s" % [day, history_key])

	_evaluate_outcome()
	emit_signal("state_changed")


func advance_talk() -> void:
	if _ended:
		return

	talks_today += 1
	if talks_today >= get_talks_per_day():
		_finish_day()
	else:
		emit_signal("state_changed")


func _finish_day() -> void:
	var mood_decay: int = _balance_int("mood_decay_per_day", 1)
	for npc_id_variant: Variant in mood.keys():
		var npc_id: String = String(npc_id_variant)
		mood[npc_id] = _clamp_relation(mood[npc_id] - mood_decay)

	var finished_day: int = day
	talks_today = 0
	emit_signal("day_finished", finished_day)

	if not _is_cleared():
		if day >= get_max_days():
			_set_failed()
			emit_signal("state_changed")
			return
		day += 1

	emit_signal("state_changed")


func _evaluate_outcome() -> void:
	if _is_cleared():
		_set_cleared()


func _is_cleared() -> bool:
	if village_tone >= get_clear_tone_threshold():
		return true

	for value_variant: Variant in relation.values():
		if int(value_variant) >= get_clear_relation_threshold():
			return true

	return false


func _set_cleared() -> void:
	if _ended and _result == "cleared":
		return

	_ended = true
	_result = "cleared"
	GameLog.info(GameLog.CAT_STATE, "game cleared")
	emit_signal("game_cleared")


func _set_failed() -> void:
	if _ended and _result == "failed":
		return

	_ended = true
	_result = "failed"
	GameLog.info(GameLog.CAT_STATE, "game failed")
	emit_signal("game_failed")


func _clamp_relation(value: int) -> int:
	return clampi(value, _relation_min(), _relation_max())


func snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"day": day,
		"talks_today": talks_today,
		"relation": relation.duplicate(true),
		"mood": mood.duplicate(true),
		"rumor": rumor.duplicate(true),
		"village_tone": village_tone,
		"history": history.duplicate(),
	}


func load_snapshot(data: Dictionary) -> bool:
	if int(data.get("version", -1)) != SAVE_VERSION:
		return false

	day = int(data.get("day", 1))
	talks_today = int(data.get("talks_today", 0))
	relation = _to_int_dictionary(data.get("relation", {}))
	mood = _to_int_dictionary(data.get("mood", {}))
	rumor = _to_int_dictionary(data.get("rumor", {}))
	village_tone = clampi(int(data.get("village_tone", 50)), _tone_min(), _tone_max())

	history.clear()
	var loaded_history: Array = data.get("history", [])
	for item: Variant in loaded_history:
		history.append(String(item))

	_ended = false
	_result = "running"
	_evaluate_outcome()
	emit_signal("state_changed")
	GameLog.info(GameLog.CAT_STATE, "snapshot loaded day=%d tone=%d" % [day, village_tone])
	return true


func _to_int_dictionary(raw_value: Variant) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	if typeof(raw_value) != TYPE_DICTIONARY:
		return result

	var source: Dictionary = raw_value
	for key_variant: Variant in source.keys():
		var key: String = String(key_variant)
		result[key] = int(source[key_variant])
	return result


func _load_balance() -> void:
	_balance.clear()
	if not FileAccess.file_exists(BALANCE_PATH):
		GameLog.warn(GameLog.CAT_STATE, "balance file missing: %s" % BALANCE_PATH)
		return

	var file: FileAccess = FileAccess.open(BALANCE_PATH, FileAccess.READ)
	if file == null:
		GameLog.warn(GameLog.CAT_STATE, "balance open failed: %s" % BALANCE_PATH)
		return

	var json: JSON = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		GameLog.warn(GameLog.CAT_STATE, "balance parse failed: %s" % BALANCE_PATH)
		return

	var parsed: Variant = json.get_data()
	if typeof(parsed) != TYPE_DICTIONARY:
		GameLog.warn(GameLog.CAT_STATE, "balance root must be dictionary")
		return

	_balance = parsed


func _balance_int(key: String, fallback: int) -> int:
	return int(_balance.get(key, fallback))


func _relation_min() -> int:
	return _balance_int("relation_min", RELATION_MIN)


func _relation_max() -> int:
	return _balance_int("relation_max", RELATION_MAX)


func _rumor_min() -> int:
	return _balance_int("rumor_min", RUMOR_MIN)


func _rumor_max() -> int:
	return _balance_int("rumor_max", RUMOR_MAX)


func _tone_min() -> int:
	return _balance_int("tone_min", TONE_MIN)


func _tone_max() -> int:
	return _balance_int("tone_max", TONE_MAX)


func get_talks_per_day() -> int:
	return _balance_int("talks_per_day", TALKS_PER_DAY)


func get_max_days() -> int:
	return _balance_int("max_days", MAX_DAYS)


func get_clear_tone_threshold() -> int:
	return _balance_int("clear_tone_threshold", CLEAR_TONE_THRESHOLD)


func get_clear_relation_threshold() -> int:
	return _balance_int("clear_relation_threshold", CLEAR_RELATION_THRESHOLD)


func get_debug_snapshot() -> Dictionary:
	return {
		"day": day,
		"talks_today": talks_today,
		"talks_per_day": get_talks_per_day(),
		"village_tone": village_tone,
		"relations": relation.duplicate(true),
		"moods": mood.duplicate(true),
	}


func is_ended() -> bool:
	return _ended


func get_result() -> String:
	return _result
