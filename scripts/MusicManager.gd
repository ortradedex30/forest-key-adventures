extends Node

const CALM_MUSIC_PATH := "res://audio/calm_theme.wav"
const CHASE_MUSIC_PATH := "res://audio/chase_theme.wav"
const DEATH_SFX_PATH := "res://audio/death_sfx.wav"
const TRIUMPH_SFX_PATH := "res://audio/triumph_sfx.wav"

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer

var _calm_stream: AudioStream
var _chase_stream: AudioStream
var _death_stream: AudioStream
var _triumph_stream: AudioStream

var _is_chase_music: bool = false


func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)
	_music_player.autoplay = false

	_sfx_player = AudioStreamPlayer.new()
	add_child(_sfx_player)

	_calm_stream = load(CALM_MUSIC_PATH)
	_chase_stream = load(CHASE_MUSIC_PATH)
	_death_stream = load(DEATH_SFX_PATH)
	_triumph_stream = load(TRIUMPH_SFX_PATH)

	# Start calm music on first boot
	reset_to_calm(true)


func _play_calm_internal(force_restart: bool = false) -> void:
	if not _calm_stream:
		return

	# Force restart means start from the beginning
	if force_restart:
		_music_player.stop()

	_music_player.stream = _calm_stream

	# If already playing and not forcing, do nothing
	if not force_restart and _music_player.playing:
		return

	_music_player.play()


func _play_chase_internal(force_restart: bool = false) -> void:
	if not _chase_stream:
		return

	if force_restart:
		_music_player.stop()

	_music_player.stream = _chase_stream

	if not force_restart and _music_player.playing:
		return

	_music_player.play()


func enemy_started_chasing() -> void:
	if not _is_chase_music:
		_is_chase_music = true
		_play_chase_internal(false)


func enemy_stopped_chasing() -> void:
	# Optional: if you want music to return to calm when chase stops:
	# reset_to_calm(false)
	pass


func play_death() -> void:
	if _death_stream:
		_sfx_player.stream = _death_stream
		_sfx_player.play()


func play_triumph() -> void:
	if _triumph_stream:
		_sfx_player.stream = _triumph_stream
		_sfx_player.play()


# ✅ Now accepts an optional force_restart parameter
func reset_to_calm(force_restart: bool = false) -> void:
	_is_chase_music = false
	_play_calm_internal(force_restart)
