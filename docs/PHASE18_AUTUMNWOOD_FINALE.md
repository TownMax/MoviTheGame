# Phase 18: Autumnwood (the final world), the finale, end credits, harder Frostpeak

Built from the design bible "Autumnwood — The Last Light". This phase finishes Movi & Friends' first adventure.

## Worlds now
| # | World | Levels | Bosses |
|---|-------|--------|--------|
| 1 | Greenlands | 1–30 | King Slime, Toad Baron, Krishku |
| 2 | Frostpeak | 31–60 | Captain Cluck, The Puppet King, The Hollow Hero |
| 3 | **Autumnwood** (final) | **61–90** | **Amber Warden, Threadkeeper, Lord Shade** |

Autumnwood opens after the Hollow Hero (or by paying, like the other worlds).

## The Autumnwood look
- `assets/autumn_tileset.tres` / `autumn_tileset.png`: the Brackeys tileset recolored, with fallen leaves on red earth and orange trees. Same layout and collisions.
- `bg_autumnwood.png`: a sunset forest with purple hills and round autumn trees. Leaves fall in every level.

## Six new mechanics
| Mechanic | Files | How it works |
|---|---|---|
| Leaf ferries | `leaf_ferry.*` | A leaf carries Movi across creeks and pauses at each end. Speed per third of the world: 70 → 80 → 90 px/s. |
| Timed switch + root gate | `timed_switch.*`, `timed_gate.*` | Hit the switch with your sword and the gate opens for 8 → 7 → 6 s, with a countdown and flashing at the end. It never closes on top of Movi. |
| Collapsing trees | crumbling bridges | They break after 0.95 → 0.8 → 0.7 s. |
| Swinging logs | `swing_log.*` | Logs swing ±50° on a rope. Ride them and jump off at the right moment. |
| Lantern darkness | `dark_zone.*` | The forest goes dark and Pip's lantern lights the way. Every hazard in the dark glows softly, so nothing is hidden. |
| Leaf updrafts | `updraft.*` | Rising leaves lift Movi up to high ledges. From level 71 on they switch on and off. They replace the "gravity pockets" from the bible, which the bible itself allowed. |

## Routes and coin stashes
- Every Autumnwood level has an **upper route** (ladder plus high ledges) and/or an **underground route** (drop through a hole, run the tunnel, climb out). Some are forced: a rock wall leaves only the tunnel, or a spike pit leaves only the high road.
- **Hidden coin stashes** (`coin_stash.*`) pay 30 / 40 / 50 coins **once per save** and are saved in `SaveData.stashes_found`.
- Frostpeak 41–59 got a stash on a high ledge too (25–45 coins).
- Every level 31–90 passes the reachability check: the goal and every stash can be reached with double jump.

## Bosses (`phase_boss.gd` is the shared base)
Each boss has three phases. Every attack has a warning, only one attack runs at a time, and the same attack never comes 3 times in a row. Between phases there's a 1.2 s breather and a heart drops. Each opening allows at most 5 hits.
- **Amber Warden (70)**, 26 HP. Root sweeps, falling seeds, an anchor lock (2 crystals on the ledges), branch slams, twin sweeps and root eruptions. Reward: 90 coins.
- **Threadkeeper (80)**, 36 HP. Needle volleys: arrows in the high lane mean stay down, low lane means jump. Thread dash, a relay shield (2 crystals) with team lines, loom gates, puppet adds, unravel. Reward: 120 coins.
- **Lord Shade (90)**, 48 HP. Shadow lunges, string rain (two safe lanes), a binding web (3 crystals, with Zara, DZ and Lira helping), crossfire, eclipse (darkness with gold safe lanes) and last command. At 0 HP comes the team finale: break the final anchor. Reward: 200 coins.

## Frostpeak is harder
- Levels 40–60 have faster arrows (190–205 px/s), arrow wheels, rolling hazards (140–150 px/s), crushers, crumbling bridges and wind.
- Extra bats appear, and from level 51 also rust guards.
- **Puppet King**: 14 HP (was 9), and every attack is faster.
- **Hollow Hero**: rebuilt with 3 phases and 30 HP. Phase 1: lunge and jump slash. Phase 2: dash, fire burst and glide dive. Phase 3: shadow echoes and a double lunge.

## Story films (exact captions from the design bible)
| Film | When |
|---|---|
| F01 `aw_arrival` | first time entering Autumnwood (level 61) |
| F02 `aw_rescue` | before level 66 (once) |
| F03 `aw_warden_intro` / F04 `aw_warden_freed` | before / after boss 70 |
| F05 `aw_truth` | before level 76 (once) |
| F06 `aw_keeper_intro` / F07 `aw_keeper_down` | before / after boss 80 |
| F08 `aw_promise` | before level 86 (once) |
| F09 `aw_shade_intro` | before boss 90 |
| F10 `aw_finale` | after boss 90: 56 s, then the end credits |

## End credits (`scenes/ui/credits.tscn`, `scripts/credits.gd`)
- Cards appear one at a time over the three worlds, with the heroes and Pip walking along the bottom.
- The credits song (`assets/music/credits_theme.mp3`, "Upbeat" by HitsLab) plays **alone**: the menu music is paused. It plays for **1:15**, then fades out.
- After the cards come the **thank-you note** (F11), then the **teaser** (F12, "More adventures are coming... watch out for updates and a sequel!"), then THE END and back to the main menu.
- The main menu has a new **Credits** button.
- The credits text comes from `docs/CREDITS.md`. To change a name, edit the `CARDS` list at the top of `scripts/credits.gd`.

## Economy
Every shop price was doubled:
- **Heroes:** 1,000 / 1,600 / 2,400 coins.
- **Weapons:** 600 / 900 / 1,200 coins.
- **Upgrades:** doubled.
- **Heart containers:** 3,000 / 6,000 coins.

Note: the Greenlands finale bonus and the secret chest still give 25,000 coins each, which is enough to buy most of the shop.

## Tools
`_backup/build_p18a.py` … `build_p18e.py` (+ `b18_common.py`) rebuild everything from the pre-Phase-18 project, in the order a, c, b, d, e. The first argument is the project folder, the second is the credits mp3. Backup of the changed files: `_backup/before_p18.zip`.

## Phase 18b additions
- **Memory Road (level 89) and the approach to level 90** blend all three worlds. Each starts on Greenlands grass under the Brackeys sky, crosses Frostpeak snow with snowballs, wind and rust guards, then ends in Autumnwood. The tiles, backdrop and weather change as you run (`scripts/memory_zones.gd`, plus three skin layers over an invisible World layer). Pip remembers each world.
- **Credits** now include a personal message from Kazibwe Augustine Maxwell to game dev, SWE and AI students, and a thank-you to the fans. The song plays for **1:25**, then fades.
- **Trailer song:** the credits song ("Upbeat" by HitsLab, from Pixabay, free to use under the Pixabay license) is also the trailer song. Credit it as Pixabay, not NCS.
- **Economy:** heroes cost **Zara 1,000 / DZ 2,500 / Lira 4,500**. A good playthrough earns about 1,400 coins by the end of Greenlands, 6,000 by the end of Frostpeak and 11,000 by the end of Autumnwood, so Lira, the most expensive hero, is the late-game goal. The two 25,000-coin bonuses (the Greenlands finale and the secret chest) are now **500**.

## Phase 18c: the credits follow the music
- The **whole credits song** plays (music until about 1:36). Nothing cuts it short.
- I measured the song at **123 BPM** (one bar ≈ 1.95 s). Every card appears exactly on a bar line: about 2 bars for short cards, 3 for long ones, 4 for the creator's message. Card times and beats are stored in `CARDS` / `BEATS` at the top of `scripts/credits.gd`, and the timing follows the song's actual playback position, so it stays in sync.
- **Transitions:** rise, slide-in with a little overshoot, zoom, and drop-in, in rotation. The title zooms in, and the message cards rise in slowly. Every card drifts up and fades out just before the next bar.
- **On the beat:** a warm glow behind the text pulses with every beat, and the heroes hop on every downbeat.
- **Order:** title, then the credit cards. After "Made with Godot Engine 4" comes **"Credits Song: 'Upbeat' by HitsLab, from Pixabay"**. Then the creator's message (during the calmer part of the song), the fan note, and the thank-you note, which fades with the last bars. When the music ends, night falls for the teaser, then THE END.
- To change a card, edit its text in `CARDS`. Keep its start and end times so it stays on the beat.
