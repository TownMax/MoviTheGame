extends EnemyBase
# Bomb bat: flies back and forth high up and drops bombs on Movi.
const BOMB := preload("res://scenes/bomb.tscn")
@export var range_x := 64.0
@export var speed := 1.8
@export var drop_every := 2.2
var start: Vector2
var t := 0.0
var drop := 0.0

func _ready() -> void:
	super()
	start = position
	t = randf() * TAU

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	drop += delta
	position = start + Vector2(sin(t * speed) * range_x, sin(t * 3.0) * 4.0)
	$AnimatedSprite2D.flip_h = cos(t * speed) < 0.0
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if p and drop > drop_every and absf(p.global_position.x - global_position.x) < 70.0 and p.global_position.y > global_position.y:
		drop = 0.0
		var b := BOMB.instantiate()
		b.position = position + Vector2(0, 8)
		get_parent().add_child(b)
