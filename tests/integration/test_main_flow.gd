class_name TestMainFlow
extends "res://tests/framework/test_case.gd"

const MainScene := preload("res://scenes/Main.tscn")
const GameStateScript := preload("res://scripts/game_state.gd")
const SaveServiceScript := preload("res://scripts/save_service.gd")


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


func test_it_001_title_village_conversation_transition() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-001 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	main._on_start_requested()
	assert_true(main.get_node("Screens/VillageScreen").visible, "IT-001 village should be visible.")

	main._on_npc_selected("baker")
	assert_true(
		main.get_node("Screens/ConversationPanel").visible, "IT-001 conversation should be visible."
	)
	_free_main(main)
	_cleanup_singletons()


func test_it_002_three_turn_conversation_completes() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-002 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	var state: Node = _game_state()

	main._on_start_requested()
	main._on_npc_selected("baker")
	main._on_choice_selected("greet_soft")
	main._on_choice_selected("ask_news")
	main._on_choice_selected("compliment")

	assert_true(state != null, "IT-002 GameState should exist.")
	assert_eq(1, int(state.get("talks_today")), "IT-002 talks_today should be incremented.")
	assert_true(main.get_node("Screens/VillageScreen").visible, "IT-002 should return to village.")
	_free_main(main)
	_cleanup_singletons()


func test_it_003_missing_audio_does_not_break_flow() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-003 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	main._on_start_requested()
	main._on_npc_selected("baker")
	main.audio_controller.play_turn_audio("res://audio/missing.ogg")
	main._on_choice_selected("greet_soft")

	assert_true(
		main.get_node("Screens/ConversationPanel").visible,
		"IT-003 conversation should continue after missing audio."
	)
	_free_main(main)
	_cleanup_singletons()


func test_it_004_save_and_continue_restores_snapshot() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-004 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	var save_service: Node = _save_service()
	var state: Node = _game_state()

	assert_true(save_service != null, "IT-004 SaveService should exist.")
	assert_true(state != null, "IT-004 GameState should exist.")
	if save_service == null or state == null:
		_free_main(main)
		_cleanup_singletons()
		return

	save_service.call("delete_snapshot")
	main._on_start_requested()
	state.call("apply_turn_effects", "baker", {"relation": 3, "village_tone": 2}, "it004")
	var expected_day: int = int(state.get("day"))
	var expected_tone: int = int(state.get("village_tone"))
	main._on_save_requested()

	state.set("day", 6)
	state.set("village_tone", 1)
	main._on_continue_requested()

	assert_eq(expected_day, int(state.get("day")), "IT-004 day should be restored.")
	assert_eq(expected_tone, int(state.get("village_tone")), "IT-004 tone should be restored.")
	assert_true(bool(save_service.call("delete_snapshot")), "IT-004 cleanup should succeed.")
	_free_main(main)
	_cleanup_singletons()


func test_it_005_filter_mismatch_uses_fallback_dialogue() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-005 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	main._on_start_requested()
	main._on_npc_selected("baker", "gate", "festival")

	assert_eq(
		"fallback_default",
		String(main.controller.current_dialogue.get("id", "")),
		"IT-005 should use fallback when filter does not match."
	)
	_free_main(main)
	_cleanup_singletons()


func test_it_006_rumor_map_reflects_state_changes() -> void:
	var main: Node = _new_main()
	assert_true(main != null, "IT-006 main scene should instantiate.")
	if main == null:
		_cleanup_singletons()
		return

	main._on_start_requested()
	main._on_npc_selected("baker")
	main._on_choice_selected("greet_soft")
	main._on_choice_selected("ask_news")
	main._on_choice_selected("compliment")

	var rows: Node = main.get_node("Screens/VillageScreen/VBox/RumorMap/Margin/VBox/Rows")
	var weather_row: Node = rows.get_node_or_null("Rumor_weather")
	var town_row: Node = rows.get_node_or_null("Rumor_town")

	assert_true(weather_row != null, "IT-006 weather rumor row should exist.")
	assert_true(town_row != null, "IT-006 town rumor row should exist.")
	if weather_row != null:
		var weather_value_label: Label = weather_row.get_node("ValueLabel")
		assert_eq("1", weather_value_label.text, "IT-006 weather rumor value should be 1.")
	if town_row != null:
		var town_value_label: Label = town_row.get_node("ValueLabel")
		assert_eq("1", town_value_label.text, "IT-006 town rumor value should be 1.")

	_free_main(main)
	_cleanup_singletons()
