# Movi – Batch 2: the Shop goes live (2026-12-06)

Script: `_backup/build_p6b.py` (backup in `_backup/before_p6b/`). Tested before applying: buying, selecting, upgrading, equipping, hearts, every power and weapon.

## Shop (`scripts/shop.gd`, `scenes/ui/shop.tscn`): three tabs
| Tab | What you can do |
|---|---|
| **Characters** | **BUY** (Rogue 500, Mage 800, Ranger 1200), **SELECT** an owned hero, **UPGRADE** (speed + jump grow each level; the Knight maxes at LV 4, the others at LV 6). Stats update live. |
| **Weapons** | **BUY** (Boomerang 300, Bow 450, Hammer 600). A bought weapon is equipped automatically if a slot is free. **EQUIP / UNEQUIP** up to 3 (at least 1 stays equipped). |
| **Hearts** | **Heart containers:** +1 max heart for 1,500, then +1 for 3,000 (2 max). Works for every character. |
Buttons grey out when you can't afford something. Coins update instantly.

## Characters in the game (`player.gd`)
| Hero | Look | Hearts | Power | How |
|---|---|---|---|---|
| Knight | original | 3 | **Stomp Squash** | automatic (land on enemies) |
| Rogue | purple | 3 | **Shadow Dash**: dash forward, can't be hurt (passes spikes/enemies) | **K / C**, phone: 🔥 button (1.5 s cooldown) |
| Mage | blue | 4 | **Fire Burst**: hurts every enemy close by | **K / C**, phone: 🔥 button (4 s cooldown) |
| Ranger | forest green | 4 | **Glide**: hold jump while falling to float | automatic (hold jump) |
- Recoloured sheets (`hero_*.png` + new `hero_*_attack.png`) are swapped in at level start, so every animation works.
- Speed/jump = base × upgrades. Hearts = character + heart containers (`LevelManager.max_lives()`). The HUD adds heart slots automatically.

## Weapons in the game
| Weapon | Use (J / X, phone: sword button) |
|---|---|
| Sword | close slash (as before) |
| Boomerang | flies out ~100 px and comes back, hits on the way out and back (`player_projectile.tscn`) |
| Bow | arrow flies far in a straight line, stops at walls |
| Hammer | heavy smash: hurts enemies around you + screen shake |
- **Switch weapon:** **Q / L**, phone: the arrows button. The HUD shows the weapon in hand under the hearts.
- New touch buttons (`touch_controls.tscn`): **Power** (only shown for Rogue/Mage) and **Swap** (only shown with 2+ weapons equipped).
- New inputs: `power` (K, C), `switch_weapon` (Q, L).

Next: Batch 3 (levels 11–20, ladders, mystery boxes, new enemies, Level 20 boss, films at 11/19/20).
