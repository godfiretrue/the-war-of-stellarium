extends SceneTree
## Headless check for the Warp Studio splash.
##
## Run from the project folder:
##   godot --headless --path . --script res://scripts/tools/intro_check.gd
##
## Verifies the four behavioural contracts: a skip reaches the menu, the
## settings toggle hands straight over, the reduced-animation path finishes,
## and returning from a campaign still targets the main menu directly. The
## player's settings.cfg is backed up and restored byte-for-byte.

const SETTINGS_PATH := "user://settings.cfg"
const INTRO_SCENE := "res://scenes/ui/studio_intro.tscn"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const ARMS_JSON := "res://assets/branding/warp_studio_arms.json"
const ARM_IDS := "res://assets/branding/warp_studio_arm_ids.png"
const TIMING_MASK := "res://assets/branding/warp_studio_reveal_timing.png"

var _backup: PackedByteArray
var _had_backup := false


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	_had_backup = FileAccess.file_exists(SETTINGS_PATH)
	if _had_backup:
		_backup = FileAccess.get_file_as_bytes(SETTINGS_PATH)

	await process_frame
	var settings := get_root().get_node_or_null("Settings") as GameSettings
	if settings == null:
		_fail("Settings autoload missing")
		return

	# The splash is wired as the launch scene, but nothing else may gain it.
	var project := FileAccess.get_file_as_string("res://project.godot")
	if not project.contains("run/main_scene=\"%s\"" % INTRO_SCENE):
		_fail("studio intro is not the launch scene")
		return
	var hud_source := FileAccess.get_file_as_string("res://scripts/ui/hud.gd")
	if not hud_source.contains("change_scene_to_file(\"%s\")" % MENU_SCENE):
		_fail("campaign return no longer targets the main menu directly")
		return

	await _check_toggle_off(settings)
	await _check_arm_geometry(settings)
	await _check_skip(settings)
	await _check_input_types(settings)
	await _check_reduced(settings)
	await _check_campaign_return()

	_restore()
	print("[intro] OK: toggle off, arm geometry, skip, input types, reduced path and campaign return")
	quit(0)


func _check_toggle_off(settings: GameSettings) -> void:
	settings.set_show_studio_intro(false)
	settings.set_menu_animations(true)
	settings.set_quality(settings.QUALITY_HIGH)
	change_scene_to_file(INTRO_SCENE)
	# The deferred hand-over can land before the intro is observed at all, so
	# accept either scene as long as the intro never actually animates.
	var intro := await _wait_any_scene(2.0)
	if intro == null:
		_fail("toggle off did not load any scene")
		return
	if intro.scene_file_path.ends_with("studio_intro.tscn"):
		if not bool(intro.get("_finished")):
			_fail("toggle off did not hand straight over to the menu")
			return
	elif not intro.scene_file_path.ends_with("main_menu.tscn"):
		_fail("toggle off reached the wrong scene: %s" % intro.scene_file_path)
		return
	if not await _wait_scene("main_menu.tscn", 2.0):
		_fail("toggle off did not reach the main menu")
		return
	if not settings.show_studio_intro:
		settings.set_show_studio_intro(true)
	await process_frame


func _check_arm_geometry(settings: GameSettings) -> void:
	# The reveal must come from the supplied arm data, not a generic circle.
	settings.set_show_studio_intro(true)
	settings.set_menu_animations(true)
	settings.set_quality(settings.QUALITY_HIGH)
	for path in [ARMS_JSON, ARM_IDS, TIMING_MASK]:
		if not FileAccess.file_exists(path):
			_fail("missing arm reveal asset: %s" % path)
			return

	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARMS_JSON))
	if not data is Dictionary or not data.has("arms"):
		_fail("arm metadata is invalid")
		return
	var arms: Array = data["arms"]
	if arms.size() != 13:
		_fail("expected 13 arms in the metadata")
		return

	var timing := Image.load_from_file(ProjectSettings.globalize_path(TIMING_MASK))
	if timing == null:
		_fail("could not read the reveal timing mask")
		return
	var lo := 1.0
	var hi := 0.0
	for y in range(0, timing.get_height(), 8):
		for x in range(0, timing.get_width(), 8):
			var value := timing.get_pixel(x, y).r
			lo = minf(lo, value)
			hi = maxf(hi, value)
	if hi - lo < 0.5:
		_fail("reveal timing mask has no staggered arms")
		return

	var intro: Node = load(INTRO_SCENE).instantiate()
	get_root().add_child(intro)
	await process_frame
	var mark := intro.get_node_or_null("%Mark") as TextureRect
	if mark == null or mark.material is not ShaderMaterial:
		_fail("arm geometry: mark shader is missing")
		intro.queue_free()
		return
	var material := mark.material as ShaderMaterial
	if material.get_shader_parameter("timing_mask") == null:
		_fail("reveal shader does not use the timing mask")
		intro.queue_free()
		return
	intro.queue_free()
	await process_frame


func _check_skip(settings: GameSettings) -> void:
	settings.set_show_studio_intro(true)
	settings.set_menu_animations(true)
	settings.set_quality(settings.QUALITY_HIGH)
	change_scene_to_file(INTRO_SCENE)
	if not await _wait_scene("studio_intro.tscn", 2.0):
		_fail("skip: intro scene did not load")
		return
	var intro := current_scene

	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	intro.call("_input", key)
	if not bool(intro.get("_skipping")):
		_fail("a key press did not start the skip")
		return

	# Advance the short skip fade deterministically rather than waiting on frames.
	intro.call("_process", 0.2)
	if not await _wait_scene("main_menu.tscn", 2.0):
		_fail("skip did not reach the main menu")
		return


func _check_input_types(settings: GameSettings) -> void:
	settings.set_show_studio_intro(true)
	var events: Array[InputEvent] = []
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	events.append(key)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	events.append(mouse)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	events.append(pad)

	for event in events:
		var intro: Node = load(INTRO_SCENE).instantiate()
		get_root().add_child(intro)
		await process_frame
		intro.call("_input", event)
		if not bool(intro.get("_skipping")):
			_fail("skip input type %s was ignored" % event.get_class())
			return
		intro.queue_free()
		await process_frame


func _check_reduced(settings: GameSettings) -> void:
	settings.set_show_studio_intro(true)
	settings.set_menu_animations(false)
	change_scene_to_file(INTRO_SCENE)
	if not await _wait_scene("studio_intro.tscn", 2.0):
		_fail("reduced path: intro scene did not load")
		return
	var intro := current_scene
	if not bool(intro.get("_reduced")):
		_fail("reduced animation setting was not detected")
		return

	var mark: TextureRect = intro.get_node_or_null("%Mark")
	if mark == null or mark.material is not ShaderMaterial:
		_fail("reduced path: mark shader is missing")
		return
	var material := mark.material as ShaderMaterial
	if not is_equal_approx(float(material.get_shader_parameter("reveal")), 1.0):
		_fail("reduced path: reveal was animated")
		return

	var ticks := 0
	while not bool(intro.get("_finished")) and ticks < 60:
		intro.call("_process", 0.1)
		ticks += 1
	if not bool(intro.get("_finished")):
		_fail("reduced path never finished")
		return
	if not await _wait_scene("main_menu.tscn", 2.0):
		_fail("reduced path did not reach the main menu")
		return
	settings.set_menu_animations(true)


func _check_campaign_return() -> void:
	change_scene_to_file(MENU_SCENE)
	await process_frame
	await process_frame
	var menu := current_scene
	if menu == null or not menu.scene_file_path.ends_with("main_menu.tscn"):
		_fail("campaign return did not reach the main menu")
		return
	if menu.has_node("StudioIntro") or menu.find_child("StudioIntro", true, false) != null:
		_fail("studio intro reappeared on the menu")
		return
	if menu.get_node_or_null("%NewGame") == null:
		_fail("main menu came back without its New Game button")
		return


func _wait_any_scene(timeout_seconds: float) -> Node:
	var deadline := Time.get_ticks_msec() + int(timeout_seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if current_scene != null:
			var path := current_scene.scene_file_path
			if path.ends_with("studio_intro.tscn") or path.ends_with("main_menu.tscn"):
				return current_scene
	return current_scene


func _wait_scene(suffix: String, timeout_seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout_seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with(suffix):
			return true
	return current_scene != null and current_scene.scene_file_path.ends_with(suffix)


func _restore() -> void:
	if _had_backup:
		var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
		if file != null:
			file.store_buffer(_backup)
			file.close()


func _fail(message: String) -> void:
	_restore()
	printerr("[intro] FAIL: %s" % message)
	quit(1)
