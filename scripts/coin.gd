extends Area2D

@onready var game_manager = %GameManager

func _on_body_entered(_body: Node2D) -> void:
	LevelManager.collected_coins.append(name)
	game_manager.add_point()
	AudioManager.play_sfx("coin")
	set_deferred("monitoring", false)
	$AnimatedSprite2D.hide()
	$Sparkle.restart()  # little burst of gold
	await get_tree().create_timer(0.5).timeout
	queue_free()
