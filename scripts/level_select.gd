extends Control

@onready var grid: GridContainer = $VBoxContainer/Grid

func _ready() -> void:
	for i in LevelManager.LEVELS.size():
		var button := Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(96, 96)
		button.disabled = i > SaveData.unlocked_level
		button.pressed.connect(LevelManager.start_level.bind(i))
		grid.add_child(button)

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
