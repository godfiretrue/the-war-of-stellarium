class_name SoundManager
extends Node
## Tiny SFX player for UI actions and turn events.
##
## Owns no game state: it reacts to GameState / TurnManager signals and reads
## volume and mute from the Settings autoload. All clips are generated locally
## by scripts/tools/generate_sfx.py, so there are no downloads or licences.

const BUS_NAME := "SFX"
const POOL_SIZE := 8
const CLIPS := {
	"click": preload("res://assets/audio/ui_click.wav"),
	"queue": preload("res://assets/audio/queue_order.wav"),
	"recruit": preload("res://assets/audio/recruit.wav"),
	"end_turn": preload("res://assets/audio/end_turn.wav"),
	"battle": preload("res://assets/audio/battle.wav"),
	"capture": preload("res://assets/audio/capture.wav"),
	"victory": preload("res://assets/audio/victory.wav"),
	"defeat": preload("res://assets/audio/defeat.wav"),
	"intro_swell": preload("res://assets/audio/intro_swell.wav"),
	"intro_chime": preload("res://assets/audio/intro_chime.wav"),
	"intro_tail": preload("res://assets/audio/intro_tail.wav"),
	"intro_short": preload("res://assets/audio/intro_short.wav"),
}

var _settings: GameSettings
var _bus := AudioServer.get_bus_index("Master")
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	# Autoload order is not a safe place to grab other singletons; defer one
	# frame so Game and TurnManager have finished _ready() too.
	call_deferred("_wire")


func _wire() -> void:
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	if bus_index == -1:
		AudioServer.add_bus()
		bus_index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, BUS_NAME)
		AudioServer.set_bus_send(bus_index, "Master")
	_bus = bus_index

	for _i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = BUS_NAME
		add_child(player)
		_players.append(player)

	_settings = get_node_or_null("/root/Settings") as GameSettings
	if _settings != null:
		_settings.changed.connect(_apply_settings)
		_apply_settings()

	var game := get_node_or_null("/root/Game") as GameState
	if game != null:
		game.battle_resolved.connect(_on_battle)
	var turns := get_node_or_null("/root/TurnManager") as TurnManager
	if turns != null:
		turns.game_finished.connect(_on_game_finished)


func _apply_settings() -> void:
	if _settings == null:
		return
	var volume := clampf(_settings.sfx_volume, 0.0, 1.0)
	var db := -60.0 if volume <= 0.001 else linear_to_db(volume)
	AudioServer.set_bus_volume_db(_bus, db)
	AudioServer.set_bus_mute(_bus, _settings.sfx_muted or volume <= 0.001)


## Plays one generated cue. Unknown names are ignored, so call sites never
## need to guard the dictionary themselves.
func play(name: String) -> void:
	if not CLIPS.has(name) or _players.is_empty():
		return
	if _settings != null and (_settings.sfx_muted or _settings.sfx_volume <= 0.001):
		return
	for player in _players:
		if not player.playing:
			player.stream = CLIPS[name]
			player.play()
			return
	# All players busy: reuse the first one rather than dropping UI feedback.
	_players[0].stream = CLIPS[name]
	_players[0].play()


## Stops every pooled cue. Used when the studio intro is skipped so its swell
## does not keep playing over the main menu.
func stop() -> void:
	for player in _players:
		player.stop()


func _on_battle(result: Dictionary) -> void:
	play("battle")
	if bool(result.get("captured", false)):
		# Let the impact land before the capture sting. The timer is owned by
		# the tree, so quitting a headless check early is harmless.
		get_tree().create_timer(0.18).timeout.connect(func() -> void: play("capture"))


func _on_game_finished(winner: int) -> void:
	play("victory" if winner == Balance.PLAYER_FACTION else "defeat")
