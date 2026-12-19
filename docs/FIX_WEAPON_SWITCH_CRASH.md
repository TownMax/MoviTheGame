# Fix: weapon switching crash

## Symptom
Swapping weapons (the HUD SWAP badge or the switch key) sometimes crashed or froze the game.

## Cause
The save file still listed **"daggers"** in `equipped_weapons` / `owned_weapons`, left over from the reverted DZ/Zara experiment. `GameData.WEAPONS` no longer has daggers, so when the swap reached that slot, `hud.set_weapon()` looked up `GameData.WEAPONS["daggers"]` and hit a script error ("Invalid access to key 'daggers'").

A second, smaller risk: the HUD swap button released the input after `await get_tree().physics_frame`. If the level changed in that moment, the coroutine resumed on a freed HUD.

## Fix
- `save_data.gd`: `_clean_up()` runs after every load.
  - It drops weapons and heroes the game doesn't know.
  - It makes sure the sword and the knight are always owned.
  - It makes sure at least one weapon is equipped and the selected hero exists.
- `player.gd`: `current_weapon()` never returns an unknown weapon (falls back to the sword).
- `hud.gd`: the swap button releases the input with a timer that survives a level change, and `set_weapon()` falls back to the sword icon.

## Tested (Godot 4.8)
- A save containing "daggers" loads as `["sword", "bow"]`.
- Swapping cycles normally.
- 12 rapid swap + attack taps, then a level change mid-swap: no errors.
