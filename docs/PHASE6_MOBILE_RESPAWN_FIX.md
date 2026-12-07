# Movi – Mobile scaling, touch controls, tutorial, safe respawns, ? boxes (2026-12-07)

Script: `_backup/build_p6e.py`. Tested on a copy of the project before delivery.

## 1. Phones and tablets no longer look shrunk
- **Why it looked small:** the "is this a phone?" check only knew installed apps. In a **phone browser** (itch.io) it said *no*, so the phone zoom never switched on. And the game was laid out for a PC monitor.
- **Fix (`settings.gd`):**
  - `is_phone()` now also detects phone and tablet browsers (touch screen + web).
  - `device_kind()` measures the real screen (CSS pixels in browsers, dpi in apps): **phone** if the short side is under 600 dp, otherwise **tablet**.
  - `apply_ui_scale()` scales the **whole game**: **×1.4 on phones, ×1.18 on tablets** (`content_scale_factor`). The world, HUD, touch buttons and menus all get bigger.
  - The old 1.3× camera zoom was removed (it would double up).
- **Menus always fit (`fit_to_screen.gd`):** a small "Fit" node under each menu panel (pause, game over, level complete, level select, shop, settings with its sign, main-menu button bar). It shrinks the panel just enough if a small screen can't show it whole. World-select cards shrink the same way.
- **Checked on:** 16:9 phone, iPhone (19.5:9), Android (21:9), tablet (16:10), iPad (4:3), PC. Nothing is cut off.
- **Tip:** on itch.io tap the **fullscreen** button. An Android APK uses the whole screen.

## 2. Touch controls
- **Joystick:** bigger (radius 105), green knob that lights up while you hold it.
- **Buttons** redrawn to fit the Greenlands: **green Jump**, **orange Weapon**, **purple Power**, **blue Swap**. Each has a 3D edge and a pressed version that **pushes in and darkens**, plus a little scale "pop" on press and release (`touch_controls.gd`).
- Re-laid out so they never overlap each other or the hints, even on the smallest phone.

## 3. Tutorial
- Phone hints speak "joystick": *Push the joystick left or right to move*, *Tap the green jump button…*, *Tap the orange sword button…*
- Updated for the hearts system: *Spikes cost a heart*, *Touch a flag: lose all your hearts and you restart here*.
- A **? box** lesson was added next to the coins: *hit the ? box from below 3 times for a prize*.

## 4. Safe respawns (the big bug)
- **Why it happened:** Movi's "last safe spot" was saved every frame he touched the ground: pit edges, next to spikes, beside thorn plants, even spike-pit floors. So he came back into danger and lost all his hearts in a row.
- **Fix (`player.gd`):**
  - A spot is remembered only after standing on it for 0.3 s, with **solid ground about 2½ blocks to both sides** (never a pit edge) and **no hazard within ~4 blocks**. Up to 8 spots are kept.
  - **Pit or spike pit:** back to the newest remembered spot that is *still* clear of danger (enemies move), a few blocks back from the edge. Test: fell in the Level 3 gap → back ~3½ blocks before the edge.
  - **Spikes, plants, enemies, arrows:** no teleport. Movi is knocked **away from** what hit him (before, he could be pushed into it).
  - After any hit Movi blinks and can't be hurt for **1.6 s**.
- Hazards (spikes, crushers, enemies, slimes, arrow traps, gas) join a `hazard` group so the player knows where danger is.

## 5. ? boxes
- They **float** gently and **sparkle**, so players see they're special.
- The hit detector under the box is bigger, so every jump-hit counts (before, most hits missed).
- **Each hit:** white flash, pop up, squash, a strong shake **and wobble**, sparks. The 3rd hit bursts it into coins and wood.

## 6. Calmer touch screen (after your phone test, `_backup/build_p6f.py`)
- **Joystick** back to its original size (radius 90), keeping the green knob.
- **Jump** (0.9×) and **Weapon** (0.72×) are smaller and tucked into the bottom-right corner.
- **Swap button removed.** Swap weapons by **tapping the weapon icon** in the small wooden badge under the hearts (labelled SWAP). It only shows when you have 2+ weapons. PC: Q / L.
- **Power** (the fire icon = Shadow Dash / Fire Burst) is small and **only shows for the Rogue and Mage**.
- **Tutorial weapon lesson:** the tutorial lends you a **bow** (sword + bow), and a new hint after the sword lesson says: *"Tap the weapon icon under your hearts to swap to the bow, then shoot!"* (PC: *"Press Q to swap to the bow, then J to shoot!"*). Your real equipped weapons are not changed.
