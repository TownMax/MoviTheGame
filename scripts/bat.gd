extends EnemyBase
# Flies left/right in a wave. Stomp it or slash it.

@export var range_x := 48.0   # how far it flies from its start (pixels)
@export var speed := 1.6      # how fast it goes back and forth
@export var bob := 6.0        # up/down wobble

@export var chase := false   # boss swarm bats hunt Movi
var start: Vector2
var t := 0.0

func _ready() -> void:
	super()
	start = position
	t = randf() * TAU   # bats don't all move in sync

func _physics_process(delta: float) -> void:
	if dead:
		return
	t += delta
	if chase:
		var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
		if p:
			position += (p.global_position + Vector2(0, -6) - position).normalized() * 70.0 * delta + Vector2(0, sin(t * 6.0) * 0.6)
			$AnimatedSprite2D.flip_h = p.global_position.x < position.x
		return
	position = start + Vector2(sin(t * speed) * range_x, sin(t * 4.0) * bob)
	$AnimatedSprite2D.flip_h = cos(t * speed) < 0.0
