extends Control

func _ready() -> void:
	for i in LevelManager.LEVELS.size():
		var button := Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(96, 96)
		button.disabled = i > SaveData.unlocked_level
		button.pressed.connect(_on_level_pressed.bind(i))
		%Grid.add_child(button)

func _on_level_pressed(index: int) -> void:
	AudioManager.play_sfx("tap")
	LevelManager.start_level(index)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
