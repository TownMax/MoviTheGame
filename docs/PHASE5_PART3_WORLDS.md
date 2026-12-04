# Movi – Phase 5 Part 3A: Worlds, wooden UI, boss films (2026-12-04)

Script: `_backup/build_p5d.py` (backup in `_backup/before_p5d/`). Tested before applying: world select, level select per world, settings, shop, the boss warning, the pre-boss film, boss death → victory film → world unlock → World Select.

## 1. Wooden game theme
| Screen | Files | What changed |
|---|---|---|
| **Shop / character select** | `scenes/ui/shop.tscn` | Same layout. Red neon → cream panels with a wooden frame, a wooden sign title in gold, chunky green buttons, brown text. The game's living background sits behind it. |
| **Settings** (based on your Freepik reference) | `scenes/ui/settings_menu.tscn`, `scripts/settings_menu.gd`, `icon_home.png`, `slider_grab.png` | Wooden board with a "SETTINGS" sign. Round buttons: **Sound** (mute/unmute effects), **Music** (mute/unmute, the icon changes), **Help** (shows the controls for PC or phone), **Home** (back to the main menu, works from pause too). Brown sliders with a green fill and knob (from your Shutterstock reference). Big green Fullscreen / Vibration buttons (they say ON or OFF) and a red Back button. |

## 2. Worlds (Hill Climb Racing style)
- **Main menu → Levels** now opens **World Select** (`scenes/ui/world_select.tscn`, `scripts/world_select.gd`). Swipe or use the < > buttons. Each card shows the world number, name, a themed preview picture, your stars and the boss.
- Tap an open world to see its 10 levels (`level_select.gd` now shows the levels of `LevelManager.current_world`, titled with the world's name). Back returns to World Select.

| # | World | Preview | How to unlock |
|---|---|---|---|
| 1 | Greenlands | `world_greenlands.png` | open |
| 2 | Sunnyvale Sands | `world_sunnyvale.png` | beat the World 1 boss **or pay 30,000 coins** |
| 3 | Autumnwood | `world_autumnwood.png` | beat the World 2 boss **or pay 60,000** |
| 4 | Frostpeak | `world_frostpeak.png` | beat the World 3 boss **or pay 120,000** |

- Locked cards are darkened, show a padlock and say "Beat the World N boss or pay X coins". Worlds without levels also say "(coming soon)" and their PAY button stays off. Tapping a locked card shakes it.
- Data lives in `LevelManager.WORLDS` (name, boss, level list, preview). The price is `FIRST_WORLD_PRICE * 2^(world-1)`. Saved in `SaveData.unlocked_worlds` and `beaten_bosses`.
- **Adding World 2 later:** build `level_11…20`, add them to `LEVELS`, and put `[10, …, 19]` in its `levels` list. Everything else (padlock, prices, boss films) works automatically.

## 3. Boss flow (a boss every 10th level: `BOSS_EVERY = 10`)
1. **Level 9's complete screen** shows a pulsing red warning: "BOSS LEVEL NEXT! Max out your character and skills first!" (`level_complete.gd`).
2. **Pre-boss film, 10 s** (`scenes/cutscenes/pre_boss.tscn`, `scripts/cutscene_pre_boss.gd`). It plays whenever a boss level is started, but not on retries:
   - Night, a moon, Movi by a campfire: "Night falls over the Greenlands…"
   - The ground shakes and leaves fall.
   - A giant slime shadow crosses the sky and Movi turns to look: "KING SLIME is back."
   - Movi swings his sword, the camera zooms in: "Time to finish another one of these. Better be prepared."
   - Movi marches off, then the title card **BOSS: KING SLIME** slams in, then fade to black.
3. **Boss dies** → slow motion → `LevelManager.boss_defeated()` saves stars, marks the boss beaten, unlocks the next world.
4. **Victory film, 20 s** (`scenes/cutscenes/victory.tscn`, `scripts/cutscene_victory.gd`):
   - 0–2 s: Movi runs and leaps for the final slash, with a white flash, shake and slow-mo.
   - 2–5 s: King Slime wobbles, flashes and swells.
   - 5 s: it bursts into goo, coins and six little slimes flying away.
   - 7 s: **VICTORY!** banner with confetti.
   - 9–11 s: Movi climbs a hill.
   - 11 s: he raises his sword, the camera zooms in, sparkles: "Is that all you've got? Bring on the next one!"
   - 14 s: fireworks.
   - 16.5 s: **SUNNYVALE SANDS UNLOCKED!** "…a new land awaits."
   - 20 s: fade out, then World Select.
- Both films: the **Skip >** button, SPACE or ESC skips.
- `cutscene_base.gd` has reusable helpers (ground, Movi puppet, slime, captions, banners, fades, shake, particles) for future boss films.

## Notes / next
- Sunnyvale Sands, Autumnwood and Frostpeak need their levels, tilesets (recolours of the current one, as in the previews) and bosses.
- Shop buying, upgrades and heart containers come in Part 3B.
- `world2_teaser.tscn` is no longer used (the victory film replaced it). It's kept, renamed to Sunnyvale, for later.
