extends Node

var score := 0
var total_coins := 0

@onready var hud = $"../HUD"

func _ready() -> void:
	total_coins = $"../coins".get_child_count()
	# after a death the level reloads: coins already taken stay taken
	for coin in $"../coins".get_children():
		if coin.name in LevelManager.collected_coins:
			coin.queue_free()
			score += 1
	hud.set_coins(score, total_coins)
	hud.set_lives(LevelManager.lives)

func _process(delta: float) -> void:
	# Stops automatically while the game is paused.
	LevelManager.level_time += delta
	hud.set_time(LevelManager.level_time)

func add_point() -> void:
	score += 1
	hud.set_coins(score, total_coins)
