extends SceneTree

const TEST_SCRIPT_PATHS: Array[String] = [
	"res://tests/unit/test_game_state.gd",
	"res://tests/unit/test_dialogue_repository.gd",
	"res://tests/unit/test_dialogue_controller.gd",
	"res://tests/unit/test_save_service.gd",
	"res://tests/integration/test_main_flow.gd",
	"res://tests/acceptance/test_acceptance_flow.gd",
]


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var total_cases: int = 0
	var total_passed: int = 0
	var total_failed: int = 0

	for script_path: String in TEST_SCRIPT_PATHS:
		var script_ref: Script = load(script_path)
		if script_ref == null:
			printerr("FAILED to load test script: %s" % script_path)
			total_failed += 1
			continue
		if not script_ref.can_instantiate():
			printerr("FAILED cannot instantiate test script: %s" % script_path)
			total_failed += 1
			continue

		var test_case: Variant = script_ref.new()
		if test_case == null:
			printerr("FAILED test case instance is null: %s" % script_path)
			total_failed += 1
			continue
		if not test_case.has_method("run"):
			printerr("FAILED run() missing: %s" % script_path)
			total_failed += 1
			continue

		var result: Dictionary = test_case.run()
		var failed_count: int = int(result.get("failed", 0))
		var passed_count: int = int(result.get("passed", 0))
		total_cases += int(result.get("total", 0))
		total_passed += passed_count
		total_failed += failed_count

		if failed_count == 0:
			print("PASS %s (%d tests)" % [script_path, passed_count])
			continue

		print("FAIL %s (%d failed)" % [script_path, failed_count])
		for failure_message: Variant in result.get("failures", []):
			print("  - %s" % String(failure_message))

	print("----")
	print("Total tests: %d" % total_cases)
	print("Passed: %d" % total_passed)
	print("Failed: %d" % total_failed)

	quit(0 if total_failed == 0 else 1)
