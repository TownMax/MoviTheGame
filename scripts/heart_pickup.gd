extends Area2D
# An apple that gives back one heart (up to your max).

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tween := create_tween().set_loops()
	tween.tween_property($Sprite2D, "position:y", -3.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property($Sprite2D, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("die"):
		return
	LevelManager.lives = mini(LevelManager.lives + 1, LevelManager.max_lives())
	var hud := get_tree().current_scene.get_node_or_null("HUD")
	if hud:
		hud.set_lives(LevelManager.lives)
	AudioManager.play_sfx("powerup")
	set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)
