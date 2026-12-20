# Studio intro: Maximus Labs

## What players see at start-up
1. **Boot screen:** plain navy (`#010725`). The Godot logo is switched off in `project.godot` (`boot_splash/show_image=false`, `boot_splash/bg_color`).
2. **Maximus Labs intro** (`scenes/ui/studio_intro.tscn`): the 5-second logo animation made with Muse. The M draws itself, the gold star ignites, "MAXIMUS LABS" slides in, then "GAMES • AI • SOFTWARE". It plays on the same navy, so there's no flash, and it keeps its whoosh sound. The menu music waits until it's over. Tap, click or any key skips it (after 0.6 s).
3. **Main menu**, with its music.

The intro is now the game's first scene (`run/main_scene`). If the video ever fails to play, the intro moves on to the menu after 6.5 s anyway.

## Files
- `assets/video/maximus_labs_intro.ogv`: the Muse video, converted from MP4 because Godot plays OGV (Theora video + Vorbis audio). 1280×720, 24 fps, under 1 MB.
- `assets/brand/` (not imported by Godot, it has a `.gdignore`):
  - `maximus_labs_logo.png`: the main logo (purple M with an orbit and the wordmark). Use it on store pages, socials and docs.
  - `maximus_labs_mono.png`: one-color versions.
  - `maximus_labs_emblem.png`: an alternative teal and coral emblem (not part of the main brand colors).
- The credits title card now reads "A Maximus Labs game".

## Brand basics
- **Name:** Maximus Labs (games, AI and software). Built by Kazibwe Augustine Maxwell, Atwijuka Shon and Mulungi Asher.
- **Colors:** deep navy `#010725`, royal purple, amber-gold glow.
- **Symbol:** the M with a star at its heart.
