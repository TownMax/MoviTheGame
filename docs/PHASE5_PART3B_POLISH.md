# Movi – Phase 5 Part 3B: Polish pass + World 1 opening film (2026-12-04)

Script: `_backup/build_p5e.py` (backup in `_backup/before_p5e/`). Tested before applying.

## 1. One wooden theme for every menu (`assets/ui_theme.tres`)
The project theme now *is* the wooden style, so any new menu gets it for free.
| Theme type | Looks like | Used for |
|---|---|---|
| `PanelContainer` | cream board, thick wood border, rounded, shadow | pause, game over, level complete, level select, hints, film captions |
| `Button` | chunky green (darker bottom edge = 3D) | default buttons (Resume, Retry, Next, Play, Skip…) |
| `RedButton`, `YellowButton`, `BlueButton`, `PurpleButton` | same chunky shape, other colours | Menu/Back (red), Restart/Tutorial (yellow), Settings (purple) |
| `CardButton` | cream card with wood border | level buttons, world cards |
| `BadgePanel` | small wooden badge | HUD coins/time, coin badges |
| `Label` | dark brown text (reads well on cream) | default text |
| `TitleLabel` | gold with brown outline, 48 | "Paused", "Game Over", "Level Complete!", world names |
| `LightLabel` | white with dark outline | text over the sky (HUD, subtitle, version) |
| `HSlider`, `ProgressBar` | brown track, green fill + knob / red boss bar | settings sliders, boss health |

To use one: select a node and set **Theme > Type Variation** in the Inspector (e.g. `RedButton`).

**Pause menu:** a cream board with the gold "Paused" title. Buttons: Resume (green), Restart (yellow), Settings (purple), Menu (red), matching the main menu colours.
**Game Over / Level Complete / Level Select:** the same board; gold titles, brown text, Next/Retry green, Menu/Back red.

## 2. Crisp fonts
- **Why they looked smudged:** PixelOperator8 is drawn on an 8-pixel grid. Sizes like 13, 15, 18, 21, 26 and thick outlines (8–18 px) blurred the letters and glued them together ("Fullsc reen: O").
- **Fixes:**
  - Every font size in all scenes and scripts is snapped to a multiple of 8 (16, 24, 32, 40, 48…).
  - Outlines are thinned: 4 on small text and buttons, 8 on titles (the big MOVI logo keeps 28).
  - The font imports turn off smoothing, hinting and sub-pixel positioning (`antialiasing=0`, `hinting=0`, `subpixel_positioning=0`), so letters stay sharp when the window is scaled up.
- **Rule for the future:** only use font sizes that are multiples of 8.

## 3. Hover bug
A toggle button that is ON and under the mouse uses the **hover_pressed** state, which wasn't styled, so it showed the old yellow box. Now every button style (theme + custom ones in Settings/Shop/main menu) defines normal, hover, pressed, **hover_pressed**, disabled and focus.

## 4. World Select carousel (`world_select.gd/.tscn`)
- The chosen world sits in the centre at full size. Neighbours shrink to 82% and fade; worlds further away are hidden.
- Moves with smooth cubic easing: **swipe/drag** (mouse or finger, 70 px threshold), the **< >** buttons, the **A/D/arrow keys**, or **tapping a side card** (it slides to the middle).
- Dots at the bottom show which world you're on; the arrows grey out at the ends.
- Open worlds: stars, boss (and "beaten!") and a green **PLAY** button.
- Locked worlds: darkened picture, padlock, "Beat the World N boss", **OR PAY 30,000** (60,000, 120,000).
- Worlds without levels get a red tilted **COMING SOON** ribbon and the pay button stays off.

## 5. World 1 opening film, 15 s (`scenes/cutscenes/intro_world1.tscn`, `scripts/cutscene_intro_world1.gd`)
Plays the first time Level 1 of a world starts (right after the tutorial). Skippable. It is remembered in `SaveData.intros_seen`.
| Time | What happens |
|---|---|
| 0–3 s | Dawn. The camera shows the Slime King's dark castle (with a glowing green window) and his slime army. "For years, the Slime King's army has ruled our land…" |
| 3–6 s | The camera glides to Movi's village (three houses, worried villagers in the knight-family colours). "Our people live in fear. Someone has to stand up." |
| 6–9 s | Zoom in. The Elder (mage) gives Movi the sword: he swings it, with sparkles. "Take this sword, Movi. It's now or never." |
| 9–11.5 s | Villagers jump and cheer, confetti falls. "We're all counting on you, Movi!" |
| 11.5–13 s | Movi turns and runs off towards the castle as the sun rises. |
| 13–15 s | Title **WORLD 1: GREENLANDS / The Quest for Freedom Begins**, then fade into Level 1. |

To give another world an opening film, make a cutscene script (copy this one) and add `"intro": "res://scenes/cutscenes/intro_worldN.tscn"` to that world in `LevelManager.WORLDS`. The last world's film can tell the ending instead.

## 6. Mobile & tablet check (`_backup/build_p5f.py`)
Every key screen was rendered at iPhone (19.5:9), Android (20:9), iPad (4:3) and tablet (16:10) shapes, with the touch controls forced on. The screens checked were: main menu, settings, world select, level select, shop, tutorial with hint, boss fight, pause, level complete and the pre-boss film.
- **Fixed:** the Shop's panels were pinned to a 1152×648 layout, so they drifted left on wide phones and to the top on iPad. They now sit inside a centred `Frame` node and stay centred on any screen.
- **Fixed:** film title banners now zoom in from the real screen centre (not a fixed 576 px).
- **Already fine:** all other menus (anchored to the centre), HUD badges (corners), touch buttons (corners), boss bar (bottom centre, between the thumb pads) and tutorial hints (top centre).
- **Rule for the future:** anchor UI to the centre or corners. Never use fixed pixel positions on a full-screen layout.
