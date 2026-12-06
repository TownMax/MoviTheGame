# Movi – Batch 3: Levels 11–20, ladders, ? boxes, new enemies, Toad Baron (2026-12-06)

Script: `_backup/build_p6c.py` (backup in `_backup/before_p6c/`). It reuses the level builder in `_backup/build_p5c.py`.

## Audit (done before applying)
- **Load test:** all 20 levels, the tutorial, all 7 films and every menu loaded and ran with **no script errors**.
- **Gameplay tests (all passed):** ladder climb + step off, ? box prize, beetle needs 2 hits, spitter shoots, Toad Baron defeat → victory film, Level 19 → shop prompt → shop → back → boss intro.
- **Screen test:** every key screen on **iPhone (19.5:9), Android (20:9 and 21:9), tablet (16:10), iPad (4:3) and PC (16:9)**. Three problems were found and fixed:
  1. Long film captions overflowed their box → captions now grow upwards (`cutscene_base.gd`).
  2. The boss health bar touched the sword button on iPad → boss bars moved to the **top centre**, under the timer (both bosses).
  3. Level select was too tall on 16:9 → Back and Tutorial now sit side by side; level cards are a little shorter.

## World structure
- Each world now has **30 levels** (`LevelManager.LEVELS_PER_WORLD`), with a boss every 10 (levels 10, 20, 30).
- Greenlands currently has levels 1–20. **The next world opens after the world's final boss (level 30)** or by paying coins.
- `beaten_bosses` now stores boss **level numbers**.
- **Level select** has pages: "< Levels 1–10 >" / "< Levels 11–20 >".

## New pieces
| Piece | Files | How it works |
|---|---|---|
| **Ladder** | `ladder.tscn/.gd`, `ladder.png` | Set **Height** (tiles) in the Inspector; origin = top-left. Climb with **W/S or ↑/↓** (phone: joystick up/down), jump to let go, step sideways off the top. |
| **? Mystery box** | `mystery_box.tscn/.gd`, `mystery_box.png` | Bump it from below or hit it with any weapon: a random **10–30 coins** go straight into your bank, with a "+N coins" pop-up. It turns brown when empty. |
| **Beetle** | `beetle.tscn/.gd`, `beetle.png` | Armoured walker, faster than a slime, takes **2 hits** (stomp or weapon). |
| **Thorn plant (Spitter)** | `spitter.tscn/.gd`, `spitter.png` | Stays put, faces Movi, spits seeds in an arc when he's within ~190 px. Stomp or slash it; the sword can pop seeds. |
| **Toad Baron (boss, level 20)** | `toad_boss.tscn/.gd`, `toad.png`, `gas_cloud.tscn/.gd` | 6 hits. Leaps at Movi (screen shake), puffs **poison gas clouds** that hurt; every second puff **releases a slime**. It gets faster as it's hurt. |
| Climbing | `player.gd` (`_handle_climb`) | `ladders` counter + `climbing` state. |

## Levels 11–20
| # | Name | New / main idea |
|---|---|---|
| 11 | Return to the Village | ? boxes, beetles, village coins along the path, first ladder shortcut |
| 12 | Beetle Bridge | beetles + falling platforms over voids |
| 13 | Ladder Cliffs | climb up / down cliffs, arrow trap on a cliff top |
| 14 | Thorn Garden | spitters everywhere + spikes, a spitter on a cliff |
| 15 | Crusher Caves | crusher corridors, closing spike walls, a ladder up |
| 16 | Sky Steps | falling platforms climbing high, ladders down, bats |
| 17 | Arrow Fortress | many arrow traps (low + head height), crushers |
| 18 | Mixed Mayhem | everything at once |
| 19 | The Long March | long, 2 checkpoints, all hazards |
| 20 | Toad Baron | hazard run, then the boss arena |
Every level has a secret tunnel, coins and a goal. The par times are in `PAR_TIMES`.

## Story films
| When | File | What happens |
|---|---|---|
| Before level 11 (first time) | `cutscenes/intro_level11` | Movi returns to a cheering village, glimpses beetles, thorn plants and a giant toad shadow. "We're still in tough times… but we WILL get through this!" Chief: "Will you manage? The merchant's shop has better weapons… and we'll leave coins on the path for you!" → **LEVEL 11 – Return to the Village** |
| After level 19 | `cutscenes/shop_prompt` | Movi senses the next boss: "Will I manage this one? Maybe it's a good time to visit the shop…" Then **GO TO SHOP** / **CONTINUE**. The shop's Back button then goes straight to the boss. |
| Before level 20 | `cutscenes/pre_boss_toad` | Green swamp air, the Toad Baron rises: "You might have defeated the Slime King… but ME? You'll never free the Greenlands of us!" It belches gas and slimes pop out → **BOSS: TOAD BARON** |
| After level 20 | `cutscenes/victory_toad` | The toad wheezes and bursts, its slimes flee, VICTORY, Movi on the hill: "The Greenlands are almost free… just a little bit more to go!" → "LEVEL 21 – COMING SOON" |
- The King Slime victory film now says **"LEVEL 11 UNLOCKED!"** instead of unlocking the next world.
- Film tables in `LevelManager`: `STORY_BEFORE`, `BOSS_INTRO`, `BOSS_VICTORY`, `STORY_AFTER`. Add an entry to give any level a film.

## Next phases
1. **Levels 21–30 + the final Greenlands boss (level 30).** New enemies, the hidden **character mystery box** in the boss level (find it → free character + **25,000 coins**), the boss intro/victory films, then Sunnyvale Sands unlocks. *Send me your film ideas for levels 21, 29 and 30 when you're ready.*
2. **Music pass:** a calm track, an action track and a boss track (CC0 sources).
3. **World 2 – Sunnyvale Sands:** desert tileset recolour, 30 levels, 3 new bosses, intro film.
4. **Retention extras:** achievements, a daily challenge, hidden gems → bonus level.
5. **Phase 6 release:** custom splash screen, Windows + Android builds, v1.0 on itch.io (+ a GitHub release).
6. **Wrap-up:** the Q&A session, then plan your next game.
