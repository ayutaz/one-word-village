class_name GameLogger
extends RefCounted

const CAT_SYSTEM: String = "system"
const CAT_DIALOGUE: String = "dialogue"
const CAT_AUDIO: String = "audio"
const CAT_SAVE: String = "save"
const CAT_STATE: String = "state"
const CAT_UI: String = "ui"

static var enabled: bool = true


static func info(category: String, message: String) -> void:
	if not enabled:
		return
	print("[INFO][%s] %s" % [category, message])


static func warn(category: String, message: String) -> void:
	if not enabled:
		return
	push_warning("[WARN][%s] %s" % [category, message])


static func error(category: String, message: String) -> void:
	if not enabled:
		return
	push_error("[ERROR][%s] %s" % [category, message])
