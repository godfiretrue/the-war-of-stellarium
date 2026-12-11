# Session Log 2 (`upgrade/round-2`)

## Baseline (60 seeds, `41000..41059`)
- `balance_final_60.txt` was absent; re-ran `balance_sim.gd` (60 seeds):
  **Humans 29 (48%) / Elves 31 (52%)**, 0 unfinished, 0 queue failures, **113.4 avg turns**, **36/60 stalemates** (20-seed `41000..41019` subset: Humans 9 / Elves 11, 14/20 stalemates).

## Task 1 — Fewer stalemates
- **Probe (seeds 41001, 41004, 41006):** Shared wildlands (`emberford`, `galefield`, `sunpeak`, `silverridge`) held both factions' units in `province.garrison`. `BotController` passed `province.garrison.duplicate()` to `game.queue_move()`, which failed validation on enemy unit IDs (`not enough <unit> in <province>`) and froze 700–1,300+ troop stacks in place.
- **Run 1 (`_own_garrison()` in `bot_controller.gd`, 20 seeds):** Humans 16 (80%) / Elves 4 (20%), 0 unfinished, 0 queue failures, 61.0 avg turns, **3/20 stalemates**.
- **Run 2 (`FACTION_MODIFIERS` in `balance.gd`: Humans `1.05x / 0.78x`, Elves `1.0x / 1.10x`, 20 seeds):** Humans 11 (55%) / Elves 9 (45%), 0 unfinished, 0 queue failures, 68.3 avg turns, **4/20 stalemates**.
- **Run 2 (60-seed gate):** **Humans 29 (48%) / Elves 31 (52%)**, 0 unfinished, 0 queue failures, **70.0 avg turns**, **15/60 stalemates** (kept and committed).

| Run | Seeds | Humans | Elves | Stalemates | Avg turns | Unfinished | Queue fail |
|---|---|---|---|---|---|---|---|
| Baseline | 60 | 29 (48%) | 31 (52%) | 36 | 113.4 | 0 | 0 |
| Run 1 (`_own_garrison`) | 20 | 16 (80%) | 4 (20%) | 3 | 61.0 | 0 | 0 |
| Run 2 (`FACTION_MODIFIERS`) | 20 | 11 (55%) | 9 (45%) | 4 | 68.3 | 0 | 0 |
| Run 2 (`FACTION_MODIFIERS`) | 60 | 29 (48%) | 31 (52%) | 15 | 70.0 | 0 | 0 |

## Task 2 — Menu planet
- Changed `scripts/ui/black_hole.gd` from `TEXTURE_FILTER_NEAREST` + 4 px snapped breathing to `TEXTURE_FILTER_LINEAR` + smooth scaling. Verified with windowed `graphics_check.gd` and `loader_check.gd`.

## Task 3 — Smarter bot (gentle tie-breaker)
- Updated `best_attack_target()` in `scripts/ai/bot_controller.gd` to break ties between targets within ±15% combat odds using `_target_value()` (province gold income + capital/fortress bonuses).
- **20-seed probe:** Humans 10 (50%) / Elves 10 (50%), 0 unfinished, 0 queue failures, 65.8 avg turns, **4/20 stalemates**.
- **60-seed gate:** **Humans 28 (47%) / Elves 32 (53%)**, 0 unfinished, 0 queue failures, **66.0 avg turns**, **14/60 stalemates** (kept and committed).

## Task 4 — Report text (`pap_relatorio/`)
- **Not edited (blocked):** `pap_relatorio/` does not exist in this branch/workspace.

## Verification
- **Tested (all passed after final code edits):** `ambush_check.gd`, `battle_fx_check.gd`, `bot_tree_check.gd`, `combat_check.gd`, `doctrine_check.gd`, `domination_check.gd`, `loader_check.gd`, `loader_continue_check.gd`, `predict_check.gd`, `preview_hud_check.gd`, `sound_check.gd`, `wildland_order_check.gd`, `worldgen_sweep.gd` (headless), `graphics_check.gd` (windowed), and `balance_sim.gd` (60 seeds).
- **Test by hand:**
  - Launch main menu and visually confirm the black hole planet edges and breathing look smooth (not tested by human eye).
  - Play a few turns across a contested wildland corridor to confirm AI armies march out and contest cities instead of stalling.
  - Update `pap_relatorio/` in whichever repo/branch holds it using the new 60-seed figures (47%/53%, 66.0 avg turns, 14/60 stalemates).
