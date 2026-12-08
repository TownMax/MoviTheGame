# Movi – Fix pass: ladders, ditch respawns, fair jumps, phone films, stuck joystick (2026-12-08)

Script: `_backup/build_p6g.py` (+ the level checker `_backup/reach.py`). Backup: `_backup/before_p6g/`. Tested before applying.

| Problem you found | Cause | Fix |
|---|---|---|
| **Falling off ladders at the top** | Movi climbed out of the top of the ladder and had to step sideways himself; if he didn't, he fell. | Reaching the top while climbing up now **steps him onto the ledge** automatically, on the side with ground (`_top_out`). |
| **Falling through when climbing down** | You had to walk off the ledge and press down at exactly the right moment. | Standing at a ledge next to a ladder and **pressing down grabs it** (`_grab_ladder_below`). Falling past a ladder while holding up/down grabs it too. |
| Losing the ladder while climbing | A slightly diagonal joystick let go of the ladder. | Climbing needs only a light push (35%). He stays on until he jumps off or reaches the ground; no sideways drift while climbing. He snaps to the ladder's centre. |
| **Ditch respawns in the wrong place** (levels + tutorial) | (1) Movi can balance on a tile's corner while his body is over the ditch, and that corner was saved as "solid ground". (2) In the tutorial and levels 1–2 the "fell out" line was only 20 px under the ground, so touching it counted as a normal hit (bounce) and he bounced inside the ditch. | A spot only counts as ground if there's solid tile **directly under his centre**. **Falling into a ditch always respawns him at the edge he fell from, one tile back** (or 2–3 tiles if spikes/enemies are right there), never in the ditch. The fall line in tutorial/levels 1–2 was moved to y = 150. |
| **Too-big jumps** | Several gaps were 5–7 blocks wide, at the very limit of a double jump. | **Automatic level checker** (`reach.py`) simulates single and double jumps across every level. Gaps that were too wide were **narrowed to 4 blocks**: tutorial, levels 3, 4 (×2), 6, 9, 10, 14, 17, 19, 20. Spike pits shortened with them. Every level's goal is now reachable with fair jumps (level 2 uses its moving platform). |
| Players don't know they need a double jump | – | A **"Big jump! Press jump again in mid-air to double jump"** hint pops up before the first ledge in each level that needs one (levels 1, 3–20). |
| **Film subtitles cover the characters on phones** | Big caption box + the same camera framing as PC. | On phones/tablets the subtitle is a **slim strip at the very bottom** (18 px text). The camera lifts the scene and zooms out a little, so the characters stay visible above it. |
| **Movi keeps walking into the next level** | The level-complete screen pauses the game, so the joystick never saw your thumb lift; the next level still had "right" held. | The joystick **lets go of everything** when it disappears, when the game pauses, or when it's hidden. **Every level start** releases all controls (move, jump, attack, power, swap), resets the speed to normal and un-pauses. |
| Other glitch found | If you left a level during the slow-motion death, the whole game could stay in slow motion. | Fixed by the same level-start reset (`LevelManager.reset_inputs`). |

## Checks run
- Ladders: climbed up a Level 13 cliff and stepped onto the top; pressed down at the ledge, grabbed the ladder and climbed to the bottom.
- Ditches: tutorial, levels 3, 9, 14 → respawned on the edge, one tile back.
- Joystick: holding "right" during a level change → released.
- All 20 levels + the tutorial load and run with no script errors; films checked on a phone screen.
