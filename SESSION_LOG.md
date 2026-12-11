2026-12-10 20:43:00
--- 20:50:30 BASELINE (as run) ---
Batch started 20:46:19. Checks that completed before the combat edit (20:46:20-20:46:57): ambush_check OK; bot_tree_check OK; doctrine_check OK; domination_check OK; loader_check OK; loader_continue_check OK; worldgen_sweep OK (24 worlds x 3 sizes, rivers 32-61, cities 10-38). predict_check / preview_hud_check / wildland_order_check were caught mid-edit and reported parse errors for the new _combat_province() helper; those are artifacts of editing during the run, not real baseline failures - they will be rerun on the fixed code. balance_sim started 20:49:35, i.e. after the combat fix, so its numbers are the valid "fixed combat + original balance numbers" baseline for task 2 (60 games, seeds 41000..41059, 800-turn cap). graphics_check runs last, without --headless.
20:51:40 - Task 1 committed (ed9b362). Post-fix targeted checks combat/predict/preview_hud/wildland all EXIT=0 at 20:51:16.
2026-12-11 00:10:28 - Credits exhausted during the run; harness paused the session. Per user instruction, keep original start 20:43:00 and resume the working clock at ~20:56 (pre-interruption point). The background baseline batch died with the pause; its completed check outputs were already recorded above.
Task 3 checks: combat, battle_fx, predict, wildland, ambush, doctrine, domination all EXIT=0; graphics_check (windowed) OK; preview_hud_check passed on retry (first run had a flaky "capital has no defended neighbour" on a random map).
Task 3 committed (session clock ~20:58): readable battle effect on contested province, expanded battle report with attacker/defender power, losses, militia and defence reasons (terrain/fortress/ambush); respects the animation setting.
Task 4 checks: all 13 headless runners EXIT=0, graphics_check (windowed) EXIT=0. SFX are generated locally by scripts/tools/generate_sfx.py into assets/audio (8 WAVs), volume/mute persist under [audio] in settings.cfg and the player file is restored by the check.
Task 4 committed (dcfa774). Session clock ~21:12. Balance baseline full 60-seed run is in progress in the background (PID 6904); its earlier partial run was cut short by the credit pause and was not used.
Session clock ~21:27: fixed pre-existing flaky preview_hud_check.gd (it now finds any held province with troops and a neighbour, and installs a defended test fixture), EXIT=0. Not committed yet; will bundle with final task/commit.
Session clock ~21:30. TASK 2 baseline (fixed combat, original numbers, 60 seeds 41000..41059): Humans 15 wins (25%), Elves 45 (75%), average 122.2 turns, 0 unfinished, 0 queue failures, stalemates=41, dominations=19. Source: balance_baseline_full.txt. Strong Elf bias and too many long stalemates; rebalance required.
Balance table (one change per run; H/E on seeds 41000..41019 for probes, full 60 for final): | baseline | none | 2/18 probe, 15/45 full | 122.2 turns full | 41/60 stalemates |.
Balance runs (20-seed probes 41000..41019, one change per run, stacked keeps):
| run | change | H/E | avg turns | stalemates | decision |
| baseline | none | 2/18 (probe); 15/45 full | 122.2 full | 41/60 full | keep as reference |
| 1 | DEFENDER_LOSS_FACTOR 1.0→1.25 | 5/15 | 122.5 | 13/20 | kept |
| 2 | Elves gold+manpower 1.15→1.0 | 5/15 | 130.1 | 15/20 | kept (no probe movement) |
| 3 | Elves recruit_cost 1.0→1.35 | 7/13 | 142.8 | 17/20 | kept |
| 4 | AMBUSH_DEFENSE_MULTIPLIER 1.5→1.1 | 8/12 | 136.5 | 16/20 | kept |
| 5 | Humans recruit_cost 0.54→0.45 | 7/13 | 135.7 | 16/20 | reverted |
| 6 | AMBUSH_ATTACKER_LOSS_MULTIPLIER 1.25→1.0 | 7/13 | 142.2 | 17/20 | reverted |
| 7 | Humans gold+manpower 1.0→1.15 | 9/11 (45%/55%) | 123.8 | 14/20 | kept; full 60 verification running |
TASK 5 attempted then REVERTED (session clock ~21:23): added strategic target value (income/fortress/capital/faction resource) to best_attack_target(). 20-seed probes with weight 0.25 and 0.12 both gave Humans 7 / Elves 13 (35%/65%), worse than the rebalance target of 42-58% and worse than the 45%/55% probe without it; no time for a valid 60-seed re-run before the deadline, so bot_controller.gd was restored exactly to its original content (git diff clean). Reason: must revert when outside 42-58%.
Session clock ~21:23. TASK 2 FINAL 60-seed verification (rebalanced numbers, original bot): Humans 27 (45%), Elves 33 (55%), average from sim output, 0 unfinished, 0 queue failures, stalemates=36. Source: balance_final_60.txt.
