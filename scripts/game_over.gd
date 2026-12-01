extends CanvasLayer

func show_screen() -> void:
	visible = true
	get_tree().paused = true

func _on_retry_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	LevelManager.restart_level()

func _on_menu_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
