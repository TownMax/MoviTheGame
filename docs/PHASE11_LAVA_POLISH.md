# Phase 11 – Polished lava

The new lava art is GPT art, kept at 2× detail and drawn at half size like the castle tiles, so it's crisp on every screen.

| Piece | What changed | Files |
|---|---|---|
| Lava pools (levels 25–30) | 4 animated, seamless 32 px frames (bubbles, a rising bubble, a splash) with a slow flow | `lava.gd`, `lava.tscn`, `lava_f0–3.png` |
| Geysers (levels 25–30 + Krishku's attack) | Rocks + a small bubble at rest (so you always see where a geyser is), then rising and full eruption. The full column stretches to the geyser's height; particles now only sparkle | `geyser.gd`, `geyser.tscn`, `geyser_sheet.png` |
| Krishku's lava balls | Glowing lava ball sprite instead of a tinted slime ball | `krishku.gd`, `lava_ball.png` |

Collision and timings are unchanged, so the difficulty stays the same. The GPT frame edges are cropped so lava tiles join without seams. Build: `_backup/build_p14.py`, art `_backup/p14_art/art4.py`.

Tested: level 25 (lava pit + geyser), level 30 (Krishku's lava balls and geysers) on phone and Mac shapes, with no errors.
