# Movi – Phase 5 Part 2B Report (2026-12-04)

Script: `_backup/build_p5c.py` (backup in `_backup/before_p5c/`). Tested headless + rendered before applying.

## What changed
| Feature | Files | What it does |
|---|---|---|
| **Knight sword swing** | `knight_attack.png` (4 frames, 48×32), `player.tscn` (new `attack` animation), `player.gd` | The floating cyan arc is gone. Movi himself winds up, swings and follows through, with a little smear on the hit frame. While `attacking` is true the swing isn't interrupted by run/jump animations. The hit box (`Slash`) is unchanged. |
| **Main menu** (CardQuest style) | `main_menu.tscn`, `main_menu.gd` | Coloured button bar along the bottom (Play blue, Levels yellow, Shop green, Settings purple, Quit red) on a dark rounded panel. Title moved down. Badge now reads **"Total coins: N  Stars: N"** in the cleaner PixelOperator8 font with an outline. v0.6. |
| **Character select** (Salem style) | `shop.tscn`, `shop.gd` | Red neon frames on a dark-red gradient. Left: a big animated portrait with < > arrows (keyboard A/D also works). Right: name, power, level, stats (Hearts / Speed / Jump / Max LV) and description. Tabs switch between Characters and Weapons. Locked items are darkened with a padlock. SELECT works for owned characters; BUY and UPGRADE are templates for Part 3. |
| Hero art | `hero_rogue.png`, `hero_mage.png`, `hero_ranger.png`, `icon_*.png` | Full recoloured knight sheets (ready to be playable later) and 16×16 weapon icons. `game_data.gd` now points to them. |
| **Level select** | `level_select.gd` | 10 levels, each showing its feature ("Spike pits", "Bats"…). Locked levels show a **padlock**. New **Tutorial** button to replay it. |
| **Enemy base** | `enemy_base.gd` (class `EnemyBase`) | Shared rules: hp, stompable, flash when hit, death pop. New enemies extend it. |
| **Bat** | `bat.tscn/.gd`, `bat.png` | Flies back and forth in a wave. Stomp or slash. |
| **Hedgehog** | `hedgehog.tscn/.gd`, `hedgehog.png` | Walks like a slime. Spiky: stomping it kills YOU. Sword only. |
| **King Slime (boss)** | `boss_slime.tscn/.gd` | 3× size, 5 hits, hops and shakes the screen, calls a little slime at 3 and 1 HP, gets faster with each hit, health bar at the bottom. When it dies the hidden exit flag appears. |
| **Falling platform** | `falling_platform.tscn/.gd` | Uses the brown design from `platforms.png`. Shakes 0.5 s, drops, comes back after 2.5 s. |
| **Arrow trap** | `arrow_trap.tscn/.gd`, `arrow.tscn/.gd` | A stone block that shoots arrows on a rhythm (interval, start_delay, direction). Only fires while on screen. |
| **Heart pickup** | `heart_pickup.tscn/.gd` (apple from `fruit.png`) | +1 heart, up to `LevelManager.max_lives()` (3 + bought hearts). |
| **Secret shortcuts** | `secret_layer.gd` + a `Secret` TileMapLayer in each level | Fake wall tiles you can walk through. Every level from 3 on has a hill with a hidden tunnel (with coins) that's faster than going over. It fades and plays a sound when found. Paint more on the `Secret` layer yourself. |
| Crusher fix | `crusher.gd` | Start delay now uses a tween (safe when the level reloads). |
| **Levels 3–10** | `scenes/levels/level_03…10.tscn`, `level_manager.gd` (names, features, par times) | See table below. Each has a `Decor` layer (trees, bushes, fences, mushrooms) you can repaint. |
| **World 2 teaser** | `world2_teaser.tscn/.gd` | After level 10: purple night palette, glowing particles, "WORLD 2: CRYSTAL CAVES – coming soon". |

## Levels
| # | Name | Difficulty | What's in it |
|---|---|---|---|
| 3 | Double Jump | light-medium | 4–5 tile gaps, pillars, slimes, secret tunnel |
| 4 | Spike Pits | light-medium | spike rows, spike pits, first crusher |
| 5 | Bat Cave | light-medium | bats over gaps, stairs, bat hint |
| 6 | The Long Road | medium | 2 checkpoints, crusher row, heart |
| 7 | Hedgehogs | medium | hedgehogs, **closing spike walls** in a drop shaft, crushers |
| 8 | Falling Floors | medium | falling platforms over voids and a spike pit |
| 9 | Arrow Gauntlet | hard, long | arrow traps, crusher corridor, spike walls, falling platforms |
| 10 | King Slime | hard | hazard run, then the boss arena |

## Test
Open Godot and let it import. Use Levels to jump around (unlock: set `unlocked_level` in save.cfg, or just play). Please playtest the jumps and tell me what feels too hard or too easy. The levels are a first draft for you to repaint.
