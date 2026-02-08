class_name SaveServiceNode
extends Node

const SAVE_VERSION: int = 1


func save_snapshot(snapshot: Dictionary, slot_name: String = "save_01.json") -> bool:
	var data_to_save: Dictionary = snapshot.duplicate(true)
	data_to_save["version"] = SAVE_VERSION

	var save_path: String = "user://%s" % slot_name
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Save open failed: %s" % save_path)
		return false

	file.store_string(JSON.stringify(data_to_save, "\t"))
	return true


func load_snapshot(slot_name: String = "save_01.json") -> Dictionary:
	var save_path: String = "user://%s" % slot_name
	if not FileAccess.file_exists(save_path):
		return {"ok": false, "reason": "Save file not found.", "data": {}}

	var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "reason": "Save open failed.", "data": {}}

	var content: String = file.get_as_text()
	var json: JSON = JSON.new()
	if json.parse(content) != OK:
		return {"ok": false, "reason": "Save file is corrupted.", "data": {}}

	var loaded: Variant = json.get_data()
	if typeof(loaded) != TYPE_DICTIONARY:
		return {"ok": false, "reason": "Save root must be dictionary.", "data": {}}

	var data: Dictionary = loaded
	if int(data.get("version", -1)) != SAVE_VERSION:
		return {"ok": false, "reason": "Unsupported save version.", "data": data}

	return {"ok": true, "reason": "", "data": data}


func delete_snapshot(slot_name: String = "save_01.json") -> bool:
	var save_path: String = "user://%s" % slot_name
	if not FileAccess.file_exists(save_path):
		return true

	var err: Error = DirAccess.remove_absolute(save_path)
	return err == OK
