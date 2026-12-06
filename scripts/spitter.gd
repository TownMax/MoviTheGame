extends EnemyBase
# Thorn plant: stays put and spits seeds at Movi when he's close.
const BALL := preload("res://scenes/slime_ball.tscn")
@export var shoot_every := 2.2
@export var reach := 190.0
var timer := 0.0

func _ready() -> void:
	super()
	timer = randf() * shoot_every

func _physics_process(delta: float) -> void:
	if dead:
		return
	timer += delta
	var player := get_tree().current_scene.get_node_or_null("Player") as Node2D
	if player == null:
		return
	$AnimatedSprite2D.flip_h = player.global_position.x < global_position.x
	if timer >= shoot_every and global_position.distance_to(player.global_position) < reach:
		timer = 0.0
		$AnimatedSprite2D.frame = 1
		var seed := BALL.instantiate()
		seed.modulate = Color(0.9, 0.75, 0.45)
		seed.scale = Vector2(0.8, 0.8)
		seed.position = position + Vector2(0, -14)
		var dx: float = player.global_position.x - global_position.x
		seed.velocity = Vector2(dx / 0.9, -200.0)
		get_parent().add_child(seed)
