extends SceneTree
## Headless integration check for the march forecast panel.
##
## Drives the real main menu into a campaign, opens march mode from the player's
## capital, hovers a neighbour and verifies the preview appears and clears.
##
##   godot --headless --path . --script res://scripts/tools/preview_hud_check.gd

const TIMEOUT_MS := 20000


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	# Headless defaults to a tiny window; force the 1152x648 layout we ship.
	get_root().size = Vector2i(1152, 648)
	await process_frame
	var error := change_scene_to_file("res://scenes/ui/main_menu.tscn")
	if error != OK:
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

	var hud := current_scene.get_node_or_null("HUD") as GameHUD
	var game := get_root().get_node_or_null("Game") as GameState
	if hud == null or game == null or game.map_state == null:
		_fail("campaign HUD is missing")
		return
	var fog_veil := current_scene.get_node_or_null("FogVeil") as ColorRect
	if fog_veil == null or fog_veil.material == null:
		_fail("fog veil is missing")
		return
	var fog_mask := (fog_veil.material as ShaderMaterial).get_shader_parameter("fog_mask") as Texture2D
	if fog_mask == null:
		_fail("fog veil has no intelligence mask")
		return

	var victory_chip := hud.get_node_or_null(
		"Root/TopBar/TopMargin/TopRow/VictoryChip") as Control
	var victory_value := hud.get_node_or_null(
		"Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryValue") as Label
	var victory_bar := hud.get_node_or_null(
		"Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryBar") as ProgressBar
	var turn_badge := hud.get_node_or_null(
		"Root/TopBar/TopMargin/TopRow/TurnBadge") as Control
	if victory_chip == null or victory_value == null or victory_bar == null or turn_badge == null:
		_fail("victory progress indicator is missing")
		return
	if victory_value.text.is_empty() or not victory_value.text.contains("%"):
		_fail("victory progress text is empty")
		return
	if victory_bar.value < 0.0 or victory_bar.value > 100.0:
		_fail("victory progress bar is out of range")
		return
	if not victory_chip.tooltip_text.contains("/"):
		_fail("victory tooltip is missing the streak")
		return
	var victory_info := hud.get_node_or_null(
		"Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryInfo") as Button
	if victory_info == null or victory_info.focus_mode != Control.FOCUS_ALL:
		_fail("victory tooltip is not keyboard/gamepad reachable")
		return
	if not victory_info.tooltip_text.contains("/"):
		_fail("victory tooltip is missing the city count")
		return
	if not victory_info.tooltip_text.contains("%"):
		_fail("victory tooltip is missing the percentage")
		return
	if victory_chip.get_global_rect().end.x > turn_badge.get_global_rect().position.x:
		_fail("victory chip overlaps the turn badge")
		return

	# Turn-1 hint: visible on the first planning turn, dismissed once and saved.
	var settings := get_root().get_node_or_null("Settings") as GameSettings
	var hint := hud.get_node_or_null("Root/FirstTurnHint") as PanelContainer
	var hint_text := hud.get_node_or_null("Root/FirstTurnHint/HintBox/HintText") as Label
	var hint_close := hud.get_node_or_null("Root/FirstTurnHint/HintBox/HintClose") as Button
	if settings == null or hint == null or hint_text == null or hint_close == null:
		_fail("first-turn hint is missing")
		return
	var hint_was_seen := settings.first_turn_hint_seen
	settings.first_turn_hint_seen = false
	hud._refresh()
	if not hint.visible or hint_text.text.is_empty() or hint_close.text.is_empty():
		_fail("first-turn hint is not shown on turn 1")
		return
	var dock := hud.get_node_or_null("Root/BottomPanel") as PanelContainer
	if dock == null or hint.position.y + hint.size.y > dock.position.y:
		_fail("first-turn hint overlaps the bottom dock")
		return
	if hint_text.get_line_count() > 1:
		_fail("first-turn hint wrapped to more than one line")
		return
	hint_close.pressed.emit()
	if hint.visible or not settings.first_turn_hint_seen:
		_fail("first-turn hint dismissal was not saved")
		return
	settings.first_turn_hint_seen = hint_was_seen
	settings.save_settings()

	# A wildland has no defence, so its forecast is the single "free capture"
	# line rather than a power band. Find any held province with a defended
	# neighbour: generated worlds give the capital none on some seeds.
	var origin_id := ""
	var target_id := ""
	for province in game.map_state.provinces:
		if province == null or not province.is_owned_by(Balance.PLAYER_FACTION):
			continue
		if not province.can_order_from(Balance.PLAYER_FACTION) or province.total_troops() <= 0:
			continue
		for neighbor_id: String in province.neighbors:
			var neighbor := game.map_state.get_province(neighbor_id)
			if neighbor != null:
				origin_id = province.id
				target_id = neighbor_id
				break
		if not target_id.is_empty():
			break
	if target_id.is_empty():
		_fail("player has no province with troops and a neighbour")
		return
	# Test fixture: guarantee a defended target so the power band is exercised
	# even on seeds where every neighbour is an empty wildland corridor.
	var target := game.map_state.get_province(target_id)
	target.is_city = true
	target.garrison["elf_riflemen"] = 2
	hud._select(origin_id)
	hud._on_march_pressed()
	if hud.march_origin_id != origin_id:
		_fail("march mode did not open")
		return
	hud._on_map_hover(target_id)
	if not hud._preview_card.visible:
		_fail("preview did not appear for a neighbour")
		return
	if hud._preview_title.text.is_empty() or hud._preview_note.text.is_empty():
		_fail("preview text is empty")
		return
	var rect := hud._preview_card.get_global_rect()
	if rect.position.x < 300.0 or rect.end.x > 852.0 or rect.end.y > 456.0:
		_fail("preview panel overlaps a HUD card or map controls: %s" % rect)
		return

	hud._march_count.value = 1
	if not hud._preview_card.visible or hud._preview_band.text.is_empty():
		_fail("changing troop count did not refresh the preview")
		return

	hud._on_map_hover("nonexistent")
	if hud._preview_card.visible:
		_fail("preview stayed visible for a non-neighbour")
		return

	hud._cancel_march()
	if hud._preview_card.visible or hud._march_panel.visible:
		_fail("cancelling march did not clear the preview")
		return

	for index in 2:
		var short_name: Label = hud._recruit_names[index]
		if short_name.text.is_empty() or short_name.text.length() > 8:
			_fail("recruit short name is missing or too long: %s" % short_name.text)
			return
		var gold_icon: UiIcon = hud._recruit_gold_icons[index]
		if gold_icon == null or gold_icon.kind != UiIcon.Kind.COIN:
			_fail("recruit gold icon is missing")
			return
		if hud._recruit_gold_costs[index].text.is_empty():
			_fail("recruit gold cost is missing")
			return
		var mp_icon: UiIcon = hud._recruit_mp_icons[index]
		if mp_icon == null or mp_icon.kind != UiIcon.Kind.MANPOWER:
			_fail("recruit manpower icon is missing")
			return

	print("[preview] OK: forecast shown, refreshed and cleared")
	quit(0)


func _fail(message: String) -> void:
	printerr("[preview] FAIL: %s" % message)
	quit(1)
