# Movi & Friends' First Adventure

A 2D pixel-art platformer made with **Godot 4** by Maximus Labs. Built for PC and phones, with touch controls included.
Movi, a small knight, and his friends travel through three worlds to stop Lord Shade.

> **Status:** v1.0 is out, and all 3 worlds are complete. More updates are coming.

![Project map](docs/project_map.png)

## Play
All of these are on **[townmax.itch.io/movi](https://townmax.itch.io/movi)**:
- **Browser:** play it right on the page, on PC, Mac or phone. iPhone and iPad users should use this until the iOS release is ready.
- **Android:** download the APK and install it. You'll need to allow "Install unknown apps".
- **From source:** see [Run it yourself](#run-it-yourself)

Progress in the browser version is saved in your browser, so clearing site data resets it.

## The worlds
| World | Levels | Bosses |
|---|---|---|
| Greenlands | 1–30 | King Slime, Toad Baron, Krishku |
| Frostpeak | 31–60 | Captain Cluck, The Puppet King, The Hollow Hero |
| Autumnwood | 61–90 | Amber Warden, Threadkeeper, Lord Shade |

The last two levels mix all three worlds together, and the story ends with a finale film and end credits timed to the music.

## Features
- **Movement:** coyote time, jump buffering, variable jump height and double jump
- **Combat:** stomp enemies or use your sword. Some enemies can only be beaten with the sword.
- **Hazards and mechanics:** crushers, spike walls, lava and geysers, wind, crumbling bridges. Autumnwood adds leaf ferries, swinging logs, timed gates, updrafts and dark zones where you need a lantern.
- **Secrets:** upper and underground routes, cracked walls, hidden coin stashes, and a secret chest
- **Boss fights** with multiple phases, warnings and crystal shields
- **Shop:** 4 playable heroes (Movi, Zara, DZ, Lira), weapons, upgrades and extra hearts
- **Replay value:** 3 stars per level (finish it, collect all coins, beat the par time) and best times
- **Story films** between chapters (all skippable)
- Tutorial, settings (volume, fullscreen, vibration) and layouts that scale to phones, tablets and iPads

## Controls
| Action | PC | Phone |
|---|---|---|
| Move | A / D or ← / → | left / right buttons |
| Jump (press again in the air for a double jump) | Space | jump button |
| Sword | J or X | sword button |
| Hero power | K or C | power button |
| Switch weapon | Q or L | weapon button |
| Pause | Esc or P | II button |

## Run it yourself
1. Install **[Godot 4.8](https://godotengine.org/download)** (the standard version; C# isn't needed).
2. Clone the repo:
   ```bash
   git clone https://github.com/TownMax/MoviTheGame.git
   ```
3. In Godot: **Import** → select `project.godot` → **Run** (F5).

## Project structure
```
assets/      sprites, tilesets, sounds, music, fonts, UI theme, intro video
scenes/      levels/, ui/, cutscenes/, enemies, bosses, hazards, player
scripts/     all GDScript code (autoloads: LevelManager, SaveData, Settings, AudioManager)
docs/        build log and phase reports (how every feature works)
```

## Roadmap
- [x] World 1: Greenlands (levels 1–30)
- [x] World 2: Frostpeak (levels 31–60)
- [x] World 3: Autumnwood and the finale (levels 61–90)
- [x] End credits, studio intro, Android and browser releases on itch.io
- [ ] Music themes for each world and boss
- [ ] Google Play and iOS releases
- [ ] A sequel

## Credits
- **Created by:** Kazibwe Augustine Maxwell
- **Game design & story:** Atwijuka Shon, Kazibwe Augustine Maxwell
- **Programming:** Kazibwe Augustine Maxwell, Atwijuka Shon, Mulungi Asher, with guidance from Claude Code and Codex
- **Art:** [Brackeys](https://brackeysgames.itch.io/brackeys-platformer-bundle) platformer pack, [Kenney](https://kenney.nl) Mobile Controls (CC0), extra sprites by Claude AI
- **Music:** generated with Google Gemini. The credits song is "Upbeat" by HitsLab (Pixabay).
- **Font:** [Fredoka](https://github.com/hafontia/Fredoka-One) (SIL Open Font License, see `assets/fonts/Fredoka_OFL.txt`)
- **Playtesters:** Mulungi Asher, Wakabi Patrick, Zeeba Daniel, Aleksis Bricis, Katende Amra
- **Special thanks:** Maxis Group of Tech and the PlayTest Community
- Inspired by Brackeys' Godot platformer tutorial and retro 2D games

Full details of how each part was built are in `docs/` (start with `BUILD_LOG.md`).
