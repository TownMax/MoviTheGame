extends Control

@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var quit_button: Button = $VBoxContainer/QuitButton

func _ready() -> void:
	coins_label.text = "Coins: " + str(SaveData.total_coins)
	quit_button.visible = not (OS.has_feature("mobile") or OS.has_feature("web"))

func _on_play_button_pressed() -> void:
	var level := mini(SaveData.unlocked_level, LevelManager.LEVELS.size() - 1)
	LevelManager.start_level(level)

func _on_levels_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
