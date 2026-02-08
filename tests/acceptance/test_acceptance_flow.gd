class_name TestAcceptanceFlow
extends "res://tests/framework/test_case.gd"

const MainScene := preload("res://scenes/Main.tscn")
const GameStateScript := preload("res://scripts/game_state.gd")
const SaveServiceScript := preload("res://scripts/save_service.gd")
const DialogueRepositoryScript := preload("res://scripts/dialogue_repository.gd")
const AudioControllerScript := preload("res://scripts/audio_controller.gd")


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _ensure_singletons() -> void:
	var tree: SceneTree = _tree()
	if tree == null or tree.root == null:
		return

	if tree.root.get_node_or_null("GameState") == null:
		var state: Node = GameStateScript.new()
		state.name = "GameState"
		state.set_meta("test_created_singleton", true)
		tree.root.add_child(state)
	if tree.root.get_node_or_null("SaveService") == null:
		var save_service: Node = SaveServiceScript.new()
		save_service.name = "SaveService"
		save_service.set_meta("test_created_singleton", true)
		tree.root.add_child(save_service)


func _cleanup_singletons() -> void:
	var tree: SceneTree = _tree()
	if tree == null or tree.root == null:
		return

	for name: String in ["GameState", "SaveService"]:
		var node: Node = tree.root.get_node_or_null(name)
		if node == null:
			continue
		if not bool(node.get_meta("test_created_singleton", false)):
			continue
		tree.root.remove_child(node)
		node.free()


func _new_main() -> Node:
	var tree: SceneTree = _tree()
	if tree == null or tree.root == null:
		return null

	_ensure_singletons()
	var main: Node = MainScene.instantiate()
	tree.root.add_child(main)
	return main


func _free_main(main: Node) -> void:
	if main == null:
		return
	if main.get_parent() != null:
		main.get_parent().remove_child(main)
	main.free()


func _game_state() -> Node:
	var tree: SceneTree = _tree()
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("GameState")


func _save_service() -> Node:
	var tree: SceneTree = _tree()
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("SaveService")


func _write_user_file(slot_name: String, text: String) -> void:
	var path: String = "user://%s" % slot_name
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)


func test_at_001_can_start_and_select_npcs() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "AT-001 main should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	main._on_start_requested()
	var village: Node = main.get_node("Screens/VillageScreen")
	assert_true(village.visible, "AT-001 village screen should be visible.")
	assert_true(
		village.get_node("VBox/NPCButtons/BakerButton").visible, "AT-001 baker should be visible."
	)
	assert_true(
		village.get_node("VBox/NPCButtons/GuardButton").visible, "AT-001 guard should be visible."
	)
	assert_true(
		village.get_node("VBox/NPCButtons/FloristButton").visible,
		"AT-001 florist should be visible."
	)

	_free_main(main)
	_cleanup_singletons()


func test_at_002_each_npc_has_three_turns() -> void:
	var repository = DialogueRepositoryScript.new()
	repository.load_from_directory("res://data/dialogues")

	for npc_id: String in ["baker", "guard", "florist"]:
		var dialogue: Dictionary = repository.get_dialogue(npc_id)
		var turns: Array = dialogue.get("turns", [])
		assert_true(turns.size() >= 3, "AT-002 dialogue must have >=3 turns for %s." % npc_id)


func test_at_003_missing_audio_does_not_stop_playback_flow() -> void:
	var controller: Node = AudioControllerScript.new()
	var unavailable_count: Array[int] = [0]
	var finished_count: Array[int] = [0]
	controller.connect(
		"playback_unavailable", func(_reason: String) -> void: unavailable_count[0] += 1
	)
	controller.connect("playback_finished", func() -> void: finished_count[0] += 1)

	controller.call("play_turn_audio", "res://audio/not_found.ogg")
	assert_eq(1, unavailable_count[0], "AT-003 missing audio should emit unavailable once.")
	assert_eq(1, finished_count[0], "AT-003 missing audio should emit finished once.")
	controller.free()


func test_at_004_day_progression_and_result_update() -> void:
	var state: Node = GameStateScript.new()
	state.reset_state(["baker", "guard", "florist"])

	state.advance_talk()
	state.advance_talk()
	state.advance_talk()
	assert_eq(2, int(state.day), "AT-004 day should advance after talk limit.")

	state.village_tone = 69
	state.apply_turn_effects("baker", {"village_tone": 1})
	assert_eq("cleared", String(state.get_result()), "AT-004 tone threshold should clear game.")
	state.free()


func test_at_005_save_and_load_restores_snapshot() -> void:
	_ensure_singletons()
	var state: Node = _game_state()
	var save_service: Node = _save_service()
	assert_true(state != null and save_service != null, "AT-005 singletons should exist.")
	if state == null or save_service == null:
		_cleanup_singletons()
		return

	save_service.call("delete_snapshot", "at_005.json")
	state.call("reset_state", ["baker", "guard", "florist"])
	state.call("apply_turn_effects", "baker", {"relation": 5, "village_tone": 2}, "at005")
	assert_true(
		bool(save_service.call("save_snapshot", state.call("snapshot"), "at_005.json")),
		"AT-005 save should succeed."
	)

	state.set("day", 6)
	var loaded: Dictionary = save_service.call("load_snapshot", "at_005.json")
	assert_true(bool(loaded.get("ok", false)), "AT-005 load should succeed.")
	assert_true(
		bool(state.call("load_snapshot", loaded.get("data", {}))),
		"AT-005 state load should succeed."
	)
	assert_eq(1, int(state.get("day")), "AT-005 day should be restored.")
	assert_true(
		bool(save_service.call("delete_snapshot", "at_005.json")), "AT-005 cleanup should succeed."
	)
	_cleanup_singletons()


func test_at_006_invalid_dialogue_uses_fallback() -> void:
	var repository = DialogueRepositoryScript.new()
	repository.load_from_directory("res://tests/fixtures/dialogues_invalid")
	var dialogue: Dictionary = repository.get_dialogue("baker")
	assert_eq(
		"fallback", String(dialogue.get("npc_id", "")), "AT-006 should use fallback dialogue."
	)


func test_at_007_corrupted_save_is_detected() -> void:
	var service: Node = SaveServiceScript.new()
	var slot: String = "at_007_corrupted.json"
	_write_user_file(slot, "{ not valid json")
	var loaded: Dictionary = service.call("load_snapshot", slot)
	assert_false(bool(loaded.get("ok", true)), "AT-007 corrupted save should be rejected.")
	assert_true(bool(service.call("delete_snapshot", slot)), "AT-007 cleanup should succeed.")
	service.free()
