extends Area2D

@onready var game_manager = %GameManager

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("die"):
		return
	set_deferred("monitoring", false)
	AudioManager.play_sfx("powerup")
	Settings.vibrate(100)
	$Sparkle.restart()
	var level := LevelManager.current_level
	var time := LevelManager.level_time
	var old_best: float = SaveData.best_times.get(level, INF)
	var earned := SaveData.complete_level(level, game_manager.score, game_manager.total_coins, time)
	$"../LevelComplete".show_result(game_manager.score, game_manager.total_coins, time, earned, time < old_best)
