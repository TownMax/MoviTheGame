extends CharacterBody2D

# ---------- Movement tuning: change these numbers to change how Movi feels ----------
const SPEED := 110.0            # top running speed (pixels per second)
const ACCELERATION := 1000.0    # how fast we reach top speed on the ground
const FRICTION := 1200.0        # how fast we stop on the ground
const AIR_ACCELERATION := 700.0 # steering in the air (a bit weaker)
const JUMP_VELOCITY := -280.0   # jump strength (negative = up)
const JUMP_CUT := 0.45          # let go of jump early -> keep only 45% of upward speed
const FALL_GRAVITY := 1.5       # fall faster than we rise: feels snappy, not floaty
const MAX_FALL_SPEED := 380.0
const COYOTE_TIME := 0.1        # can still jump this long after running off a ledge
const JUMP_BUFFER := 0.12       # pressing jump this early before landing still counts
const MAX_JUMPS := 2            # 2 = double jump
const STOMP_BOUNCE := -230.0    # bounce after stomping an enemy
const ATTACK_COOLDOWN := 0.35   # seconds between sword swings
const ATTACK_ACTIVE := 0.15     # how long one swing can hit things

var jumps_left := MAX_JUMPS
var coyote_timer := 0.0
var buffer_timer := 0.0
var was_on_floor := true
var double_jumping := false
var is_dead := false
var attack_timer := 0.0   # cooldown left
var attack_active := 0.0  # hit window left
var attacking := false    # true while the swing animation plays

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dust: CPUParticles2D = $Dust
@onready var slash: Area2D = $Slash

func _ready() -> void:
	sprite.animation_finished.connect(_on_sprite_animation_finished)
	# Came back after dying? Start at the last checkpoint.
	if LevelManager.has_checkpoint():
		global_position = LevelManager.checkpoint + Vector2(0, -16)
		var camera := get_node_or_null("Camera2D")
		if camera:
			camera.reset_smoothing.call_deferred()

func _physics_process(delta: float) -> void:
	if is_dead:
		# no collisions while dying: just fly up and fall off the screen
		velocity += get_gravity() * delta
		position += velocity * delta
		return
	_apply_gravity(delta)
	_handle_jump(delta)
	_handle_run(delta)
	_handle_attack(delta)
	move_and_slide()
	_check_landing()
	_update_animation()

func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps_left = MAX_JUMPS
		double_jumping = false
	else:
		coyote_timer -= delta
		var gravity := get_gravity()
		if velocity.y > 0.0:
			gravity *= FALL_GRAVITY
		velocity += gravity * delta
		velocity.y = minf(velocity.y, MAX_FALL_SPEED)

func _handle_jump(delta: float) -> void:
	buffer_timer -= delta
	if Input.is_action_just_pressed("jump"):
		buffer_timer = JUMP_BUFFER
	if buffer_timer > 0.0:
		if coyote_timer > 0.0:
			_jump(false)
		elif jumps_left > 0:
			_jump(true)
	# Variable jump height: releasing early makes a short hop.
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT

func _jump(in_air: bool) -> void:
	velocity.y = JUMP_VELOCITY
	buffer_timer = 0.0
	coyote_timer = 0.0
	if in_air:
		# Running off a ledge uses up the ground jump, so only one air jump is left.
		jumps_left = mini(jumps_left, MAX_JUMPS - 1) - 1
		double_jumping = true
		sprite.play("jump")  # the roll animation
	else:
		jumps_left = MAX_JUMPS - 1
	AudioManager.play_sfx("jump")
	dust.restart()

func _handle_run(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var accel := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	if direction == 0.0 and is_on_floor():
		accel = FRICTION
	velocity.x = move_toward(velocity.x, direction * SPEED, accel * delta)
	if direction != 0.0:
		sprite.flip_h = direction < 0.0

# ---------- Sword slash ----------
func _handle_attack(delta: float) -> void:
	attack_timer -= delta
	if Input.is_action_just_pressed("attack") and attack_timer <= 0.0:
		attack_timer = ATTACK_COOLDOWN
		attack_active = ATTACK_ACTIVE
		var facing := -1.0 if sprite.flip_h else 1.0
		# put the hit box and the arc on the side we're facing
		$Slash/CollisionShape2D.position.x = 18.0 * facing
		attacking = true
		sprite.play("attack")  # Movi swings the sword (knight_attack.png)
		AudioManager.play_sfx("slash")
	if attack_active > 0.0:
		attack_active -= delta
		# anything on the Enemy layer inside the arc gets hit
		for area in slash.get_overlapping_areas():
			var enemy := area.get_parent()
			if enemy.has_method("hurt"):
				enemy.hurt()

func _check_landing() -> void:
	var on_floor := is_on_floor()
	if on_floor and not was_on_floor:
		dust.restart()  # little puff when we land
	was_on_floor = on_floor

func _update_animation() -> void:
	if attacking:
		return  # let the swing finish
	if is_on_floor():
		sprite.play("idle" if absf(velocity.x) < 5.0 else "run")
	elif double_jumping and sprite.animation == "jump" and sprite.is_playing():
		pass  # let the roll finish
	elif velocity.y < 0.0:
		sprite.play("rise")
	else:
		sprite.play("fall")

func _on_sprite_animation_finished() -> void:
	if sprite.animation == "attack":
		attacking = false

# Called by enemies when we land on them.
func bounce() -> void:
	velocity.y = STOMP_BOUNCE
	jumps_left = MAX_JUMPS - 1
	double_jumping = false

# Called by anything that kills the player (killzones, enemies).
func die() -> void:
	if is_dead:
		return
	is_dead = true
	AudioManager.play_sfx("hurt")
	Settings.vibrate(200)
	$CollisionShape2D.set_deferred("disabled", true)
	velocity = Vector2(0, -200)
	sprite.play("death")
	var camera := get_node_or_null("Camera2D")
	if camera and camera.has_method("shake"):
		camera.shake(4.0, 0.3)
	Engine.time_scale = 0.5
	# wait 0.9 real seconds (ignores the slow motion)
	await get_tree().create_timer(0.9, true, false, true).timeout
	Engine.time_scale = 1.0
	LevelManager.player_died()
