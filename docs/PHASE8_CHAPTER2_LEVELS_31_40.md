# Phase 8 – Chapter 2: The Grasslands Kingdom (levels 31–40)

Built from `Movi_Chapter_2_Design_Brief.pdf`. World 2 replaces the old "Sunnyvale Sands" placeholder. It opens after Krishku, or when bought for 30,000 coins in world select.

## Story
| When | Film | What happens |
|---|---|---|
| Before 31 | `ch2_arrival` | Villagers call Movi the crystal thief, a dark copy of the hero runs past, and Pip crash-lands in. |
| In levels | Pip + hint signs | Pip pops up in every level with the next clue (the thief, purple sparkles, the copy fleeing to the castle). |
| Before 40 | `ch2_royal_guardian` | Captain Cluck blocks the castle gate, purple smoke around him. |
| After 40 | `ch2_feathers_truth` | Cluck is freed: "They looked exactly like you… someone inside the castle is behind this." |

Captions say "Movi". The game swaps in the chosen hero's name, and the "dark copy" is the chosen hero tinted purple.

## New enemies
| Enemy | Debut | Behaviour | Beat it |
|---|---|---|---|
| Rumble Root | 31 | Marches back and forth | Stomp / sword |
| Loop Moth | 32 | Figure-eight flight | Stomp / sword / avoid |
| Spring Bun | 34 | Crouches (warning), then leaps at you | Hit it after it lands |
| Seed Spitter | 35 | Puffs its cheeks, then spits a seed left | Jump the seed, attack |
| Diggy | 37 | Tunnels towards you (dirt trail) and pops up | Only hittable above ground |
| Puff Cloud | 38 | Rests, inflates, blows you away | Stomp / sword |

Every Chapter 2 monster releases purple sparkles when beaten, as a clue to the mystery.

## New hazards
- **Wind gusts:** blow on and off and push the player sideways. `player.wind_push` is set each frame.
- **Hay bales:** roll left from a hay pile, fall into pits and break on walls. Jump them.
- **Crumbling bridges:** shake, fall and respawn after 3 s (reuses `falling_platform.gd`).

## Levels
| # | Name | Built around | Difficulty |
|---|---|---|---|
| 31 | Welcome to Trouble | Rumble Roots | 2/10 |
| 32 | Butterfly Meadows | Loop Moths | 3/10 |
| 33 | Winds of Trouble | Wind gusts (headwind gaps, tailwind long jump) | 4/10 |
| 34 | Bunny Business | Spring Buns | 4/10 |
| 35 | Sunflower Showdown | Seed Spitters | 5/10 |
| 36 | Hay Day | Hay bales | 5/10 |
| 37 | Digging for Answers | Diggy | 6/10 |
| 38 | Cloudy with Trouble | Puff Clouds + wind | 7/10 |
| 39 | The Broken Road | Crumbling bridges over spike pits | 8/10 |
| 40 | Fowl Play | Captain Cluck | 9/10 |

Each level introduces its mechanic in a safe spot first, then mixes it with earlier ones. Each has checkpoints, a secret area and a Pip story moment. The skies turn more purple as you near the castle.

## Captain Cluck (`captain_cluck.gd`)
- 12 HP, with a phase change at 6.
- **Attacks:**
  - Chicken Charge (scrapes twice, then dizzy at the wall);
  - Feather Fury (3 feathers in a spread, jump the low one);
  - Royal Belly Slam (shockwaves both ways, then dizzy);
  - Egg Panic (3 eggs land on purple marks and burst).
- Every attack has a 0.6–0.8 s warning flash, and the dizzy window lasts 1.5 s.
- **Phase 1:** the golden shield blocks hits from the front. Hit him from behind, or while he's dizzy.
- **Phase 2:** at half HP the shield breaks ("Wait! Why am I fighting you?!" then "OH NO! IT'S HAPPENING AGAIN!"). He's 30% faster and sometimes stuns himself fighting the magic.
- **Defeat:** the purple magic leaves him and he falls over. He's freed, not killed.
- All four heroes can hurt him with normal attacks.

## Look and screens
- The Grasslands valley (from the GPT panorama, mirrored so it loops with no seam) sits behind every level. `backdrop_fit.gd` scales it to the screen height, so it fills the sky on phones, iPads and Macs alike.
- Ground has a golden tint.
- Checked on iPhone, Android tablet / iPad and Mac screen shapes.

## Files
- **New:**
  - scripts: `rumble_root`, `loop_moth`, `spring_bun`, `seed_spitter`, `diggy`, `puff_cloud`, `wind_gust`, `hay_bale`, `hay_spawner`, `captain_cluck`, `cluck_egg`, `shockwave`, `backdrop_fit`, and 3 `cutscene_ch2_*`;
  - their scenes, plus `crumble_bridge.tscn` and `pip_npc.tscn`;
  - sprites and `bg_grasslands.png`;
  - levels `level_31`–`level_40`.
- **Changed:** `player.gd` (wind push), `level_manager.gd` (World 2, films), `level_select.gd` (a bought world opens its first level).
- **Build:** `_backup/build_p11.py` + `build_p11_b.py`, art in `_backup/p11_art/art.py`.
