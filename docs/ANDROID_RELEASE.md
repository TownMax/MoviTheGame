# Android release (APK)

Built 20 Dec 2026 with Godot 4.8 (no Gradle build), preset **"Android"** in `export_presets.cfg`.

- Output: `build/android/Movi.apk` (~98 MB, arm64-v8a + armeabi-v7a, landscape, immersive)
- Package: `com.maximuslabs.movi`, version 1.0 (code 1)
- Signed with the release keystore (APK v2 + v3 signature). The keystore lives OUTSIDE the repo in
  `Python_Projects/Movi_Android_Keys/` together with `KEYSTORE_INFO.txt`. Never commit it.
- Permission: vibrate (for the hit/landing rumble).

## Install on a phone
1. Copy `Movi.apk` to the phone (Google Drive, cable, WhatsApp-to-self).
2. Tap it, allow "Install unknown apps" for that app when Android asks.
3. Open Movi.

## Next releases
Raise `version/code` (2, 3, ...) and `version/name` in the Android preset before every new APK,
otherwise phones refuse to update. Always sign with the same keystore.

For Google Play you need an **AAB** instead of an APK: enable Gradle build in the preset,
install the Android build template (Project > Install Android Build Template) and Android SDK/Studio on the Mac.

## Splash fix (same day)
The "Made with Godot" logo appeared because the boot splash / iOS launch screen fell back to
Godot's default image. `project.godot` now points `boot_splash/image` at `res://splash_navy.png`
(solid navy, same colour as the studio intro background), and the iOS preset uses it for the
launch storyboard with the navy background colour. Result: navy screen -> Maximus Labs intro video.

## Update 20 Dec (evening)
- Credits: the **Skip** button is hidden until the Playtesters card has been shown (36 s into the song), then fades in.
- Project cleanup: removed the unused GPT images (root "Pixel-Art…" PNGs, art_src/), unused sprites
  (world_sunnyvale, world_grasslands, lava, slash), unused PixelOperator fonts, icon.svg, the old
  `_backup` zips/art folders (build_*.py level scripts kept) and the `MoviTheGame_removed` folder.
  All 210 scenes still load. APK rebuilt: 83 MB.
