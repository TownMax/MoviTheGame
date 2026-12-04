extends EnemyBase
# KING SLIME: 3x size, 5 hits, hops and shakes the ground, calls little slimes.
# When it dies the exit flag ("Goal") appears.

@export var left_limit := 0.0     # world x it patrols between
@export var right_limit := 400.0
@export var speed := 45.0
@export var hop_every := 2.6

const SLIME := preload("res://scenes/slime.tscn")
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
	hop_timer += delta
	if hop_timer > hop_every and not hopping:
		hop_timer = 0.0
		_hop()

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
