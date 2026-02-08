class_name TestDialogueController
extends "res://tests/framework/test_case.gd"

const DialogueControllerScript := preload("res://scripts/dialogue_controller.gd")
const DialogueRepositoryScript := preload("res://scripts/dialogue_repository.gd")
const GameStateScript := preload("res://scripts/game_state.gd")


func _new_context() -> Dictionary:
	var game_state: Node = GameStateScript.new()
	game_state.reset_state(["baker"])

	var repository = DialogueRepositoryScript.new()
	repository.load_from_directory("res://tests/fixtures/dialogues_valid")

	var controller: Node = DialogueControllerScript.new()
	controller.call("setup", repository, game_state)

	return {"state": game_state, "repository": repository, "controller": controller}


func _cleanup_context(context: Dictionary) -> void:
	var controller: Node = context.get("controller", null)
	if controller != null:
		controller.free()

	var game_state: Node = context.get("state", null)
	if game_state != null:
		game_state.free()


func test_ut_008_conversation_advances_three_turns() -> void:
	var context: Dictionary = _new_context()
	var state: Node = context["state"]
	var controller = context["controller"]

	controller.call("begin_conversation", "baker")
	controller.call("choose", "greet_soft")
	controller.call("choose", "ask_news")
	controller.call("choose", "compliment")

	assert_eq(1, state.talks_today, "UT-008 should complete one talk after 3 turns.")
	assert_true(state.relation["baker"] > 0, "UT-008 should apply relation effects.")
	_cleanup_context(context)


func test_ut_009_uses_fallback_when_candidates_missing() -> void:
	var context: Dictionary = _new_context()
	var controller = context["controller"]
	var payloads: Array[String] = []
	controller.connect("fallback_used", func(reason: String) -> void: payloads.append(reason))

	controller.call("begin_conversation", "unknown_npc")

	assert_eq(1, payloads.size(), "UT-009 should emit fallback signal once.")
	_cleanup_context(context)
