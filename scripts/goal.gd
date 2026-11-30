extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(_body: Node2D) -> void:
	AudioManager.play_sfx("powerup")
	set_deferred("monitoring", false)
	timer.start()

func _on_timer_timeout() -> void:
	LevelManager.next_level()
