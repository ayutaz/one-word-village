class_name TestSaveService
extends "res://tests/framework/test_case.gd"

const SaveServiceScript := preload("res://scripts/save_service.gd")


func _new_service() -> Node:
	return SaveServiceScript.new()


func _write_user_file(slot_name: String, text: String) -> void:
	var path: String = "user://%s" % slot_name
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)


func test_ut_010_save_and_load_snapshot() -> void:
	var service: Node = _new_service()
	var slot: String = "ut_010.json"
	var snapshot: Dictionary = {
		"version": service.SAVE_VERSION,
		"day": 3,
		"talks_today": 1,
		"relation": {"baker": 10},
		"mood": {"baker": 2},
		"rumor": {"town": 1},
		"village_tone": 55,
		"history": ["day1:baker/a"]
	}

	assert_true(service.save_snapshot(snapshot, slot), "UT-010 should save snapshot.")
	var loaded: Dictionary = service.load_snapshot(slot)
	assert_true(bool(loaded.get("ok", false)), "UT-010 should load snapshot.")
	assert_eq(3, int(loaded.get("data", {}).get("day", -1)), "UT-010 day should be restored.")
	assert_true(service.delete_snapshot(slot), "UT-010 cleanup should succeed.")
	service.free()


func test_ut_011_returns_error_for_corrupted_json() -> void:
	var service: Node = _new_service()
	var slot: String = "ut_011_corrupted.json"
	_write_user_file(slot, "{ this is invalid json")

	var loaded: Dictionary = service.load_snapshot(slot)
	assert_false(bool(loaded.get("ok", true)), "UT-011 should fail for corrupted json.")
	assert_true(service.delete_snapshot(slot), "UT-011 cleanup should succeed.")
	service.free()


func test_ut_012_returns_error_for_version_mismatch() -> void:
	var service: Node = _new_service()
	var slot: String = "ut_012_version.json"
	var payload: Dictionary = {"version": 999, "day": 1}
	_write_user_file(slot, JSON.stringify(payload))

	var loaded: Dictionary = service.load_snapshot(slot)
	assert_false(bool(loaded.get("ok", true)), "UT-012 should fail for version mismatch.")
	assert_eq(
		"Unsupported save version.",
		String(loaded.get("reason", "")),
		"UT-012 reason should explain version mismatch."
	)
	assert_true(service.delete_snapshot(slot), "UT-012 cleanup should succeed.")
	service.free()
