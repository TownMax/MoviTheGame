# Phase 10 – Castle makeover, real shortcuts and new backdrops

## Art (from GPT, kept sharp)
Every GPT image is cut out on its background colour and snapped to GPT's own pixel grid with a majority-colour downscale (no blur). It is stored at **2× detail** (a 16-unit tile = 32 px) and drawn at half size.
- **Why 2×:** on the smallest phone, one game unit is ~2.4 screen pixels, so the textures are never shrunk on screen. Shrinking causes shimmer and flicker while scrolling. Filtering is nearest-neighbour.
- **Tiles** (`castle_tiles.png` / `assets/castle_tiles.tres`): floor top, wall, cracked floor, mossy wall, dark tunnel. Each GPT tile's outer frame is cropped off so the tiles join without seams.
- **Mechanisms:** `cracked_wall.png` (3 stages), `castle_door.png`, `lever.png`, `drawbridge.png`, `trapdoor.png`, `grate.png`.
- **Backdrops:** `bg_castle_hall.png` (levels 41–50), `bg_windmill1/2.png` (levels 35–39). Each is mirrored so the loop has no seam, and scaled to the screen by `backdrop_fit.gd`.
- The art is rebuilt by `_backup/p13_art/art3.py`.

## Castle look (levels 41–50)
- The collision layers (`World`, `Secret`) are **unchanged**, so physics, the fair-jump checker and respawns all behave as before.
- Their tiles are hidden (`self_modulate` alpha 0), and a visual-only `CastleSkin` / `SecretSkin` child draws the stone instead.
  - Floor tops get the top tile, sometimes cracked; the rest gets wall tiles, sometimes mossy.
  - The variants come from a fixed seed, so they never change between plays.
  - Tunnels get the dark tunnel tile.
- The grass decorations are hidden. The throne-hall backdrop changes mood: dusk in 41–43, purple in 44–47, dark in 48–50.
- The backdrop sits at `z_index -10`, so towers and grates can stand behind the player.

## Shortcuts (2–3 per level in 41–49)
| Shortcut | How it works | File |
|---|---|---|
| Cracked wall | 3 hits (one per swing) → rubble; opens a coin tunnel under the plateau you'd otherwise climb over | `cracked_wall.gd` |
| One-way door | Locked from the start side. Reaching the far side opens it ("Click! A shortcut door opened behind you") | `shortcut_door.gd` |
| Lever + drawbridge | Hit the lever and the bridge comes down over a spike pit (a falling platform is the long way) | `castle_lever.gd`, `drawbridge.gd` |
| Trapdoor | Stand on it for 0.35 s: it wobbles, opens, and drops you into a tunnel under the dangerous corridor; a ladder leads back up | `trapdoor.gd` |
| Grate | Marks the entrance of a wall tunnel | `grate.tscn` |

- Opened shortcuts are remembered in `LevelManager.shortcuts_open` for the whole attempt, so they **stay open after a death**. They reset when you start a level fresh.
- Every interaction uses the existing controls: attack for walls and levers, walking for doors and trapdoors. There are no new buttons, and the hit areas are generous for touch.
- The normal route always works without a shortcut, and passed the fair-jump check.

## Golden Fields
- Levels 35–39 use the windmill sunsets.
- Every level 31–50 starts at a different part of its backdrop (`scroll_offset`), so no two levels open on the same view.

## Tested (Godot 4.8)
- All levels 31–50 (plus Chapter 1 samples) load with no errors.
- Wall breaks after 3 swings. The lever lowers the bridge. The door opens from the far side. The trapdoor drops you into the tunnel.
- After a death at a checkpoint, the wall and bridge are still open.
- Screens checked on iPhone, iPad and Mac.
