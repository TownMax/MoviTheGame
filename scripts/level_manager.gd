extends Node

const LEVELS := [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
]

var current_level := 0

func start_level(index: int) -> void:
	current_level = index
	get_tree().change_scene_to_file(LEVELS[index])

func restart_level() -> void:
	get_tree().reload_current_scene()

func next_level() -> void:
	if current_level + 1 < LEVELS.size():
		start_level(current_level + 1)
	else:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
