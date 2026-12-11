extends SceneTree
## Headless check for readable battles: map feedback and the expanded report.
##
## Drives the real main menu into a campaign, emits a representative battle
## result through the real GameState signal, and verifies the short map effect,
## the animation-setting gate and the extra report lines.
##
##   godot --headless --path . --script res://scripts/tools/battle_fx_check.gd

const TIMEOUT_MS := 20000
const EFFECT_SCRIPT := "res://scripts/map/battle_effect.gd"

var _settings: GameSettings
var _was_animated := true


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	get_root().size = Vector2i(1152, 648)
	await process_frame
	if change_scene_to_file("res://scenes/ui/main_menu.tscn") != OK:
		_fail("cannot load main menu")
		return
	await process_frame
	var menu := current_scene
	if menu == null or not menu.has_method("_on_new_game"):
		_fail("main menu did not load")
		return
	menu._on_new_game()

	var deadline := Time.get_ticks_msec() + TIMEOUT_MS
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with("map.tscn"):
			break
	for _i in 5:
		await process_frame

	var game := get_root().get_node_or_null("Game") as GameState
	var map_view := current_scene as MapView
	var hud := current_scene.get_node_or_null("HUD") as GameHUD
	_settings = get_root().get_node_or_null("Settings") as GameSettings
	if game == null or map_view == null or hud == null or _settings == null:
		_fail("campaign autoloads or views missing: game=%s map=%s hud=%s settings=%s (scene=%s)" % [
			game != null, map_view != null, hud != null, _settings != null,
			current_scene.scene_file_path,
		])
		return
	if not _settings.menu_animations_enabled():
		_fail("headless settings unexpectedly disable animations")
		return

	var capital := game.map_state.capital_of(Balance.PLAYER_FACTION)
	if capital == null:
		_fail("player capital missing")
		return
	var result := {
		"province_id": capital.id,
		"province_name": capital.display_name,
		"to_name": capital.display_name,
		"terrain": capital.terrain,
		"is_fortress": capital.is_fortress,
		"attacker_faction": Balance.Faction.ELVES,
		"defender_faction": Balance.PLAYER_FACTION,
		"attacker_power": 20.0,
		"defender_power": 30.0,
		"attacker_losses": 3,
		"defender_losses": 4,
		"home_guard_losses": 2,
		"defender_home_guard": 0,
		"ambush": true,
		"captured": false,
		"swap": false,
	}

	var report: String = hud._battle_text(result)
	if not report.contains(Loc.t("battle_defence_terrain", [Loc.terrain_name(capital.terrain)])):
		_fail("report has no terrain reason")
		return
	if not report.contains(Loc.t("battle_defence_ambush")):
		_fail("report has no ambush reason")
		return
	if not report.contains(Loc.t("battle_militia", [2, 2])):
		_fail("report has no militia line")
		return
	if capital.is_fortress and not report.contains(Loc.t("battle_defence_fortress")):
		_fail("report has no fortress reason")
		return

	game.battle_resolved.emit(result)
	await process_frame
	if _effect_count(map_view) != 1:
		_fail("battle did not create one map effect")
		return
	# The effect must clean itself up; otherwise battles pile up on the map.
	# Wall-clock wait: headless frames can be much faster than 60 fps.
	var cleanup_deadline := Time.get_ticks_msec() + 2000
	while Time.get_ticks_msec() < cleanup_deadline:
		await process_frame
		if _effect_count(map_view) == 0:
			break
	if _effect_count(map_view) != 0:
		_fail("battle effect did not free itself")
		return

	# Do not persist this toggle: the settings file belongs to the player.
	_was_animated = _settings.menu_animations
	_settings.menu_animations = false
	game.battle_resolved.emit(result)
	await process_frame
	_settings.menu_animations = _was_animated
	if _effect_count(map_view) != 0:
		_fail("battle effect ignored the animation setting")
		return

	print("[battle-fx] OK: map flash frees itself, respects setting, report explains defence")
	quit(0)


func _effect_count(map_view: Node) -> int:
	var count := 0
	for child in map_view.get_children():
		var script: Script = child.get_script()
		if script != null and script.resource_path == EFFECT_SCRIPT:
			count += 1
	return count


func _fail(message: String) -> void:
	_settings.menu_animations = _was_animated
	printerr("[battle-fx] FAIL: %s" % message)
	quit(1)
