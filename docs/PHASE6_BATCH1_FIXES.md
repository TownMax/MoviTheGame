# Movi – Batch 1: fixes, mobile controls, tougher boss (2026-12-06)

Script: `_backup/build_p6a.py` (backup in `_backup/before_p6a/`). Tested before applying.

| Change | Files | What it does |
|---|---|---|
| **Coin respawn fix** | `level_manager.gd` (`collected_coins`), `coin.gd`, `game_manager.gd` | Coins you collect stay collected (and counted) after dying or respawning at a checkpoint. **Restart** (pause menu / Game Over retry) or starting a level brings them all back. |
| **Level 2 glitch** | `level_02.tscn` | The moving platform's AnimationPlayer now runs in the **physics** step (`callback_mode_process = 0`), so Movi rides it instead of slipping off. |
| **Level 2 difficulty** | `level_02.tscn` | The last gap is 3 tiles, not 4. The purple slime starts further away and is slower (70). There's a wall at the start. |
| **Victory film** | `cutscene_victory.gd` | Movi stands on top of the hill (he was sunk into it). |
| **Joystick** | `virtual_joystick.gd`, `touch_controls.tscn` | The left/right buttons are replaced by a **floating joystick**: touch anywhere on the left 45% of the screen and drag. Analog strength, deadzone 25%. Up/down are wired for future ladders. |
| **Bigger buttons** | `touch_controls.tscn` | Jump is 1.45× size, the sword 1.25×, spaced for thumbs. |
| **Phone zoom** | `level_camera.gd` | On phones the camera zooms in 30% so Movi and enemies aren't tiny. |
| New inputs | `project.godot` | `move_up` (W / ↑) and `move_down` (S / ↓) for ladders (Batch 3). |
| **King Slime spits** | `boss_slime.gd`, `slime_ball.tscn/.gd`, `slime_ball.png` | Every 2 s it lobs a slime ball in an arc at Movi (2 at once when below 3 HP). The balls hurt Movi; the sword pops them. |
| **More arrow traps** | `level_08/09/10.tscn` (`ExtraTrap*`) | +2 in level 8, +3 in level 9 (one at head height), +2 in level 10. |

Next: Batch 2 (shop goes live), then Batch 3 (levels 11–20, ladders, mystery boxes, new enemies, Level 20 boss, films at 11/19/20).
