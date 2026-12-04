# Movi – Phase 5 Part 2A Report
## Phase 5 Part 2A: combat, hazards, tutorial, shop template (2026-12-04)

Script: `_backup/build_p5b.py` (backup taken first in `_backup/before_p5b/`). Tested headless before applying: sword kills slime, spikes kill, crusher kills, hint drops in, tutorial finish starts level 1, shop lists 4 characters and 4 weapons.

### What was added and how it works
| Feature | Files | How it works |
|---|---|---|
| **Sword slash** (new fight move) | `player.gd`, `player.tscn` (new `Slash` Area2D), `assets/sprites/slash.png`, `assets/sounds/slash.wav` | Press **J or X** (phone: new sword button). A cyan arc appears on the side Movi faces. For 0.15 s, anything on the **Enemy layer (3)** inside the arc gets `hurt()`. A 0.35 s cooldown stops spamming. Tune with `ATTACK_COOLDOWN` and `ATTACK_ACTIVE` at the top of player.gd. |
| Enemy layer | `project.godot`, `slime.tscn` | Layers now have names (World, Player, Enemy). The slime Hitbox sits on layer 3 so the sword can "see" it. Any future enemy needs: a Hitbox on layer 3 plus a `hurt()` function. |
| Slime `hurt()` | `slime.gd` | Stomp and sword share one death effect (`_pop()`). A stomp still bounces you; the sword doesn't. |
| **Spikes** | `scenes/spikes.tscn`, `spikes.gd`, `spikes.png` | Drop it on the ground (its origin is the bottom-left corner). Set **Count** in the Inspector to make a row; the editor shows it live (`@tool`). The hit box is a bit smaller than the art, so near misses feel fair. For a spike pit, put spikes at the bottom of a gap. |
| **Crusher** | `scenes/crusher.tscn`, `crusher.gd`, `crusher.png` | A metal block that slams, waits, then pulls back. Only the spiked face kills; you can stand on top. Exports: travel, wait_open, wait_closed, slam_time, rise_time, start_delay. **Crushing walls:** two crushers rotated 90° and -90° facing each other. Use start_delay to make patterns. |
| **Sky hints** | `scenes/hint_zone.tscn`, `hint_zone.gd`, `scenes/ui/sky_hint.tscn`, `sky_hint.gd` | An invisible box. Walk in and a panel drops from the sky; leave and it flies back up. It has `pc_text` and `phone_text` (phone text is used on mobile/web phones; if it's empty, the PC text is used). Set the box size in the Inspector. Works in any level, not just the tutorial. |
| **Tutorial level** | `scenes/levels/tutorial.tscn`, `level_manager.gd`, `goal.gd`, `main_menu.gd` | Play goes to the tutorial until it's finished once. The order is: move → jump gap → high step (hold jump) → wide gap (double jump) → coins → stomp a slime → sword a slime → spikes → crusher → checkpoint → flag. There's no game over in the tutorial. Finishing it saves `tutorial_done` and starts level 1. It sits outside `LEVELS`, so level numbers didn't change. |
| Touch sword button | `touch_controls.tscn` | A Kenney circle with the sword icon, left of Jump. |
| **Data templates** | `scripts/game_data.gd` (class `GameData`) | Plan written as data: 4 characters (Knight: Stomp Squash, max level 3, the weakest; Rogue: Shadow Dash; Mage: Fire Burst; Ranger: Glide) and 4 weapons (Sword free, Boomerang, Bow, Hammer = your 3 optional weapons). Each has a description, power, price, stats and upgrade costs. `MAX_EQUIPPED_WEAPONS = 3`. |
| Save fields | `save_data.gd` | New `[meta]` section: tutorial_done, owned/selected character, character_levels, owned/equipped weapons, bonus_hearts. Old saves still load. |
| **Shop template** | `scenes/ui/shop.tscn`, `shop.gd`, new **Shop** button in the main menu | Tabs for Characters and Weapons, with cards built from GameData. Buttons are disabled for now ("Selected" / "Owned" / price); Part 3 wires them up. Character swap lives on this same screen later. |

### How to test
1. Open Godot and let it import.
2. Press Play: you land in the tutorial (because tutorial_done is false). Follow the popups.
3. Try J/X near a slime.
4. To replay the tutorial: delete `%APPDATA%\Godot\app_userdata\Movi\save.cfg`, or set `tutorial_done` to false.

### Roadmap answers
- **Difficulty:**
  - 3–5 light-medium: double-jump gaps, first spike pits, the bat.
  - 6–8 medium: long checkpointed level, hedgehog, falling platforms, crusher corridors.
  - 9–10 long and hard: arrow traps, crushing walls, then the **big boss slime** (about 3× size, takes 3 hits, splits into small slimes).
  - Every level from 3 onward gets **one secret shortcut** (a breakable wall or a hidden high route) that's faster but riskier. Good for speedrunners chasing the 3rd star.
- **World 2 teaser:** after the boss, the exit flag leads to a short scene with a different background (night/cave recolor, new music) and a "World 2 coming soon" sign.
- **Hearts:**
  - **Fruit** (`fruit.png`, currently unused) becomes a heal pickup: +1 heart, placed before hard sections in levels 6–10.
  - **Max hearts** go up in the shop ("Heart Container", +1 each, capped at 5, prices rising). `bonus_hearts` is already saved.
  - Mage and Ranger start with 4.
- **When shops/characters come:** **Part 3 (Meta), right after levels 3–10.** Order: weapon shop + equip 3 → character shop + swap → upgrades. Why after: powers need levels built to use them (Glide needs big gaps, Dash needs spike rows).
- **What keeps players coming back** (besides stars):
  - Coins → shop/upgrades (long-term goal).
  - One hidden gem per level; all gems unlock a bonus level.
  - Achievements ("No-hit level 5", "Beat the boss with only the sword").
  - Best times plus a speedrun mode (ghost later).
  - A daily challenge (a level with a modifier, bonus coins).
  - New world teaser.
  - No energy timers and no pay-to-win: the most common complaints on Reddit/Quora.
- **Using the other designs:** fruit = hearts; `platforms.png` = falling platforms (level 8); purple slime = faster variant mixed into 6–8; tileset decor (trees, fences, signs) for secret-area hints.
- **Music:** not downloaded yet. Free sources: OpenGameArt (filter CC0), Pixabay Music (free licence, no credit needed), Kenney (CC0), FreePD (public domain). incompetech is CC-BY, so it would need a credit line. Plan: one upbeat track for levels 3–5, a tense one for 9–10, a boss track.

### Next
Levels 3–10 together (you describe → I build mechanics → you paint → I review → you commit). New enemies: bat, hedgehog, falling platform, arrow trap, boss.
