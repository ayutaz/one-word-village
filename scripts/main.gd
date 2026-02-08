class_name Main
extends Control

const NPC_IDS: Array[String] = ["baker", "guard", "florist"]
const DialogueRepositoryScript := preload("res://scripts/dialogue_repository.gd")
const DialogueControllerScript := preload("res://scripts/dialogue_controller.gd")
const AudioControllerScript := preload("res://scripts/audio_controller.gd")
const DebugOverlayScript := preload("res://scripts/debug_overlay.gd")
const GameLog := preload("res://scripts/game_logger.gd")

var repository: DialogueRepository = DialogueRepositoryScript.new()
var controller: DialogueController = DialogueControllerScript.new()
var audio_controller: AudioController = AudioControllerScript.new()
var _awaiting_day_result: bool = false

@onready var title_screen: TitleScreen = $Screens/TitleScreen
@onready var village_screen: VillageScreen = $Screens/VillageScreen
@onready var conversation_panel: ConversationPanel = $Screens/ConversationPanel
@onready var day_result_screen: DayResultScreen = $Screens/DayResultScreen
@onready var result_screen: ResultScreen = $Screens/ResultScreen
@onready var debug_overlay: DebugOverlayScript = $DebugOverlay


func _ready() -> void:
	add_child(controller)
	add_child(audio_controller)

	var state: GameStateModel = _game_state()
	if state == null:
		GameLog.error(GameLog.CAT_SYSTEM, "GameState autoload is missing.")
		return

	controller.setup(repository, state)
	repository.load_from_directory("res://data/dialogues")
	village_screen.set_filter_options(repository.get_locations(), repository.get_topics())

	_connect_signals()
	_start_new_game()
	_show_screen("title")
	_refresh_debug_overlay()
	GameLog.info(GameLog.CAT_SYSTEM, "main initialized")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event: InputEventKey = event
		if key_event.keycode == KEY_F3:
			debug_overlay.toggle_visibility()


func _game_state() -> GameStateModel:
	var node: Node = get_tree().root.get_node_or_null("GameState")
	return node as GameStateModel


func _save_service() -> SaveServiceNode:
	var node: Node = get_tree().root.get_node_or_null("SaveService")
	return node as SaveServiceNode


func _connect_signals() -> void:
	title_screen.start_requested.connect(_on_start_requested)
	title_screen.continue_requested.connect(_on_continue_requested)
	title_screen.quit_requested.connect(_on_quit_requested)

	village_screen.npc_selected.connect(_on_npc_selected)
	village_screen.save_requested.connect(_on_save_requested)
	village_screen.title_requested.connect(_on_back_to_title)

	conversation_panel.choice_selected.connect(_on_choice_selected)
	conversation_panel.back_requested.connect(_on_conversation_back)

	day_result_screen.next_day_requested.connect(_on_next_day_requested)
	result_screen.back_to_title_requested.connect(_on_back_to_title)

	controller.turn_presented.connect(_on_turn_presented)
	controller.conversation_finished.connect(_on_conversation_finished)
	controller.fallback_used.connect(_on_fallback_used)

	audio_controller.playback_unavailable.connect(_on_playback_unavailable)
	audio_controller.playback_finished.connect(_on_playback_finished)

	var state: GameStateModel = _game_state()
	if state == null:
		GameLog.error(GameLog.CAT_SYSTEM, "GameState autoload is missing on signal setup.")
		return
	state.day_finished.connect(_on_day_finished)
	state.game_cleared.connect(_on_game_cleared)
	state.game_failed.connect(_on_game_failed)
	state.state_changed.connect(_on_state_changed)


func _start_new_game() -> void:
	var state: GameStateModel = _game_state()
	if state == null:
		return

	state.reset_state(NPC_IDS)
	_awaiting_day_result = false
	_refresh_village()
	title_screen.clear_notice()
	GameLog.info(GameLog.CAT_STATE, "start new game")


func _refresh_village() -> void:
	var state: GameStateModel = _game_state()
	if state == null:
		return

	village_screen.update_status(
		state.day, state.village_tone, state.talks_today, state.get_talks_per_day()
	)
	village_screen.update_rumor_map(state.rumor)


func _refresh_debug_overlay() -> void:
	var state: GameStateModel = _game_state()
	if state == null:
		return
	debug_overlay.set_snapshot(state.get_debug_snapshot())


func _show_screen(screen_name: String) -> void:
	title_screen.visible = screen_name == "title"
	village_screen.visible = screen_name == "village"
	conversation_panel.visible = screen_name == "conversation"
	day_result_screen.visible = screen_name == "day_result"
	result_screen.visible = screen_name == "result"


func _on_state_changed() -> void:
	_refresh_debug_overlay()


func _on_start_requested() -> void:
	_start_new_game()
	_show_screen("village")


func _on_continue_requested() -> void:
	var save_service: SaveServiceNode = _save_service()
	var state: GameStateModel = _game_state()
	if save_service == null or state == null:
		title_screen.set_notice("ロード失敗: システム初期化エラー")
		return

	var loaded: Dictionary = save_service.load_snapshot()
	if not bool(loaded.get("ok", false)):
		title_screen.set_notice("ロード失敗: %s" % String(loaded.get("reason", "unknown")))
		return

	if not state.load_snapshot(loaded.get("data", {})):
		title_screen.set_notice("ロード失敗: バージョン不一致")
		return

	_refresh_village()
	title_screen.clear_notice()
	_show_screen("village")


func _on_quit_requested() -> void:
	get_tree().quit()


func _on_back_to_title() -> void:
	_show_screen("title")


func _on_npc_selected(npc_id: String, location: String = "", topic: String = "") -> void:
	_awaiting_day_result = false
	village_screen.clear_notice()
	conversation_panel.set_audio_status("音声: 再生待機")
	controller.begin_conversation(npc_id, location, topic)
	_show_screen("conversation")
	GameLog.info(
		GameLog.CAT_UI, "npc selected npc_id=%s location=%s topic=%s" % [npc_id, location, topic]
	)


func _on_choice_selected(choice_id: String) -> void:
	controller.choose(choice_id)


func _on_conversation_back() -> void:
	_show_screen("village")
	_refresh_village()


func _on_turn_presented(turn_data: Dictionary, choices: Array[Dictionary]) -> void:
	conversation_panel.set_turn(turn_data, choices)
	audio_controller.play_turn_audio(String(turn_data.get("audio", "")))


func _on_conversation_finished(_npc_id: String) -> void:
	var state: GameStateModel = _game_state()
	if state == null:
		return

	_refresh_village()

	var result: String = state.get_result()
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
	day_result_screen.set_message("Day %d が終了しました。" % finished_day)
	_awaiting_day_result = true


func _on_next_day_requested() -> void:
	var state: GameStateModel = _game_state()
	if state == null:
		return

	_refresh_village()
	var result: String = state.get_result()
	if result == "cleared":
		_show_result(true)
		return
	if result == "failed":
		_show_result(false)
		return

	_show_screen("village")


func _on_playback_unavailable(reason: String) -> void:
	conversation_panel.set_audio_status("音声: %s" % reason)


func _on_playback_finished() -> void:
	if conversation_panel.visible:
		conversation_panel.set_audio_status("音声: 再生完了")


func _on_fallback_used(reason: String) -> void:
	conversation_panel.set_audio_status("会話フォールバック: %s" % reason)


func _on_save_requested() -> void:
	var save_service: SaveServiceNode = _save_service()
	var state: GameStateModel = _game_state()
	if save_service == null or state == null:
		village_screen.set_notice("セーブに失敗しました。")
		return

	var ok: bool = save_service.save_snapshot(state.snapshot())
	if ok:
		village_screen.set_notice("セーブしました。")
	else:
		village_screen.set_notice("セーブに失敗しました。")


func _on_game_cleared() -> void:
	_show_result(true)


func _on_game_failed() -> void:
	_show_result(false)


func _show_result(cleared: bool) -> void:
	if cleared:
		result_screen.set_result_message("クリア！ 村の雰囲気がよくなりました。")
	else:
		result_screen.set_result_message("ゲームオーバー。目標を達成できませんでした。")
	_show_screen("result")
