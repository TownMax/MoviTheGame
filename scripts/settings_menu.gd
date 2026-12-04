extends Control
# Wooden settings board. Used by the main menu and the pause menu.

const ICONS := "res://assets/Touch_Controls/Sprites/Icons/Large (2×)/"

func _ready() -> void:
	# set_value_no_signal: show the saved values without "changing" them
	%MasterSlider.set_value_no_signal(Settings.volumes["Master"])
	%MusicSlider.set_value_no_signal(Settings.volumes["Music"])
	%SFXSlider.set_value_no_signal(Settings.volumes["SFX"])
	%FullscreenCheck.set_pressed_no_signal(Settings.fullscreen)
	%FullscreenCheck.visible = Settings.can_fullscreen()
	%VibrationCheck.set_pressed_no_signal(Settings.vibration)
	%VibrationCheck.visible = Settings.is_phone()
	%HelpText.text = ("Move: hold the left / right buttons\nJump: tap jump (tap again in the air to double jump)\nSword: tap the sword button\nStomp enemies - but never hedgehogs!"
		if Settings.is_phone() else
		"Move: A / D or the arrow keys\nJump: SPACE (again in the air = double jump)\nSword: J or X     Pause: ESC or P\nStomp enemies - but never hedgehogs!")
	_refresh()

func _refresh() -> void:
	%FullscreenCheck.text = "Fullscreen: " + ("ON" if %FullscreenCheck.button_pressed else "OFF")
	%VibrationCheck.text = "Vibration: " + ("ON" if %VibrationCheck.button_pressed else "OFF")
	%SoundButton.get_node("Icon").texture = load(ICONS + ("icon_sound.png" if %SFXSlider.value > 0.0 else "icon_sound_disabled.png"))
	%MusicButton.get_node("Icon").texture = load(ICONS + ("icon_music.png" if %MusicSlider.value > 0.0 else "icon_music_disabled.png"))

func _on_master_slider_value_changed(value: float) -> void:
	Settings.set_volume("Master", value)

func _on_music_slider_value_changed(value: float) -> void:
	Settings.set_volume("Music", value)
	_refresh()

func _on_sfx_slider_value_changed(value: float) -> void:
	Settings.set_volume("SFX", value)
	AudioManager.play_sfx("coin")
	_refresh()

# Round buttons: quick mute / unmute
func _on_sound_button_pressed() -> void:
	%SFXSlider.value = 0.0 if %SFXSlider.value > 0.0 else 1.0

func _on_music_button_pressed() -> void:
	%MusicSlider.value = 0.0 if %MusicSlider.value > 0.0 else 1.0

func _on_help_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	%HelpText.visible = not %HelpText.visible
	%Sliders.visible = not %HelpText.visible

func _on_home_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func _on_fullscreen_check_toggled(toggled_on: bool) -> void:
	Settings.set_fullscreen(toggled_on)
	_refresh()

func _on_vibration_check_toggled(toggled_on: bool) -> void:
	Settings.set_vibration(toggled_on)
	Settings.vibrate(80)
	_refresh()

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	%HelpText.hide()
	%Sliders.show()
	hide()
