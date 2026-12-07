class_name EnemyBase
extends Node2D
# Shared enemy rules. An enemy scene needs: AnimatedSprite2D, Hitbox (Area2D on
# layer 3 "Enemy", mask 2 "Player") and optionally StompZone (Area2D just above it).

@export var hp := 1
@export var stompable := true   # false = spiky: stomping it hurts YOU

var dead := false
var invulnerable := false

func _ready() -> void:
	$Hitbox.body_entered.connect(_on_hitbox_body_entered)
	var stomp_zone := get_node_or_null("StompZone")
	if stomp_zone:
		stomp_zone.body_entered.connect(_on_stomp_zone_body_entered)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if dead or not body.has_method("die"):
		return
	if stompable and _is_stomping(body):
		_stomped(body)
	elif not invulnerable:
		body.die()

func _on_stomp_zone_body_entered(body: Node2D) -> void:
	if not dead and stompable and body.has_method("bounce") and _is_stomping(body):
		_stomped(body)

func _is_stomping(body: Node2D) -> bool:
	return body.velocity.y > 0.0 and not body.is_on_floor()

func _stomped(player: Node2D) -> void:
	player.bounce()
	hurt()

# Called by stomps and by the player's sword.
func hurt() -> void:
	if dead or invulnerable:
		return
	hp -= 1
	if hp <= 0:
		_die()
	else:
		_on_damaged()

func _on_damaged() -> void:
	invulnerable = true
	AudioManager.play_sfx("stomp")
	var tween := create_tween()
	for i in 4:
		tween.tween_property(self, "modulate", Color(1, 0.3, 0.3), 0.08)
		tween.tween_property(self, "modulate", Color.WHITE, 0.08)
	tween.tween_callback(func() -> void: invulnerable = false)

func _die() -> void:
	dead = true
	remove_from_group("hazard")
	AudioManager.play_sfx("stomp")
	Settings.vibrate(60)
	$Hitbox.set_deferred("monitoring", false)
	var sprite: Node2D = $AnimatedSprite2D
	var tween := create_tween()
	tween.tween_property(sprite, "scale", sprite.scale * Vector2(1.5, 0.3), 0.08)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
