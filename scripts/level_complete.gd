extends CanvasLayer

func show_result(collected: int, total: int) -> void:
	%CoinsLabel.text = "%d / %d" % [collected, total]
	visible = true
	get_tree().paused = true

func _on_next_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	LevelManager.next_level()

func _on_menu_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
