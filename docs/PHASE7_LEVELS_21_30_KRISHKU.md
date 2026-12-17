# Phase 7 – Levels 21–30 and the final boss, Krishku

World 1 (Greenlands) now has 30 levels. Levels 21–30 are long (≈200–300 tiles) and much harder.

## Story
| When | Film |
|---|---|
| Before level 21 | `intro_level21` – wounded villagers ask Movi to defeat **Krishku, the World Conqueror** |
| After level 29 | `rally_level29` – "time to reclaim our land!"; villagers send Movi as their champion; GO TO SHOP / FIGHT! |
| Before level 30 | `pre_boss_krishku` – Krishku rises out of the lava |
| After victory | `victory_krishku` – the village is rebuilt with medieval stone houses and towers, +25,000 coins, a messenger from the **Grasslands Kingdom** asks for help, "to be continued", then world select |

## New enemies and hazards
| Thing | Scene | Behaviour |
|---|---|---|
| Bomber | `bomber.tscn` | Chases Movi when close, lights a 0.8 s fuse, explodes (radius 34). Stomp or hit it first. |
| Bomb bat | `bombat.tscn` | Flies high up and drops bombs when Movi is below. |
| Brute | `brute.tscn` | 3 HP; charges at 170 px/s when Movi is level with it; rests 1.4 s after a charge. |
| Arrow wheel | `arrow_wheel.tscn` | Spins and fires 8 arrows in all directions (only while on screen). |
| Fast arrow traps | `arrow_trap.gd` `arrow_speed` | 240 px/s in levels 21–30 (old levels stay 150). |
| Lava | `lava.tscn` | Like spikes, with `count` = width in tiles. |
| Lava geyser | `geyser.tscn` | Bubbles for 0.8 s (warning), then erupts for 1 s. |
| Aggressive old enemies | – | Slimes at speed 95, beetles 75, spitters fire every 1.6 s. |

## Secret chest (level 30)
After the second checkpoint there is a 2-wide **pit that looks deadly but isn't**. Drop in: the right-hand wall is fake earth that hides a tunnel with coins and a golden chest. The chest gives **+25,000 coins** and unlocks the first character you don't own yet (Rogue → Mage → Ranger). It only works once (`SaveData.secret_chest_found`). A ladder leads back up.

## Krishku (`krishku.gd`)
- 20 HP; phase 2 below half HP (faster, more lava balls, triple geysers, quicker attacks).
- Attacks: lava balls, geysers under Movi, mini minions (bomber/beetle/brute), a swarm of 4 chasing bats, charge.
- **Adaptive AI:** every 7 s it reads the player's style:
  - jumping a lot → anti-air (bats, geysers);
  - keeping away → pressure (lava balls, charge);
  - fighting up close → crowd (minions).

  It also learns per attack: an attack that costs a heart gets used more, and one that gets dodged is used less. A banner shows when it adapts.
- **Apples:** every 18–24 s it drops 3 apples and walks to eat them. Each apple heals 15% (45% for all three). Movi can grab them first (+1 heart each).
- Victory: +25,000 coins, unlocks World 2, then the victory film.

## Files
- **New:**
  - scripts: bomb, bomber, bombat, brute, explosion, arrow_wheel, lava, geyser, secret_chest, krishku, and 4 `cutscene_*` scripts;
  - the matching scenes;
  - sprites: bomber, bombat, brute, arrow_wheel, lava, chest, krishku;
  - levels `level_21`–`level_30`.
- **Changed:**
  - `arrow.gd` (any direction + speed), `arrow_trap.gd` (arrow_speed), `bat.gd` (chase);
  - `level_manager.gd` (30 levels, films, +25k);
  - `save_data.gd` (secret_chest_found), `cutscene_shop_prompt.gd` (works for any boss).
- Build script: `_backup/build_p7.py` (needs build_p5c.py, build_p6c.py and reach.py beside it).

## Checks done (Godot 4.8)
- All 30 levels load.
- Reachability check: levels 21–30 can all be finished with normal and double jumps.
- Bomber explodes and costs a heart.
- Chest gives 25k plus a character.
- Krishku adapts, eats apples (+3 HP each) and dies, leading to the victory film with +25k.
- All 4 films run on phone, tablet and PC shapes.
