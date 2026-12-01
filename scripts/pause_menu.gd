extends CanvasLayer

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()

func toggle() -> void:
	# Don't fight the Level Complete screen, which pauses the game too.
	if get_tree().paused and not visible:
		return
	visible = not visible
	$SettingsMenu.hide()
	get_tree().paused = visible

func _on_resume_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	toggle()

func _on_restart_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	LevelManager.restart_level()

func _on_settings_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	$SettingsMenu.show()

func _on_menu_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
