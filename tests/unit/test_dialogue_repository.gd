class_name TestDialogueRepository
extends "res://tests/framework/test_case.gd"

const DialogueRepositoryScript := preload("res://scripts/dialogue_repository.gd")


func _new_repository(directory_path: String) -> Variant:
	var repository = DialogueRepositoryScript.new()
	repository.load_from_directory(directory_path)
	return repository


func test_ut_006_loads_valid_dialogue_json() -> void:
	var repository = _new_repository("res://tests/fixtures/dialogues_valid")
	var dialogues: Array[Dictionary] = repository.find_dialogues("baker")

	assert_true(not dialogues.is_empty(), "UT-006 should load valid baker dialogue.")
	assert_eq(
		"dlg_fixture_baker_001",
		String(dialogues[0].get("id", "")),
		"UT-006 loaded id should match fixture."
	)


func test_ut_007_missing_required_keys_fallbacks() -> void:
	var repository = _new_repository("res://tests/fixtures/dialogues_invalid")
	var dialogue: Dictionary = repository.get_dialogue("baker")

	assert_eq(
		"fallback", String(dialogue.get("npc_id", "")), "UT-007 should use fallback dialogue."
	)


func test_ut_013_collects_filter_options() -> void:
	var repository = _new_repository("res://data/dialogues")
	var locations: Array[String] = repository.get_locations()
	var topics: Array[String] = repository.get_topics()

	assert_true(locations.has("square"), "UT-013 should include 'square' location.")
	assert_true(locations.has("gate"), "UT-013 should include 'gate' location.")
	assert_true(topics.has("weather"), "UT-013 should include 'weather' topic.")
	assert_true(topics.has("festival"), "UT-013 should include 'festival' topic.")
