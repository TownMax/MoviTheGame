extends Node

const LEVELS := [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
]

# Finish a level faster than this (seconds) to earn its 3rd star.
const PAR_TIMES := [25.0, 40.0]

const START_LIVES := 3
const NO_CHECKPOINT := Vector2.INF

var current_level := 0
var lives := START_LIVES
var checkpoint := NO_CHECKPOINT
var level_time := 0.0  # keeps counting across deaths in the same attempt

# A fresh attempt at a level: full lives, no checkpoint, timer at zero.
func start_level(index: int) -> void:
	current_level = index
	lives = START_LIVES
	checkpoint = NO_CHECKPOINT
	level_time = 0.0
	get_tree().change_scene_to_file(LEVELS[index])

func restart_level() -> void:
	start_level(current_level)

func next_level() -> void:
	if current_level + 1 < LEVELS.size():
		start_level(current_level + 1)
	else:
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")

func has_checkpoint() -> bool:
	return checkpoint != NO_CHECKPOINT

# Called by the player after the death animation.
func player_died() -> void:
	lives -= 1
	if lives > 0:
		get_tree().reload_current_scene()  # respawn (at the checkpoint, if any)
	else:
		get_tree().current_scene.get_node("GameOver").show_screen()

func par_time(index: int) -> float:
	return PAR_TIMES[index] if index < PAR_TIMES.size() else 60.0

# 75.3 seconds -> "1:15.3"
static func format_time(seconds: float) -> String:
	var minutes := int(seconds) / 60
	return "%d:%04.1f" % [minutes, seconds - minutes * 60]
