# Movi – Polish pass: font, ladders, hearts, ? boxes, weapons (2026-12-06)

Script: `_backup/build_p6d.py` (backup in `_backup/before_p6d/`). Tested before applying, then checked on PC, iPhone, Android (21:9), tablet and iPad.

| What you reported | Fix | Files |
|---|---|---|
| Font too pixel-y / film subtitles hard to read | The whole game uses **Fredoka SemiBold**, a rounded, very readable game font (SIL Open Font License; licence in `assets/fonts/Fredoka_OFL.txt`, credited in the README). `assets/fonts/fredoka.tres` is a FontVariation set to weight 600. All small text was made ~20–30 % bigger. Film captions are 26 px. | `ui_theme.tres`, `label_settings.tres`, `main_menu.tscn`, all scenes/scripts |
| Ladders not real / not visible | Ladders were drawn *behind the sky* (z-index −1): now in front. New art: two wooden rails with rungs. | `ladder.tscn`, `ladder.png` |
| Level cards overflowing | Cards 176×132, tighter spacing, number 28, smaller stars, everything fits. | `level_select.gd` |
| Spikes out of place | Automatic **spike audit** of all 20 levels: every spike must sit on a surface tile with air above. Fixed: level 12 pit (one tile too long, into the wall), level 4 (floating spikes removed). | `build_p6d.py` §8 |
| Levels repetitive | The end-of-level secret now comes in **3 variants** that rotate by level: **secret tunnel** through a hill; **sky stash** (a ladder up to a floating platform with coins and a ? box); **hidden room** behind a fake wall on the far side of a hill (coins + a heart). | levels 3–20 rebuilt |
| ? boxes too static | Each box takes **3 hits**. Every hit: white flash, squash, shake, sparks and a tap sound. The 3rd hit **bursts** it into coins and wooden bits with a "+N coins" pop-up (10–30 coins). | `mystery_box.gd` |
| Sword showing with the boomerang | Only the equipped weapon shows. **Sword** = sword swing. **Boomerang** = throw pose (no sword). **Bow** = the bow appears in hand while shooting. **Hammer** = a hammer swings down. A new `throw` animation is built for every character from `*_attack_empty.png`. | `player.gd`, `knight_attack_empty.png`, `hero_*_attack_empty.png` |
| Restarting all the time | **Hearts system:** a hit costs **one heart**. Movi is knocked back and blinks for 1.2 s (can't be hurt again). **Falling into a pit** puts him back on the last solid ground (costs a heart). Only when the **last heart** is lost: back to the **checkpoint** with full hearts (collected coins stay), or **restart the level** if no checkpoint yet. The tutorial never costs hearts. | `player.gd` (`_take_hit`, `fall_out`, `last_safe`), `killzone.gd`, `level_manager.gd` (`player_died`) |
| Toad Baron too easy | **8 hits** (was 6), leaps more often and faster as he's hurt, gas lasts longer and comes more often, and he **spits two blobs every landing**. | `toad_boss.gd`, `toad_boss.tscn` |

## Device check
Main menu, settings, level select, shop, world select, a ladder level with touch controls, pause, a film and level complete were rendered on **PC (16:9), iPhone (19.5:9), Android (21:9), tablet (16:10) and iPad (4:3)**. Everything fits, nothing is cut off, and there are no script errors.

## Next phases (unchanged)
1. Levels 21–30 + final Greenlands boss + hidden character box (send film ideas for 21, 29, 30).
2. Music pass. 3. World 2 – Sunnyvale Sands. 4. Achievements / daily challenge / gems. 5. v1.0 release. 6. Wrap-up Q&A.
