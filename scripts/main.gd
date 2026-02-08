class_name Main
extends Control

const NPC_IDS: Array[String] = ["baker", "guard", "florist"]
const DialogueRepositoryScript := preload("res://scripts/dialogue_repository.gd")
const DialogueControllerScript := preload("res://scripts/dialogue_controller.gd")
const AudioControllerScript := preload("res://scripts/audio_controller.gd")

var repository = DialogueRepositoryScript.new()
var controller = DialogueControllerScript.new()
var audio_controller = AudioControllerScript.new()
var _awaiting_day_result: bool = false

@onready var title_screen = $Screens/TitleScreen
@onready var village_screen = $Screens/VillageScreen
@onready var conversation_panel = $Screens/ConversationPanel
@onready var day_result_screen = $Screens/DayResultScreen
@onready var result_screen = $Screens/ResultScreen


func _ready() -> void:
	add_child(controller)
	add_child(audio_controller)

	var state: Node = _game_state()
	if state == null:
		push_error("GameState autoload is missing.")
		return
	controller.call("setup", repository, state)
	repository.load_from_directory("res://data/dialogues")
	village_screen.call(
		"set_filter_options", repository.call("get_locations"), repository.call("get_topics")
	)

	_connect_signals()
	_start_new_game()
	_show_screen("title")


func _game_state() -> Node:
	return get_tree().root.get_node_or_null("GameState")


func _save_service() -> Node:
	return get_tree().root.get_node_or_null("SaveService")


func _connect_signals() -> void:
	title_screen.connect("start_requested", _on_start_requested)
	title_screen.connect("continue_requested", _on_continue_requested)
	title_screen.connect("quit_requested", _on_quit_requested)

	village_screen.connect("npc_selected", _on_npc_selected)
	village_screen.connect("save_requested", _on_save_requested)
	village_screen.connect("title_requested", _on_back_to_title)

	conversation_panel.connect("choice_selected", _on_choice_selected)
	conversation_panel.connect("back_requested", _on_conversation_back)

	day_result_screen.connect("next_day_requested", _on_next_day_requested)
	result_screen.connect("back_to_title_requested", _on_back_to_title)

	controller.connect("turn_presented", _on_turn_presented)
	controller.connect("conversation_finished", _on_conversation_finished)
	controller.connect("fallback_used", _on_fallback_used)

	audio_controller.connect("playback_unavailable", _on_playback_unavailable)
	audio_controller.connect("playback_finished", _on_playback_finished)

	var state: Node = _game_state()
	if state == null:
		push_error("GameState autoload is missing.")
		return
	state.connect("day_finished", _on_day_finished)
	state.connect("game_cleared", _on_game_cleared)
	state.connect("game_failed", _on_game_failed)


func _start_new_game() -> void:
	var state: Node = _game_state()
	if state == null:
		return

	state.call("reset_state", NPC_IDS)
	_awaiting_day_result = false
	_refresh_village()
	title_screen.call("clear_notice")


func _refresh_village() -> void:
	var state: Node = _game_state()
	if state == null:
		return

	village_screen.call(
		"update_status",
		int(state.get("day")),
		int(state.get("village_tone")),
		int(state.get("talks_today")),
		int(state.get("TALKS_PER_DAY"))
	)


func _show_screen(screen_name: String) -> void:
	title_screen.visible = screen_name == "title"
	village_screen.visible = screen_name == "village"
	conversation_panel.visible = screen_name == "conversation"
	day_result_screen.visible = screen_name == "day_result"
	result_screen.visible = screen_name == "result"


func _on_start_requested() -> void:
	_start_new_game()
	_show_screen("village")


func _on_continue_requested() -> void:
	var save_service: Node = _save_service()
	var state: Node = _game_state()
	if save_service == null or state == null:
		title_screen.call("set_notice", "ロード失敗: システム初期化エラー")
		return

	var loaded: Dictionary = save_service.call("load_snapshot")
	if not bool(loaded.get("ok", false)):
		title_screen.call("set_notice", "ロード失敗: %s" % String(loaded.get("reason", "unknown")))
		return

	if not bool(state.call("load_snapshot", loaded.get("data", {}))):
		title_screen.call("set_notice", "ロード失敗: バージョン不一致")
		return

	_refresh_village()
	title_screen.call("clear_notice")
	_show_screen("village")


func _on_quit_requested() -> void:
	get_tree().quit()


func _on_back_to_title() -> void:
	_show_screen("title")


func _on_npc_selected(npc_id: String, location: String = "", topic: String = "") -> void:
	_awaiting_day_result = false
	village_screen.call("clear_notice")
	conversation_panel.call("set_audio_status", "音声: 再生待機")
	controller.call("begin_conversation", npc_id, location, topic)
	_show_screen("conversation")


func _on_choice_selected(choice_id: String) -> void:
	controller.call("choose", choice_id)


func _on_conversation_back() -> void:
	_show_screen("village")
	_refresh_village()


func _on_turn_presented(turn_data: Dictionary, choices: Array[Dictionary]) -> void:
	conversation_panel.call("set_turn", turn_data, choices)
	audio_controller.call("play_turn_audio", String(turn_data.get("audio", "")))


func _on_conversation_finished(_npc_id: String) -> void:
	var state: Node = _game_state()
	if state == null:
		return

	_refresh_village()

	var result: String = String(state.call("get_result"))
	if result == "cleared":
		_show_result(true)
		return
	if result == "failed":
		_show_result(false)
		return

	if _awaiting_day_result:
		_awaiting_day_result = false
		_show_screen("day_result")
		return

	_show_screen("village")


func _on_day_finished(finished_day: int) -> void:
	day_result_screen.call("set_message", "Day %d が終了しました。" % finished_day)
	_awaiting_day_result = true


func _on_next_day_requested() -> void:
	var state: Node = _game_state()
	if state == null:
		return

	_refresh_village()
	var result: String = String(state.call("get_result"))
	if result == "cleared":
		_show_result(true)
		return
	if result == "failed":
		_show_result(false)
		return

	_show_screen("village")


func _on_playback_unavailable(reason: String) -> void:
	conversation_panel.call("set_audio_status", "音声: %s" % reason)


func _on_playback_finished() -> void:
	if conversation_panel.visible:
		conversation_panel.call("set_audio_status", "音声: 再生完了")


func _on_fallback_used(reason: String) -> void:
	conversation_panel.call("set_audio_status", "会話フォールバック: %s" % reason)


func _on_save_requested() -> void:
	var save_service: Node = _save_service()
	var state: Node = _game_state()
	if save_service == null or state == null:
		village_screen.call("set_notice", "セーブに失敗しました。")
		return

	var ok: bool = bool(save_service.call("save_snapshot", state.call("snapshot")))
	if ok:
		village_screen.call("set_notice", "セーブしました。")
	else:
		village_screen.call("set_notice", "セーブに失敗しました。")


func _on_game_cleared() -> void:
	_show_result(true)


func _on_game_failed() -> void:
	_show_result(false)


func _show_result(cleared: bool) -> void:
	if cleared:
		result_screen.call("set_result_message", "クリア！ 村の雰囲気がよくなりました。")
	else:
		result_screen.call("set_result_message", "ゲームオーバー。目標を達成できませんでした。")
	_show_screen("result")
