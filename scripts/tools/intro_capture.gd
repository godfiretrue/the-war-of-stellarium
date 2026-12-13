extends SceneTree
## Captures three real windowed frames of the studio intro for the docs.
##
##   godot --path . --resolution 1152x648 --script res://scripts/tools/intro_capture.gd
##
## It loads the intro scene itself (a --script run has no main scene) and saves
## the reveal, flare and final-logo moments into docs/ui/.

const INTRO_SCENE := "res://scenes/ui/studio_intro.tscn"
const OUT_DIR := "res://docs/ui/"

var _intro: Node
var _requested := false
var _captured := 0


func _initialize() -> void:
	process_frame.connect(_tick)


func _tick() -> void:
	if _intro == null:
		if not _requested:
			_requested = true
			change_scene_to_file(INTRO_SCENE)
		var scene := current_scene
		if scene != null and scene.scene_file_path == INTRO_SCENE:
			_intro = scene
		return
	if not is_instance_valid(_intro):
		quit(1)
		return

	var t := float(_intro.get("_elapsed"))
	if _captured == 0 and t >= 1.0:
		_capture("intro_0.png")
	elif _captured == 1 and t >= 2.1:
		_capture("intro_1.png")
	elif _captured == 2 and t >= 3.3:
		_capture("intro_2.png")
		quit(0)


func _capture(file_name: String) -> void:
	_captured += 1
	var dir := DirAccess.open(OUT_DIR)
	if dir == null:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var image := get_root().get_texture().get_image()
	if image == null or image.is_empty():
		printerr("[intro_capture] no framebuffer image for %s" % file_name)
		quit(1)
		return
	var path := ProjectSettings.globalize_path(OUT_DIR + file_name)
	if image.save_png(path) != OK:
		printerr("[intro_capture] could not save %s" % path)
		quit(1)
		return
	print("[intro_capture] saved %s (%dx%d)" % [file_name, image.get_width(), image.get_height()])
