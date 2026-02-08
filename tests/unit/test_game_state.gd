class_name TestGameState
extends "res://tests/framework/test_case.gd"

const GameStateScript := preload("res://scripts/game_state.gd")


func _new_state() -> Node:
	var state: Node = GameStateScript.new()
	state.reset_state(["baker", "guard", "florist"])
	return state


func _free_state(state: Node) -> void:
	if state != null:
		state.free()


func test_ut_001_apply_turn_effects_adds_values() -> void:
	var state: Node = _new_state()
	state.apply_turn_effects(
		"baker", {"relation": 2, "mood": 1, "village_tone": 3, "rumor_town": 1}
	)

	assert_eq(2, state.relation["baker"], "UT-001 relation should increase.")
	assert_eq(1, state.mood["baker"], "UT-001 mood should increase.")
	assert_eq(53, state.village_tone, "UT-001 village_tone should increase.")
	assert_eq(1, state.rumor["town"], "UT-001 rumor should increase.")
	_free_state(state)


func test_ut_002_clamps_out_of_range_values() -> void:
	var rel_max_state: Node = _new_state()
	rel_max_state.apply_turn_effects("guard", {"relation": 999})
	assert_eq(100, rel_max_state.relation["guard"], "UT-002 relation max should be clamped.")

	var rel_min_state: Node = _new_state()
	rel_min_state.apply_turn_effects("guard", {"relation": -999})
	assert_eq(-100, rel_min_state.relation["guard"], "UT-002 relation min should be clamped.")

	var mood_state: Node = _new_state()
	mood_state.apply_turn_effects("guard", {"mood": -999})
	assert_eq(-100, mood_state.mood["guard"], "UT-002 mood min should be clamped.")

	var tone_max_state: Node = _new_state()
	tone_max_state.apply_turn_effects("guard", {"village_tone": 999})
	assert_eq(100, tone_max_state.village_tone, "UT-002 tone max should be clamped.")

	var tone_min_state: Node = _new_state()
	tone_min_state.apply_turn_effects("guard", {"village_tone": -999})
	assert_eq(0, tone_min_state.village_tone, "UT-002 tone min should be clamped.")

	var rumor_state: Node = _new_state()
	rumor_state.apply_turn_effects("guard", {"rumor_market": 999})
	rumor_state.apply_turn_effects("guard", {"rumor_market": -999})
	assert_eq(0, rumor_state.rumor["market"], "UT-002 rumor should be clamped.")

	_free_state(rel_max_state)
	_free_state(rel_min_state)
	_free_state(mood_state)
	_free_state(tone_max_state)
	_free_state(tone_min_state)
	_free_state(rumor_state)


func test_ut_003_advances_day_after_talk_limit() -> void:
	var state: Node = _new_state()
	state.advance_talk()
	state.advance_talk()
	state.advance_talk()

	assert_eq(2, state.day, "UT-003 day should move to next day.")
	assert_eq(0, state.talks_today, "UT-003 talks_today should reset.")
	_free_state(state)


func test_ut_004_clears_when_tone_reaches_threshold() -> void:
	var state: Node = _new_state()
	state.village_tone = 69
	state.apply_turn_effects("florist", {"village_tone": 1})

	assert_eq("cleared", state.get_result(), "UT-004 result should be cleared.")
	assert_true(state.is_ended(), "UT-004 game should be ended.")
	_free_state(state)


func test_ut_005_fails_when_day_limit_reached_without_clear() -> void:
	var state: Node = _new_state()
	state.day = state.MAX_DAYS
	state.talks_today = state.TALKS_PER_DAY - 1
	state.advance_talk()

	assert_eq("failed", state.get_result(), "UT-005 result should be failed.")
	assert_true(state.is_ended(), "UT-005 game should be ended.")
	_free_state(state)


func test_ut_014_loads_balance_parameters() -> void:
	var state: Node = _new_state()
	assert_eq(
		3, int(state.get_talks_per_day()), "UT-014 talks_per_day should come from balance.json."
	)
	assert_eq(7, int(state.get_max_days()), "UT-014 max_days should come from balance.json.")
	assert_eq(
		70,
		int(state.get_clear_tone_threshold()),
		"UT-014 clear_tone_threshold should come from balance.json."
	)
	_free_state(state)
