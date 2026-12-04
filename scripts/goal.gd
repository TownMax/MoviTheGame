extends Area2D

@onready var game_manager = %GameManager

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("die"):
		return
	set_deferred("monitoring", false)
	AudioManager.play_sfx("powerup")
	Settings.vibrate(100)
	$Sparkle.restart()
	if LevelManager.in_tutorial:
		SaveData.tutorial_done = true
		SaveData.save_game()
		var sky := get_tree().current_scene.get_node_or_null("SkyHint")
		if sky:
			sky.show_text("Tutorial complete! Off to level 1...", self)
		await get_tree().create_timer(1.5).timeout
		LevelManager.start_level(0)
		return
	var level := LevelManager.current_level
	var time := LevelManager.level_time
	var old_best: float = SaveData.best_times.get(level, INF)
	var earned := SaveData.complete_level(level, game_manager.score, game_manager.total_coins, time)
	$"../LevelComplete".show_result(game_manager.score, game_manager.total_coins, time, earned, time < old_best)
