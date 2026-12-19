# Phase 17 – World 2 becomes Frostpeak, levels 51–60, the Hollow Hero

## First: the restore
World 1 (levels 1–30, tutorial, enemies, pickups, heroes) is back to the **original Brackeys pixel art**.
The Phase 12 grassland reskin and the Phase 13 stylized overhaul are gone.
Those files were moved out of the project to `Python_Projects/MoviTheGame_removed/` (with a full snapshot zip), not deleted.
Gameplay/story work from before that (player, HUD, save data, level manager, World 2) was kept.

## Worlds now (3 max)
| # | World | Levels | Bosses |
|---|-------|--------|--------|
| 1 | Greenlands | 1–30 | King Slime, Toad Baron, Krishku |
| 2 | **Frostpeak** | 31–60 | Captain Cluck, The Puppet King, **The Hollow Hero** |
| 3 | Autumnwood | – (coming soon) | ??? |

"Grasslands Kingdom" no longer exists as a world; its story (Pip, Captain Cluck, the Puppet King, Lord Shade, the Sun Crystal) continues inside Frostpeak.

## The Frostpeak look (levels 31–60)
- `assets/frost_tileset.tres` + `assets/sprites/frost_tileset.png`: a copy of the Brackeys tileset, same layout and collisions.
  Grass becomes snow, dirt becomes blue-grey stone, trees become teal pines. Levels just point at this tileset instead of `world_tileset.tres`.
- `assets/sprites/bg_frostpeak.png`: snowy pixel mountains with pines (1800×300, same size as the old backdrops).
- Light snowfall (a `Snowfall` particle node under the player's camera).
- Levels 41–50 lost their castle skin: all of World 2 is now snowy mountain outdoors. Gameplay objects (guards, wisps, crystals, crushers) are unchanged.

## Levels 51–60 "Frostpeak Summit"
| # | Name | New thing |
|---|------|-----------|
| 51 | Frostpeak Foothills | Snowy slopes |
| 52 | Snowball Slope | Rolling snowballs (`snowball.png`) |
| 53 | Howling Pass | Wind gusts |
| 54 | Icicle Caves | Crushers |
| 55 | Frozen Bridges | Crumbling ice |
| 56 | Archer's Ridge | Arrow traps |
| 57 | Shade's Watchtowers | Shade crystals |
| 58 | The Long Climb | Climbing |
| 59 | Peak of Shadows | Everything |
| 60 | The Hollow Hero | FINAL BOSS |

All 51–60 pass the "goal reachable with double jump" check.

## The Hollow Hero (`scenes/hollow_hero.tscn`, `scripts/hollow_hero.gd`)
Shade's shadow copy of Movi (the Brackeys knight, tinted purple, with a purple aura). 10 HP.
He cycles **dash → leap over you → throw shadow orbs**, with a purple glint as a warning before each move. He gets faster as he's hurt, and below half health he throws orbs every time he lands.
Stomp him or hit him.

## Story films
- After level 50 (`ch2_strings_cut`): now says "NEXT: FROSTPEAK SUMMIT" and goes straight into level 51.
- Before level 60: **The Hollow Hero** (`ch2_hollow_rises`): Shade shows off his puppet, which has Movi's moves.
- After level 60: **The Sun Returns** (`ch2_sun_returns`): the Hollow Hero is freed (he was the royal messenger), the Sun Crystal falls from the peak, Shade flees to Autumnwood, "WORLD 2 COMPLETE!", then back to World Select.

## Tools
`_backup/build_p17.py` rebuilds all of this on top of the pre-Phase-17 project. Backup of the 22 changed files: `_backup/before_p17.zip`.
