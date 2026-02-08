class_name AudioController
extends Node

signal playback_finished
signal playback_unavailable(reason: String)

const GameLog := preload("res://scripts/game_logger.gd")

@onready var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()


func _ready() -> void:
	add_child(player)
	player.finished.connect(_on_player_finished)


func play_turn_audio(audio_path: String) -> void:
	if audio_path.strip_edges() == "":
		GameLog.warn(GameLog.CAT_AUDIO, "audio missing on turn")
		emit_signal("playback_unavailable", "音声データなし")
		emit_signal("playback_finished")
		return

	if not ResourceLoader.exists(audio_path):
		GameLog.warn(GameLog.CAT_AUDIO, "audio file not found: %s" % audio_path)
		emit_signal("playback_unavailable", "音声ファイル欠損: %s" % audio_path)
		emit_signal("playback_finished")
		return

	var stream: AudioStream = load(audio_path) as AudioStream
	if stream == null:
		GameLog.warn(GameLog.CAT_AUDIO, "audio load failed: %s" % audio_path)
		emit_signal("playback_unavailable", "音声ロード失敗: %s" % audio_path)
		emit_signal("playback_finished")
		return

	GameLog.info(GameLog.CAT_AUDIO, "play audio: %s" % audio_path)
	player.stream = stream
	player.play()


func stop_audio() -> void:
	if player.playing:
		player.stop()


func _on_player_finished() -> void:
	emit_signal("playback_finished")
