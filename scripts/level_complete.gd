extends CanvasLayer

func show_result(collected: int, total: int) -> void:
	$VBoxContainer/CoinsLabel.text = "Coins: %d / %d" % [collected, total]
	visible = true
	get_tree().paused = true

func _on_next_button_pressed() -> void:
	get_tree().paused = false
	LevelManager.next_level()

func _on_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
