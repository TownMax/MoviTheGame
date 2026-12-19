# Movi – A Tiny Knight Platformer

A 2D pixel-art platformer made with **Godot 4**, for PC and mobile (touch controls built in).
Movi, a small knight, sets out to free his village from the Slime King's army, one world at a time.

> **Status:** Alpha – in active development. Feedback and suggestions are welcome!

![Project map](docs/project_map.png)

## Play
- **Browser / phone:** [townmax.itch.io/movi](https://townmax.itch.io/movi)
- **From source:** see [Run it yourself](#run-it-yourself)

## Features
- **Tight platforming:** coyote time, jump buffering, variable jump height and double jump
- **Combat:** stomp enemies, or swing your sword (hedgehogs can only be beaten with the sword!)
- **20 levels in World 1 – Greenlands** (30 planned), from easy to long and hard:
  spike pits, crushers, closing spike walls, falling platforms, arrow traps, bats, hedgehogs
- **Boss fight:** King Slime (5 hits, hops, calls for help)
- **Hearts system:** a hit costs a heart; only losing the last heart sends you back to the checkpoint
- **Story films:** a 15 s world intro, a 10 s pre-boss scene and a 20 s victory scene (all skippable)
- **World map:** a swipeable carousel. Unlock new worlds by beating the boss or with coins.
  Sunnyvale Sands, Autumnwood and Frostpeak are coming soon.
- **Progress & replay value:** 3 stars per level (finish / all coins / beat the par time), best times, secret tunnels, heart pickups
- **Tutorial** with pop-up hints that adapt to PC or phone
- **Character & weapon shop** (preview – buying and upgrades coming next)
- **Settings:** volume, music, sound, fullscreen, vibration (phone), help
- Scales to phones, tablets and iPads

## Controls
| Action | PC | Phone |
|---|---|---|
| Move | A / D or ← / → | left / right buttons |
| Jump (press again in the air = double jump) | Space | jump button |
| Sword | J or X | sword button |
| Pause | Esc or P | II button |

## Run it yourself
1. Install **[Godot 4.7](https://godotengine.org/download)** (standard version, no C# needed).
2. Clone the repo:
   ```bash
   git clone git@github.com:TownMax/MoviTheGame.git
   ```
3. In Godot: **Import** → select `project.godot` → **Run** (F5).

## Project structure
```
assets/      sprites, sounds, music, fonts, UI theme (ui_theme.tres)
scenes/      levels/, ui/, cutscenes/, enemies, hazards, player
scripts/     all GDScript code (autoloads: LevelManager, SaveData, Settings, AudioManager)
docs/        build log and phase reports (how every feature works)
```

## Roadmap
- [x] Core movement, enemies, coins, lives, stars
- [x] Levels 1–10, boss, worlds, films, wooden UI theme, mobile layout
- [x] Shop: buy characters & weapons, upgrades, extra hearts
- [x] Levels 11–20, ladders, mystery boxes, Toad Baron boss
- [ ] World 2: Sunnyvale Sands
- [ ] More music, achievements, daily challenge
- [ ] Windows & Android builds, v1.0

## Credits
- **Game art & music:** [Brackeys](https://brackeysgames.itch.io/brackeys-platformer-bundle) platformer asset pack
- **Touch controls:** [Kenney](https://kenney.nl) Mobile Controls (CC0)
- **Font:** [Fredoka](https://github.com/hafontia/Fredoka-One) (SIL Open Font License, see `assets/fonts/Fredoka_OFL.txt`)
- Extra sprites (sword swing, enemies, traps, world previews, heroes) made for this project
- Built with [Godot Engine](https://godotengine.org)

## Author
Made by **TownMax** as a learning project.

### World 1 complete
Levels 21–30 add bombers, bomb bats, brutes, arrow wheels, lava and geysers, a secret chest, and the final boss **Krishku, the World Conqueror** (adaptive AI). See `docs/PHASE7_LEVELS_21_30_KRISHKU.md`.

### Chapter 2: The Grasslands Kingdom (levels 31–40)
Pip, six new monsters, wind, hay bales, crumbling bridges and the boss Captain Cluck. See `docs/PHASE8_CHAPTER2_LEVELS_31_40.md`.

### Chapter 2, part 2: The Forgotten Castle (levels 41–50)
Rust Guards, Candle Wisps, Shade's crystal barriers, Film 04 (the messenger's secret) and the Puppet King. See `docs/PHASE9_CHAPTER2_LEVELS_41_50.md`.

### Castle makeover and shortcuts
Stone castle tiles and a throne-hall backdrop for levels 41–50, real shortcuts (cracked walls, one-way doors, lever drawbridges, trapdoor tunnels) and windmill backdrops for 35–39. See `docs/PHASE10_CASTLE_ART_SHORTCUTS.md`.
