class_name TestCase
extends RefCounted

var failures: Array[String] = []


func run() -> Dictionary:
	failures.clear()
	var methods: Array[String] = []

	for method_data: Dictionary in get_method_list():
		var method_name: String = String(method_data.get("name", ""))
		if method_name.begins_with("test_"):
			methods.append(method_name)

	methods.sort()
	for method_name: String in methods:
		call(method_name)

	return {
		"name": String(get_script().resource_path),
		"total": methods.size(),
		"failed": failures.size(),
		"passed": methods.size() - failures.size(),
		"failures": failures.duplicate(),
	}


func fail(message: String) -> void:
	failures.append(message)


func assert_true(condition: bool, message: String) -> void:
	if not condition:
		fail(message)


func assert_false(condition: bool, message: String) -> void:
	if condition:
		fail(message)


func assert_eq(expected: Variant, actual: Variant, message: String) -> void:
	if expected != actual:
		fail("%s | expected=%s actual=%s" % [message, str(expected), str(actual)])
