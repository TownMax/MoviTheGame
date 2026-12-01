extends Area2D
# Touch it and you'll respawn here after dying.

var active := false

func _ready() -> void:
	if LevelManager.checkpoint == global_position:
		_raise(false)  # already reached before we died

func _on_body_entered(body: Node2D) -> void:
	if active or not body.has_method("die"):
		return
	LevelManager.checkpoint = global_position
	_raise(true)

func _raise(celebrate: bool) -> void:
	active = true
	$AnimatedSprite2D.play("up")
	if celebrate:
		AudioManager.play_sfx("powerup")
		$Sparkle.restart()
