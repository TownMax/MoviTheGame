extends EnemyBase
# KING SLIME: 3x size, 5 hits, hops and shakes the ground, calls little slimes.
# When it dies the exit flag ("Goal") appears.

@export var left_limit := 0.0     # world x it patrols between
@export var right_limit := 400.0
@export var speed := 45.0
@export var hop_every := 2.6

const SLIME := preload("res://scenes/slime.tscn")
const BALL := preload("res://scenes/slime_ball.tscn")
@export var spit_every := 2.0
var spit_timer := 1.0
var direction := -1
var hop_timer := 0.0
var hopping := false

func _ready() -> void:
	hp = 5
	super()
	%HealthBar.max_value = hp
	%HealthBar.value = hp

func _physics_process(delta: float) -> void:
	if dead:
		return
	if global_position.x < left_limit:
		direction = 1
	elif global_position.x > right_limit:
		direction = -1
	$AnimatedSprite2D.flip_h = direction < 0
	position.x += direction * speed * delta
	spit_timer += delta
	if spit_timer > spit_every:
		spit_timer = 0.0
		_spit()
	hop_timer += delta
	if hop_timer > hop_every and not hopping:
		hop_timer = 0.0
		_hop()

# Throws a slime ball in an arc towards Movi (more balls when hurt).
func _spit() -> void:
	var player := get_tree().current_scene.get_node_or_null("Player")
	if player == null:
		return
	var shots := 1 if hp > 3 else 2
	for i in shots:
		var ball := BALL.instantiate()
		ball.position = position + Vector2(0, -50)
		var dx: float = player.global_position.x - global_position.x
		var t := 1.1 + i * 0.25          # flight time
		ball.velocity = Vector2(dx / t, -250.0 + i * 40.0)
		get_parent().add_child(ball)
	AudioManager.play_sfx("jump")

func _hop() -> void:
	hopping = true
	var y: float = $AnimatedSprite2D.position.y
	var tween := create_tween()
	tween.tween_property($AnimatedSprite2D, "position:y", y - 44.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property($AnimatedSprite2D, "position:y", y, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(_land)

func _land() -> void:
	hopping = false
	AudioManager.play_sfx("stomp")
	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("shake"):
		camera.shake(3.0, 0.25)

func _on_damaged() -> void:
	super()
	%HealthBar.value = hp
	speed += 15.0
	if hp == 3 or hp == 1:   # calls for help
		var minion := SLIME.instantiate()
		minion.position = position + Vector2(-direction * 30, -11)
		get_parent().add_child.call_deferred(minion)

func _die() -> void:
	%HealthBar.value = 0
	super()
	var camera := get_viewport().get_camera_2d()
	if camera and camera.has_method("shake"):
		camera.shake(6.0, 0.5)
	AudioManager.play_sfx("powerup")
	$BossBar.hide()
	Engine.time_scale = 0.35   # dramatic slow motion
	var film := get_tree().create_tween().set_ignore_time_scale()
	film.tween_interval(1.4)
	film.tween_callback(LevelManager.boss_defeated)
