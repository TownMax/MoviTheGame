extends Node2D
# Wheel of arrows: spins and fires 8 arrows in every direction.
const ARROW := preload("res://scenes/arrow.tscn")
@export var interval := 2.2
@export var spin := 1.2
@export var arrow_speed := 140.0
var timer := 1.0

func _enter_tree() -> void:
	add_to_group("hazard")

func _physics_process(delta: float) -> void:
	$Sprite2D.rotation += spin * delta
	timer -= delta
	if timer <= 0.0:
		timer = interval
		if not $VisibleOnScreenNotifier2D.is_on_screen():
			return
		for i in 8:
			var a := ARROW.instantiate()
			a.dir = Vector2.RIGHT.rotated($Sprite2D.rotation + i * TAU / 8.0)
			a.speed = arrow_speed
			a.position = position + a.dir * 20.0
			get_parent().add_child(a)
		AudioManager.play_sfx("slash")
