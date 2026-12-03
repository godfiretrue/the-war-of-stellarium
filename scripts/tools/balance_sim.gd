extends SceneTree
## Headless AI-vs-AI balance run for the simultaneous-turn model.
##
## Run from the project folder:
##   godot --headless --path . --script res://scripts/tools/balance_sim.gd
##
## Both sides use the real BotController planning code and the real
## GameState/TurnManager resolution path, so the numbers describe the shipped
## rules. Autosave is disabled so the player's save file is never touched.

const GAMES := 60
const BASE_SEED := 41000
## Tough, near-parity wars are allowed to run for hundreds of turns; the cap
## only exists to catch a genuinely frozen match.
const MAX_TURNS := 800
## Balance is measured on the shipping world size.
const WORLD_SCALE := 2.0

var game: GameState
var turn_manager: Node
var humans: BotController
var elves: BotController

var _turns: Array[int] = []
var _wins := {
	Balance.Faction.HUMANS: 0,
	Balance.Faction.ELVES: 0,
	Balance.Faction.NEUTRAL: 0,
}
var _unfinished := 0
var _queue_failures := 0
var _errors: PackedStringArray = PackedStringArray()
var games_played: int = GAMES


func _initialize() -> void:
	# SceneTree._initialize runs before the root is active, so autoloads cannot
	# be resolved yet. Start one frame later, when the tree is live.
	process_frame.connect(_run_all, CONNECT_ONE_SHOT)


func _run_all() -> void:
	# Optional quick probe: pass a game count after `--` to override the default
	# 60-seed gate, e.g. `godot ... --script res://scripts/tools/balance_sim.gd -- 20`.
	var games := GAMES
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var requested := int(args[0])
		if requested > 0:
			games = requested
	games_played = games

	game = root.get_node_or_null("Game") as GameState
	if game == null:
		game = GameState.new()
		game.name = "Game"
		root.add_child(game)

	turn_manager = root.get_node_or_null("TurnManager")
	if turn_manager == null:
		turn_manager = load("res://scripts/core/turn_manager.gd").new()
		turn_manager.name = "TurnManager"
		root.add_child(turn_manager)

	humans = _make_bot(Balance.Faction.HUMANS)
	elves = _make_bot(Balance.Faction.ELVES)

	game.quiet = true
	turn_manager.autosave = false

	print("[sim] %d games at %.1fx, seeds %d..%d, max %d turns" % [
		games, WORLD_SCALE, BASE_SEED, BASE_SEED + games - 1, MAX_TURNS,
	])

	for index in games:
		_run_game(BASE_SEED + index)

	_report()
	if not _errors.is_empty():
		for message: String in _errors:
			printerr("[sim] FAIL: %s" % message)
		quit(1)
		return
	quit(0)


func _make_bot(faction: int) -> BotController:
	var bot := BotController.new()
	bot.name = "Bot%d" % faction
	bot.bot_faction = faction
	bot.auto_play = false
	root.add_child(bot)
	return bot


func _run_game(seed_value: int) -> void:
	humans.stalemate_rounds = 0
	elves.stalemate_rounds = 0
	turn_manager.start_game(seed_value, WORLD_SCALE)

	if not turn_manager.is_player_planning():
		_errors.append("seed %d: game did not start in player planning" % seed_value)
		return

	var started := Time.get_ticks_msec()
	var guard := 0
	while not turn_manager.game_over and guard < MAX_TURNS:
		guard += 1

		humans.play_turn()
		turn_manager.end_player_turn()

		elves.play_turn()
		turn_manager.finish_bot_planning()

		if game.has_queued_orders():
			_queue_failures += 1
			_errors.append("seed %d turn %d: orders survived resolution" % [
				seed_value, turn_manager.turn_number,
			])
			break

	var winner := _winner()
	if turn_manager.game_over:
		_turns.append(turn_manager.turn_number)
	else:
		_unfinished += 1

	_wins[winner] = int(_wins[winner]) + 1
	var elapsed := Time.get_ticks_msec() - started
	print("[sim] seed %d: %s in %d turns, %d ms, end=%s%s" % [
		seed_value,
		Balance.faction_name(winner),
		turn_manager.turn_number,
		elapsed,
		_end_reason(),
		"" if turn_manager.game_over else " (unfinished)",
	])


## Mirrors TurnManager._check_game_over() so the log states why each war ended.
func _end_reason() -> String:
	if not turn_manager.game_over:
		return "turn limit"
	if game.map_state.is_eliminated(Balance.Faction.HUMANS) \
			or game.map_state.is_eliminated(Balance.Faction.ELVES):
		return "elimination"
	if game.map_state.winning_faction() != Balance.Faction.NEUTRAL:
		return "total control"
	if game.domination_winner() != Balance.Faction.NEUTRAL:
		return "domination"
	if game.stalemate_winner() != Balance.Faction.NEUTRAL:
		return "stalemate"
	return "unknown"


func _winner() -> int:
	if game.map_state.is_eliminated(Balance.Faction.HUMANS):
		return Balance.Faction.ELVES
	if game.map_state.is_eliminated(Balance.Faction.ELVES):
		return Balance.Faction.HUMANS
	var leading := game.map_state.winning_faction()
	if leading != Balance.Faction.NEUTRAL:
		return leading
	# Domination and the long-war tiebreak can both end the game early.
	var winner := game.domination_winner()
	if winner == Balance.Faction.NEUTRAL:
		winner = game.stalemate_winner()
	return winner


func _report() -> void:
	var finished := _turns.size()
	var total := 0
	for turns: int in _turns:
		total += turns
	var average := float(total) / float(maxi(finished, 1))

	print("")
	print("[sim] results over %d games" % games_played)
	for faction: int in [Balance.Faction.HUMANS, Balance.Faction.ELVES, Balance.Faction.NEUTRAL]:
		var wins := int(_wins[faction])
		print("[sim] %s: %d wins (%.0f%%)" % [
			Balance.faction_name(faction), wins, 100.0 * float(wins) / float(games_played),
		])
	print("[sim] finished %d, unfinished %d, average %.1f turns" % [
		finished, _unfinished, average,
	])
	print("[sim] queue failures: %d" % _queue_failures)
