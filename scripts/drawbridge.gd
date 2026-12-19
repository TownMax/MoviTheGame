extends Node2D
# Drawbridge between two towers: raised until its lever (same link) is hit, then a solid bridge.
@export var link := 0

func _ready() -> void:
	add_to_group("bridge_%d" % link)

func lower(fx := true) -> void:
	$Sprite2D.frame = 1
	$Plank/CollisionShape2D.set_deferred("disabled", false)
	if fx:
		AudioManager.play_sfx("stomp")
		var cam := get_viewport().get_camera_2d()
		if cam and cam.has_method("shake"):
			cam.shake(3.0, 0.3)
