extends Control

func _ready() -> void:
	# set_value_no_signal: show the saved values without "changing" them
	%MasterSlider.set_value_no_signal(Settings.volumes["Master"])
	%MusicSlider.set_value_no_signal(Settings.volumes["Music"])
	%SFXSlider.set_value_no_signal(Settings.volumes["SFX"])
	%FullscreenCheck.set_pressed_no_signal(Settings.fullscreen)
	%FullscreenCheck.visible = Settings.can_fullscreen()
	%VibrationCheck.set_pressed_no_signal(Settings.vibration)
	%VibrationCheck.visible = Settings.is_phone()

func _on_master_slider_value_changed(value: float) -> void:
	Settings.set_volume("Master", value)

func _on_music_slider_value_changed(value: float) -> void:
	Settings.set_volume("Music", value)

func _on_sfx_slider_value_changed(value: float) -> void:
	Settings.set_volume("SFX", value)
	AudioManager.play_sfx("coin")

func _on_fullscreen_check_toggled(toggled_on: bool) -> void:
	Settings.set_fullscreen(toggled_on)

func _on_vibration_check_toggled(toggled_on: bool) -> void:
	Settings.set_vibration(toggled_on)
	Settings.vibrate(80)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	hide()
