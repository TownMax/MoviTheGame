extends Node2D

@export var speed := 60.0

var direction := 1
var dead := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_right: RayCast2D = $RayCastRight
@onready var wall_left: RayCast2D = $RayCastLeft
@onready var floor_right: RayCast2D = $FloorCheckRight
@onready var floor_left: RayCast2D = $FloorCheckLeft

func _ready() -> void:
	for ray in [wall_right, wall_left, floor_right, floor_left]:
		ray.force_raycast_update()

func _physics_process(delta: float) -> void:
	if dead:
		return
	# Turn around at walls AND at ledges (when there's no floor ahead).
	if direction > 0 and (wall_right.is_colliding() or not floor_right.is_colliding()):
		direction = -1
	elif direction < 0 and (wall_left.is_colliding() or not floor_left.is_colliding()):
		direction = 1
	sprite.flip_h = direction < 0
	position.x += direction * speed * delta

func _on_hitbox_body_entered(body: Node2D) -> void:
	if dead or not body.has_method("die"):
		return
	if _is_stomping(body):
		_squash(body)
	else:
		body.die()  # touched from the side or below

# The stomp zone sits just above the slime, so we catch the player
# while they are still falling onto it.
func _on_stomp_zone_body_entered(body: Node2D) -> void:
	if not dead and body.has_method("bounce") and _is_stomping(body):
		_squash(body)

func _is_stomping(body: Node2D) -> bool:
	return body.velocity.y > 0.0 and not body.is_on_floor()

func _squash(player: Node2D) -> void:
	player.bounce()
	_pop()

# Called by the player's sword.
func hurt() -> void:
	if not dead:
		_pop()

func _pop() -> void:
	dead = true
	AudioManager.play_sfx("stomp")
	Settings.vibrate(60)
	$Hitbox.set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.5, 0.3), 0.08)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
