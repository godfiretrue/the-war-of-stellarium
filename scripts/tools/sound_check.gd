extends SceneTree
## Headless check for the generated SFX and their persisted settings.
##
## Verifies all twelve local clips load (UI/battle plus the four studio-intro
## cues), the SFX bus follows Settings, the settings panel exposes volume + mute,
## and changes are written to settings.cfg.
## The player's real settings file is backed up and restored byte-for-byte.
##
##   godot --headless --path . --script res://scripts/tools/sound_check.gd

const SETTINGS_PATH := "user://settings.cfg"
const CUES: Array[String] = [
	"ui_click", "queue_order", "recruit", "end_turn",
	"battle", "capture", "victory", "defeat",
	"intro_swell", "intro_chime", "intro_tail", "intro_short",
]

var _backup: PackedByteArray
var _had_backup := false


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	_had_backup = FileAccess.file_exists(SETTINGS_PATH)
	if _had_backup:
		_backup = FileAccess.get_file_as_bytes(SETTINGS_PATH)

	await process_frame
	await process_frame
	var settings := get_root().get_node_or_null("Settings") as GameSettings
	var sound := get_root().get_node_or_null("Sound") as SoundManager
	if settings == null or sound == null:
		_fail("Settings or Sound autoload missing")
		return

	var bus := AudioServer.get_bus_index("SFX")
	if bus < 0:
		_fail("SFX bus was not created")
		return
	if AudioServer.get_bus_name(bus) != "SFX":
		_fail("SFX bus has the wrong name")
		return

	sound.play("click")
	await process_frame
	if _playing_count(sound) == 0:
		_fail("play() did not start a cue")
		return

	for cue in CUES:
		var stream: AudioStream = load("res://assets/audio/%s.wav" % cue)
		if stream == null or stream.get_length() <= 0.0:
			_fail("missing or empty clip: %s" % cue)
			return

	var panel: SettingsPanel = load("res://scenes/ui/settings_panel.tscn").instantiate()
	get_root().add_child(panel)
	await process_frame
	var slider := panel.get_node_or_null("Center/Panel/Column/SoundRow/VolumeSlider") as HSlider
	var mute := panel.get_node_or_null("Center/Panel/Column/SoundRow/MuteCheck") as CheckButton
	if slider == null or mute == null:
		_fail("settings panel has no volume slider or mute toggle")
		return
	if not is_equal_approx(slider.max_value, 1.0) or slider.min_value != 0.0:
		_fail("volume slider is not 0..1")
		return

	settings.set_sfx_volume(0.35)
	settings.set_sfx_muted(true)
	await process_frame
	if not is_equal_approx(slider.value, 0.35) or not mute.is_pressed():
		_fail("panel did not follow saved sound settings")
		return
	if not AudioServer.is_bus_mute(bus):
		_fail("mute setting did not reach the SFX bus")
		return
	for player in sound.get_children():
		if player is AudioStreamPlayer:
			player.stop()
	sound.play("click")
	await process_frame
	if _playing_count(sound) != 0:
		_fail("muted play() still started a cue")
		return

	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		_fail("settings file was not written")
		return
	if not is_equal_approx(float(config.get_value("audio", "volume", -1.0)), 0.35):
		_fail("volume was not persisted under [audio]")
		return
	if not bool(config.get_value("audio", "muted", false)):
		_fail("mute was not persisted under [audio]")
		return

	settings.set_sfx_muted(false)
	settings.set_sfx_volume(0.8)
	await process_frame
	if AudioServer.is_bus_mute(bus):
		_fail("unmuting did not reach the SFX bus")
		return

	_restore()
	print("[sound] OK: %d local clips, SFX bus, panel controls and persisted volume/mute" % CUES.size())
	quit(0)


func _playing_count(sound: Node) -> int:
	var count := 0
	for player in sound.get_children():
		if player is AudioStreamPlayer and player.playing:
			count += 1
	return count


func _restore() -> void:
	if _had_backup:
		var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
		if file != null:
			file.store_buffer(_backup)
			file.close()


func _fail(message: String) -> void:
	_restore()
	printerr("[sound] FAIL: %s" % message)
	quit(1)
