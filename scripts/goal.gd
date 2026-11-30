extends Area2D

@onready var game_manager = %GameManager

func _on_body_entered(_body: Node2D) -> void:
	AudioManager.play_sfx("powerup")
	SaveData.complete_level(LevelManager.current_level, game_manager.score)
	set_deferred("monitoring", false)
	$"../LevelComplete".show_result(game_manager.score, game_manager.total_coins)
