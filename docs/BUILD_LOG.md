# Movi Build Log

Last updated: 1 Dec 2026 · Live version (editable, with comments): https://claude.ai/artifact/2LmRKbBrGT99zzc6TcLd8Z

## Where Movi stands

Phases 0–4 and Phase 5 Part 1 are done: Movi now has double jump, stompable enemies, lives, checkpoints, a timer and 3 stars per level. Next is Part 2, where you build levels 3–10 yourself.

| Phase | Status | What it gave the game |
| --- | --- | --- |
| 0 Setup | Done | Godot 4.7, assets, Git and GitHub |
| 1 Tutorial rebuild | Done | Player, tiles, coins, killzone, platforms, slime, score |
| 2 Mobile | Done | Touch buttons, screen scaling, web build on itch.io |
| 3 Sound | Done | Music + sound effects through Music/SFX buses |
| 4 Menus & levels | Done | Level system, saving, main menu, level select, HUD, pause, settings |
| 5 Part 1 Polish | Done | Movement feel, enemies, lives, checkpoints, juice, stars |
| 5 Part 2 Levels 3–10 | Next (you) | Your own level designs |
| After level 10 | Planned | Skins shop |
| 6 Release | Planned | Splash, Windows + Android builds, v1.0 |

**To try this update:** in Godot, Project → Reload Current Project (click Don't Save), then F5. Check:

- [ ] Tap jump for a small hop, hold it for a high jump
- [ ] Jump again in the air: the knight does a roll (double jump)
- [ ] Run off a ledge and jump a moment later: it still works (coyote time)
- [ ] Land on a slime to squash it and bounce; touching it from the side hurts
- [ ] The purple slime near the end of level 2 is faster and turns at ledges
- [ ] Reach the green checkpoint in level 2, die, and you come back there
- [ ] Lose all 3 hearts: Game Over screen with Retry
- [ ] Finish a level: stars pop in, with your time and a best-time note
- [ ] Level select shows stars and best times; the main menu shows total stars
- [ ] The touch buttons no longer appear on your PC

## Project map

![Movi project map](project_map.png)

Read it top down: menus call `LevelManager.start_level()` to load a level; inside a level, the player reports deaths to LevelManager and the goal reports results to SaveData. Anything that must survive a reload (music, lives, checkpoint, progress, settings) lives in an autoload.

## Phases 0–4 recap

Each phase added one layer; nothing later had to be torn out, because the early choices (Input Map actions, audio buses, a level template) were made with mobile and menus in mind.

**Phase 0 — Setup**

1. Installed Godot 4.7 (Standard) and downloaded the free Brackeys Platformer Bundle (CC0).
2. Project created with Git metadata; folders `assets/`, `scenes/`, `scripts/`.
3. Texture filter **Nearest** (sharp pixel art), stretch **canvas_items / expand** (fits any screen), **landscape**.
4. Repo on GitHub (`TownMax/MoviTheGame`). The project lives in `C:\Projects\MoviTheGame`, outside OneDrive, after the October Git cleanup.

**Phase 1 — Rebuilding the tutorial**

1. **Input Map** actions `move_left`, `move_right`, `jump`: code asks for actions, never keys, so touch buttons work later.
2. **Player** = CharacterBody2D + AnimatedSprite2D + CollisionShape2D; movement in `_physics_process` (fixed 60 ticks/s).
3. **Tiles** with TileMapLayer and a shared `world_tileset.tres`; collision via a physics layer.
4. **Coins** = Area2D + `body_entered` signal; **collision layers** World (1) and Player (2) so coins only notice the player.
5. **Killzone**, **moving platforms** (AnimatableBody2D + AnimationPlayer, one-way collision), **slime** with RayCast2D wall feelers, **score** in a GameManager node.

**Phase 2 — Mobile**

1. TouchControls scene: a CanvasLayer with LeftPad and RightPad (anchored to the bottom corners) holding TouchScreenButtons that press the same Input Map actions.
2. Renderer switched to Compatibility; **web export** uploaded to itch.io to play on iPhone. A web build must be served (itch.io or Godot's Run in Browser), not opened as a file.

**Phase 3 — Sound**

1. Audio buses **Music** and **SFX** under Master.
2. `AudioManager` **autoload** scene: lives outside levels, so music keeps playing across restarts; any script calls `AudioManager.play_sfx("coin")`. Lesson: an autoload with child nodes must point at the `.tscn`, not the `.gd`.

**Phase 4 — Levels, saving, menus**

1. `level_01`, `level_02` and `level_template` in `scenes/levels/`; the camera script stops at the level's edges so the grey area never shows.
2. **LevelManager** autoload: the list of levels and which one you're on. **SaveData** autoload: progress saved to `user://save.cfg`.
3. **Goal** at the end of each level; **Level Complete** screen that pauses the game.
4. **Main menu**, **level select** (buttons made by code, locked levels greyed out), **HUD**, **pause menu** (Esc or II), **settings** with volume sliders saved to `user://settings.cfg`.
5. One **UI theme** (`assets/ui_theme.tres`) styles every button, label, panel and slider; an animated **menu background** scene sits behind the menus.

## Phase 5 Part 1 explained

Part 1 changed how the game feels, added a reason to replay levels (stars and best times), and made dying fair (hearts and checkpoints). Every change was tested in Godot 4.7.2; the previous files are in `_backup/before_phase5/`.

### 5.0 Touch buttons hidden on PC

- **Problem:** "Emulate Touch From Mouse" makes Godot think the PC has a touchscreen, so *Touchscreen Only* buttons still showed.
- **Fix:** `touch_controls.gd` on TouchControls shows the buttons only on phones and tablets, including phone browsers (`mobile`, `web_android`, `web_ios` feature tags).
- **To test touch on PC:** click TouchControls and tick **Show On Pc** in the Inspector.

### 5.1 Movement feel (`scripts/player.gd`, rewritten)

Split into small functions, each doing one job, called in order every physics tick:

1. `_apply_gravity` — falls **1.5× faster** than it rises, with a top fall speed. Snappy instead of floaty.
2. `_handle_jump` — three standard platformer tricks:
    - **Coyote time** (0.1 s): you can still jump just after running off a ledge.
    - **Jump buffer** (0.12 s): pressing jump just *before* landing still jumps when you land.
    - **Variable height**: letting go early keeps only 45% of the upward speed, so tap = hop, hold = high jump.
3. `_jump` — first jump from the ground; the second, in the air, is the **double jump** with the **roll** animation. Running off a ledge uses up the ground jump.
4. `_handle_run` — speed builds up and slows down with `move_toward` (acceleration, friction, weaker steering in the air).
5. `_check_landing` — a **dust puff** (CPUParticles2D `Dust` in `player.tscn`) on jump and landing.
6. `_update_animation` — `idle`, `run`, `rise`, `fall`, `jump` (roll, double jump only) and `death`.

### 5.2 Enemies (`scripts/slime.gd`, `scenes/slime.tscn`, `scenes/purple_slime.tscn`)

- **Stomping:** the slime's Killzone was replaced by **Hitbox** (the body) and **StompZone** (just above). Falling onto the slime squashes it and you **bounce** with your double jump refreshed. Any other touch calls `die()` on you.
- **Why two areas:** the slime is only 9 px tall, so a falling player was already on the ground by the time Godot reported the overlap. The StompZone catches you a few pixels earlier.
- **Ledge detection:** `FloorCheckRight` / `FloorCheckLeft` rays point down ahead of the slime; no floor = turn around.
- **Purple slime:** an *inherited scene* with purple frames and `speed = 100` (green is 60). `speed` is an `@export`.

### 5.3 Death, lives, checkpoints

- **`die()` lives on the player.** Killzones and slimes only call `body.die()`. The player plays sound, vibration, death animation, screen shake and slow motion, then tells LevelManager.
- **Lives (3 hearts)** live in `LevelManager` because the level is rebuilt on every death. At zero, **Game Over** (`scenes/ui/game_over.tscn`) opens.
- **Checkpoints** (`scenes/checkpoint.tscn`): grey flag → green when touched; stores its position in `LevelManager.checkpoint`; the player respawns there.
- **Fresh attempt vs respawn:** `start_level()` resets hearts, checkpoint and timer; a death only reloads the scene.

### 5.4 Juice and replay value

- **Animated goal flag** and **checkpoint flag** drawn for Movi (`assets/sprites/flag.png`, `checkpoint.png`).
- **Coin sparkle**, **screen shake** on death (`shake()` in `level_camera.gd`), **vibration** on phones with a switch in Settings.
- **Timer + 3 stars per level:** ★ finish, ★ every coin, ★ beat the **par time** (`PAR_TIMES` in `level_manager.gd`). Best stars and times are saved.
- **Level Complete** shows stars, coins, time, "New best time!" and the par time. **Level select** shows stars and best times; the **main menu** shows totals.

## Tuning cheat sheet

| To make Movi… | Change | File | Now |
| --- | --- | --- | --- |
| Run faster | `SPEED` up | player.gd | 110 |
| Feel heavier / slidier | `ACCELERATION` and `FRICTION` down | player.gd | 1000 / 1200 |
| Jump higher | `JUMP_VELOCITY` more negative | player.gd | -280 |
| Make short hops shorter | `JUMP_CUT` down | player.gd | 0.45 |
| Fall faster (less floaty) | `FALL_GRAVITY` up | player.gd | 1.5 |
| Be more forgiving at ledges | `COYOTE_TIME` up | player.gd | 0.1 s |
| Allow a triple jump | `MAX_JUMPS` to 3 | player.gd | 2 |
| Bounce higher off enemies | `STOMP_BOUNCE` more negative | player.gd | -230 |
| Make one slime faster | its **Speed** in the Inspector | slime.gd | 60 / 100 |
| Give more lives | `START_LIVES` | level_manager.gd | 3 |
| Make the 3rd star easier | `PAR_TIMES` entry | level_manager.gd | 25, 40 s |

Settle `JUMP_VELOCITY` and `SPEED` before building levels 3–10.

## How to build a new level

1. Duplicate `scenes/levels/level_template.tscn` → `level_03.tscn`.
2. Paint **World**; keep the ground at least 4 rows deep.
3. Move **Player** to the start and **Goal** to the end.
4. Put coins inside the **coins** node.
5. Add slimes, platforms and, in longer levels, a checkpoint halfway.
6. Add the path to `LEVELS` and a par time to `PAR_TIMES` in `scripts/level_manager.gd`.
7. Play it from the menu, not with F6.
8. Par time = your best clean run + about 20%.
9. Test on PC, then on your phone through itch.io.
10. Commit: `Add level 03`.

Each level teaches one idea, then tests it.

## What keeps players playing

| Loop | Time scale | In Movi now | Planned |
| --- | --- | --- | --- |
| Core | seconds | Coyote time, buffer, double jump, stomp, particles, fast respawn | Polish as levels grow |
| Level | minutes | 3 stars, best times, checkpoints | Hidden gem per level |
| Progression | hours | Level unlocks, star and coin totals | Bonus levels unlocked by stars |
| Meta | days | Coins saved | Skins shop; daily challenge |
| Competitive | ongoing | Best time per level | Speedrun mode; online leaderboard |

Design each level with an easy main route, a harder coin route, and a shortcut for speedrunners. Avoid energy timers and pay-to-skip.

## Enemy ideas

| Enemy | Behaviour | Beat it by | Level |
| --- | --- | --- | --- |
| Green slime | Patrols | Stomp | 1–2 (done) |
| Purple slime | Faster patrol | Stomp with timing | 2 (done) |
| Spikes | Static hazard | Avoid | 3–4 |
| Bat | Flies in a wave | Stomp mid-air | 4–5 |
| Spiky hedgehog | Can't be stomped | Avoid | 5–6 |
| Falling platform | Drops after landing | Keep moving | 6–7 |
| Arrow trap | Shoots on a rhythm | Read the rhythm | 7–8 |
| Boss slime | Needs 3 stomps | Stomp three times | 10 |

## Lessons learned

| Lesson | Where it bit us |
| --- | --- |
| Indentation decides which block a line belongs to | `move_and_slide()` inside `else` froze the knight |
| Node names in `$Path` must match exactly | `"CollionShape2D"` typo; raycasts nested in Killzone |
| Fix the first red error first | Later errors were side effects |
| Never keep a Git repo in OneDrive; never force-push | Duplicate `-Augustinho` files |
| Read `git status` before every commit | Junk files got committed |
| Autoload with children → point at the `.tscn` | AudioManager "Node not found" |
| A focused button also reacts to Space | Pause button Focus Mode: None |
| Web builds must be served | "Failed to fetch" |
| Areas report overlaps a frame late | Stomp counted as side hit; fixed with StompZone |

## Credits and sources

- [Brackeys' Platformer Bundle](https://brackeysgames.itch.io/brackeys-platformer-bundle) — art, sounds, font (CC0)
- [Kenney Mobile Controls](https://kenney.nl/assets/mobile-controls) — touch buttons (CC0)
- [How Celeste Was Designed With Speedrunning in Mind](https://www.usgamer.net/articles/how-celeste-was-designed-with-speedrunning-in-mind)
- [Casual Game Loops Explained](https://gdevelop.io/blog/casual-game-loops)
- [Finding replayability](https://itch.io/blog/524147/finding-replayability)

---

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
