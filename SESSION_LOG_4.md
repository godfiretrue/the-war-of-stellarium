SESSION 4 START: 2026-12-12 11:29:40
After task 1: 2026-12-12 11:32:18
After task 2: 2026-12-12 11:36:08
After task 3: 2026-12-12 11:38:46
After task 4: 2026-12-13 00:12:35
After task 5: 2026-12-13 00:17:23
After task 6: 2026-12-13 00:19:48
SESSION 4 END: 2026-12-13 00:27:46

BRANCH: upgrade/hud-polish (from upgrade/hud-redesign at 642b17a). No pushes, no main touched.

DONE
1. 052e2c8 - Attack/Defence totals now carry their own Atq/Def labels, so the sword/shield numbers next to "Guarnição" cannot be mistaken for unit-card counts.
2. 26471be - Recruit buttons show UiIcon COIN/MANPOWER icons beside the costs, a tooltip spelling out gold/troops, and Loc-provided short unit names in PT/EN that do not truncate.
3. 0290f31 - First-turn hint now sits above the bottom dock, is one line, steps aside if it would cover the selected province, and is still shown once through Settings.
4. 28b1f53 - End Turn summary is larger, higher contrast and non-wrapping; the order count uses UiStyle.ACCENT when orders exist.
5. effe84a - Domínio bar has a reachable info button with a cities-held/percentage/streak tooltip; keyboard and gamepad focus loop updated.
6. 6454aed - Soft blue-grey shelf added at the fog frontier in the shader only; visibility rules untouched.

TESTED
- After every task: preview_hud_check, battle_fx_check, loader_check, loader_continue_check - all exit 0.
- Final full headless suite: ambush, battle_fx, bot_tree, combat, doctrine, domination, loader, loader_continue, predict, preview_hud, sound, wildland_order - all exit 0.
- graphics_check windowed at 1152x648 and 800x450 - exit 0; all presets rebuilt and original preset restored.
- Turn-1 screenshots captured through a real New Game: docs/ui/after_polish.png (1152x648) and docs/ui/after_polish_800x450.png (800x450).
- preview_hud_check was only strengthened (short names, icons, hint placement/line count, victory info focus and tooltip); no check was weakened or deleted.

NOT TESTED
- Real gamepad hardware and real mouse hover rendering of the new tooltips (focus membership and tooltip strings are asserted headlessly).
- Both factions' screenshot view; only the human/player turn-1 view was captured.
- Live language switching while the new strings are on screen beyond what graphics_check covers.
- Resolutions other than 1152x648 and 800x450.

REVERTED / SAFETY
- No task code was reverted. The temporary capture helper was deleted after taking the screenshots.
- The first capture came out at the desktop size (1920x1080) because fullscreen overrode --resolution; it was overwritten after forcing windowed mode and the exact viewport size.
- The capture helper restored settings.first_turn_hint_seen in memory and did not save settings; no persisted user settings were changed.
- Untracked junk (limboai temp DLL, docs/ui/before.png.import) was left untouched and was not committed.

AMBIGUITY / DECISIONS
- The requested single after_polish.png name is kept for 1152x648; the 800x450 capture was saved as after_polish_800x450.png so both resolutions are preserved.
- Task 6 was kept because the shader-only change was small and verified; no rules or rendering architecture changed.

HAND CHECK (one line per task)
1. Confirm Atq 25 / Def 51 read as totals, not as militia counts.
2. Hover a recruit button: icons and tooltip should say the full gold/troop cost, with no cut-off unit name.
3. On a fresh profile, the one-line hint should float just above the dock and move away if the selected province is there.
4. End Turn summary should be readable at a glance and the order count should turn blue after you queue a move.
5. Tab to the small "i" beside Domínio: the tooltip should show cities held, percentage and streak.
6. Look along the fog boundary for a short blue-grey gradient and confirm no visible terrain leaks into fog.
