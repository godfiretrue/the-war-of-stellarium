extends SceneTree
## Headless check for the two places where GameState builds a throwaway
## province for CombatResolver. Both must behave like the real ground:
## cities/fortresses defend, wildlands do not, and a field battle costs lives.
## The forecast shown to the player must also describe the same inputs as the
## resolved battle (apart from the random factor).
##
##   godot --headless --path . --script res://scripts/tools/combat_check.gd


const SEED := 42042

var _failed := false


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var game := root.get_node_or_null("Game") as GameState
	if game == null:
		game = GameState.new()
		game.name = "Game"
		root.add_child(game)
	game.quiet = true

	_check_siege(game)
	_check_field_battle(game)
	if _failed:
		quit(1)
		return
	print("[combat] OK: defended city held, field battle cost lives, forecast matched")
	quit(0)


## A weak attack on a defended city must fail and must cost the attacker
## troops. The forecast on the same pre-battle inputs must bracket the result.
func _check_siege(game: GameState) -> void:
	var pair := _adjacent_pair(MapFactory.create_default_map(SEED, 1.0))
	var state := pair["state"] as MapState
	var from_id := String(pair["from"])
	var to_id := String(pair["to"])
	var origin := state.get_province(from_id)
	var target := state.get_province(to_id)
	if origin == null or target == null:
		_fail("could not find two adjacent provinces")
		return

	_clear_garrisons(state)
	origin.owner_faction = Balance.Faction.HUMANS
	origin.is_city = true
	origin.is_fortress = false
	origin.terrain = Balance.Terrain.PLAINS
	origin.garrison = {"human_swordsmen": 4}
	target.owner_faction = Balance.Faction.ELVES
	target.is_city = true
	target.is_capital = false
	target.is_fortress = false
	target.is_impassable = false
	target.terrain = Balance.Terrain.PLAINS
	target.garrison = {"elf_riflemen": 6}
	target.home_guard = 2
	target.ambush = false

	var attack_units := {"human_swordsmen": 4}
	# predict() is given the live board exactly as the HUD sees it. The real
	# battle uses a snapshot copy, so a duplicate must give the same formula.
	var forecast_target := target.duplicate(true) as ProvinceData
	var prediction := CombatResolver.predict(attack_units, forecast_target, Balance.Faction.HUMANS)
	if bool(prediction["undefended"]):
		_fail("defended city was forecast as undefended")
		return

	game.start_new_game_from_map(state)
	var queued := game.queue_move(Balance.Faction.HUMANS, from_id, to_id, attack_units)
	if not bool(queued["ok"]):
		_fail("queue_move failed: %s" % String(queued.get("error", queued)))
		return
	var summary := game.resolve_turn(1)
	var battle := _find_battle(summary, to_id)
	if battle.is_empty():
		_fail("no battle was resolved for the defended city")
		return
	if int(target.owner_faction) != Balance.Faction.ELVES:
		_fail("weak attack captured a defended city")
		return
	if int(battle["attacker_losses"]) <= 0:
		_fail("attacker took no losses in a defended battle")
		return
	if int(battle["defender_losses"]) <= 0:
		_fail("defender took no losses in a defended battle")
		return
	if not _matches_forecast(prediction, battle):
		_fail("battle result is outside the forecast band")
		return
	print("[combat] siege: attack %.1f vs defence %.1f, losses %d/%d, held" % [
		float(battle["attacker_power"]), float(battle["defender_power"]),
		int(battle["attacker_losses"]), int(battle["defender_losses"]),
	])


## Two armies swapping provinces meet in the field. Even on plains, with no
## militia and no city, both sides must suffer losses; an empty defender stack
## means the dummy province was still counted as a wildland.
func _check_field_battle(game: GameState) -> void:
	var pair := _adjacent_pair(MapFactory.create_default_map(SEED + 1, 1.0))
	var state := pair["state"] as MapState
	var from_id := String(pair["from"])
	var to_id := String(pair["to"])
	var origin := state.get_province(from_id)
	var target := state.get_province(to_id)
	if origin == null or target == null:
		_fail("could not find two adjacent provinces for a swap")
		return

	_clear_garrisons(state)
	origin.owner_faction = Balance.Faction.HUMANS
	origin.is_city = true
	origin.is_fortress = false
	origin.terrain = Balance.Terrain.PLAINS
	origin.garrison = {"human_swordsmen": 6}
	target.owner_faction = Balance.Faction.ELVES
	target.is_city = true
	target.is_fortress = false
	target.terrain = Balance.Terrain.PLAINS
	target.garrison = {"elf_riflemen": 6}

	game.start_new_game_from_map(state)
	var first := game.queue_move(Balance.Faction.HUMANS, from_id, to_id, {"human_swordsmen": 6})
	var second := game.queue_move(Balance.Faction.ELVES, to_id, from_id, {"elf_riflemen": 6})
	if not bool(first["ok"]) or not bool(second["ok"]):
		_fail("queue_move failed for the swap")
		return
	var summary := game.resolve_turn(2)
	var battle := _find_battle(summary, from_id)
	if battle.is_empty():
		battle = _find_battle(summary, to_id)
	if battle.is_empty():
		_fail("no field battle was resolved for the swap")
		return
	if not bool(battle.get("field", false)):
		_fail("swap battle was not flagged as a field battle")
		return
	if int(battle["attacker_losses"]) <= 0 or int(battle["defender_losses"]) <= 0:
		_fail("field battle had no losses: attacker %d, defender %d" % [
			int(battle["attacker_losses"]), int(battle["defender_losses"]),
		])
		return
	# Casualties are clamped to the troops actually fielded; a strong attacker
	# can wipe the whole garrison, but can never report phantom losses.
	if int(battle["defender_losses"]) > 6:
		_fail("field battle reported more losses than the six defenders fielded")
		return
	print("[combat] field: losses %d/%d, survivors %d/%d" % [
		int(battle["attacker_losses"]), int(battle["defender_losses"]),
		CombatResolver.troop_count(Dictionary(battle["attacker_survivors"])),
		CombatResolver.troop_count(Dictionary(battle["defender_survivors"])),
	])


## Powers and losses must fall inside the same best/worst band the HUD shows.
## resolve() draws any factor between COMBAT_RANDOM_MIN and MAX, so compare
## against ordered intervals instead of requiring an exact match.
func _matches_forecast(prediction: Dictionary, battle: Dictionary) -> bool:
	var expected := Dictionary(prediction["expected"])
	var best := Dictionary(prediction["best"])
	var worst := Dictionary(prediction["worst"])
	var attack_low := mini(float(best["attacker_power"]), float(worst["attacker_power"]))
	var attack_high := maxi(float(best["attacker_power"]), float(worst["attacker_power"]))
	var defence_low := mini(float(best["defender_power"]), float(worst["defender_power"]))
	var defence_high := maxi(float(best["defender_power"]), float(worst["defender_power"]))
	var own_loss_low := mini(int(best["attacker_losses"]), int(worst["attacker_losses"]))
	var own_loss_high := maxi(int(best["attacker_losses"]), int(worst["attacker_losses"]))
	var enemy_loss_low := mini(int(best["defender_losses"]), int(worst["defender_losses"]))
	var enemy_loss_high := maxi(int(best["defender_losses"]), int(worst["defender_losses"]))

	var actual_attack := float(battle["attacker_power"])
	var actual_defence := float(battle["defender_power"])
	var actual_own := int(battle["attacker_losses"])
	var actual_enemy := int(battle["defender_losses"])
	# Captured is random too; it may differ from the expected point. Losses and
	# power must not.
	if actual_attack < attack_low - 0.001 or actual_attack > attack_high + 0.001:
		return false
	if actual_defence < defence_low - 0.001 or actual_defence > defence_high + 0.001:
		return false
	if actual_own < own_loss_low or actual_own > own_loss_high:
		return false
	if actual_enemy < enemy_loss_low or actual_enemy > enemy_loss_high:
		return false
	# When both random corners agree on the outcome, the real roll must too.
	if bool(best["captured"]) == bool(worst["captured"]) \
			and bool(battle["captured"]) != bool(best["captured"]):
		return false
	return true


func _clear_garrisons(state: MapState) -> void:
	for province in state.provinces:
		province.garrison.clear()
		province.home_guard = 0
		province.ambush = false
		province.unrest_turns = 0


func _adjacent_pair(state: MapState) -> Dictionary:
	for province in state.provinces:
		for neighbor_id: String in province.neighbors:
			if String(province.id) < neighbor_id and state.get_province(neighbor_id) != null:
				return {"state": state, "from": province.id, "to": neighbor_id}
	_fail("map has no adjacent province pair")
	return {}


func _find_battle(summary: Dictionary, province_id: String) -> Dictionary:
	for variant in summary.get("battles", []):
		var battle: Dictionary = variant
		if String(battle.get("province_id", "")) == province_id \
				or String(battle.get("to_id", "")) == province_id:
			return battle
	return {}


func _fail(message: String) -> void:
	_failed = true
	printerr("[combat] FAIL: %s" % message)
