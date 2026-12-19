# Phase 9 – Chapter 2, part 2: The Forgotten Castle (levels 41–50)

The design brief's direction for 41–50: investigate the castle, unmask the messenger and Lord Shade, and defeat the Puppet King. The level details were improvised to fit that brief.

## Story flow
| When | Film / moment |
|---|---|
| After Captain Cluck | `ch2_feathers_truth` now leads straight into level 41 ("NEXT: THE FORGOTTEN CASTLE"). |
| Levels 41–47 | Pip's clues: your footprints in the armory, a torn page about the Sun Crystal, Krishku's feathers, and the messenger smiling at the top of the tower. |
| Before level 48 (first time) | **Film 04 – The Messenger's Secret** (`ch2_messenger_secret`). The messenger crossfades into the Hollow Hero, and Lord Shade appears: "Every monster you defeat makes my magic stronger." |
| Levels 48–49 | Movi learns he can break Shade's links: smash the purple crystals. |
| Before level 50 | `ch2_puppet_rises`: Shade's strings lift the golden statue. |
| After level 50 | `ch2_strings_cut`: the strings snap, one link is broken, Shade: "the Sun Crystal is still MINE." Goes to level select until 51–60 exist. |

## New enemies and mechanics
| Thing | Debut | Behaviour | Counter |
|---|---|---|---|
| Rust Guard | 41 | Empty armour (2 HP), turns to face you, shield blocks hits from the front | Stomp it, or hit it from behind |
| Candle Wisp | 42 | Drifts slowly towards you | Strike it first |
| Fast arrow traps | 43 | 240 px/s arrows (existing traps) | Learn the rhythm |
| Kitchen barrels | 46 | Hay-bale spawner with a barrel texture (`bale_texture`) | Jump them |
| Shade crystal + barrier | 48 | Purple wall blocks the path; its crystal (2 hits) opens every barrier with the same `link` | Hit the crystal (sometimes on a ledge) |

## Levels
| # | Name | Focus | Difficulty |
|---|---|---|---|
| 41 | Castle Gates | Rust Guards | 3/10 |
| 42 | The Great Hall | Candle Wisps + crushers | 4/10 |
| 43 | The Armory | Fast arrow traps | 5/10 |
| 44 | The Royal Library | Climbing (ladders, cliffs, shafts) | 5/10 |
| 45 | Throne Corridor | Crumbling floors | 6/10 |
| 46 | Royal Kitchens | Rolling barrels | 6/10 |
| 47 | The Tower Stairs | Long climb, story peak | 7/10 |
| 48 | Shade's Crystals | Crystal barriers | 7/10 |
| 49 | Hall of Echoes | Everything + 4 barriers | 8/10 |
| 50 | The Puppet King | Boss | 9/10 |

The castle look is the valley turning dusky purple, with grey-tinted stone. Every level has checkpoints, a Pip story moment and a secret area, and all passed the fair-jump check.

## The Puppet King (`puppet_king.gd`)
- 9 HP. He **can't be hurt while Shade's strings hold**. Each string ends in a crystal on one of the three perches.
- Break a crystal and he collapses, dazed, for 4.5 s. Deal 3 hits and he gets back up; the next string means 3 more.
- With all strings cut, he stays dazed until beaten.
- Touching him hurts unless you stomp him while he's dazed.
- **Attacks:**
  - Sceptre Slam (shockwaves both ways);
  - Falling Stones (shadows mark where they land);
  - Royal Orbs (3 aimed purple flames);
  - Puppet Leap.
- He gets 15% faster per string cut. Every attack has a warning flash.

## Files
- **New:**
  - scripts: `rust_guard`, `candle_wisp`, `shade_crystal`, `shade_barrier`, `falling_stone`, `puppet_king`, and 3 `cutscene_ch2_*`;
  - their scenes;
  - sprites: `rust_guard`, `candle_wisp`, `shade_crystal`, `shade_barrier`, `barrel`, `stone`, `puppet_king`, `lord_shade`;
  - levels `level_41`–`level_50`.
- **Changed:** `level_manager.gd` (levels, films), `hay_spawner.gd` (`bale_texture`), `cutscene_ch2_feathers_truth.gd` (leads into level 41).
- **Build:** `_backup/build_p12.py` + `build_p12_b.py`, art in `_backup/p12_art/art2.py`.

## Tested (Godot 4.8)
- All 10 levels load and every level passed the fair-jump check.
- Crystal → barrier opens. Rust Guard blocks front hits and takes back hits.
- Puppet King: immune before a string is cut; strings → daze → damage → back up; final defeat → film → level select.
- Film 04 → level 48. The boss arena and crystal barriers were checked on iPhone, iPad and Mac.
