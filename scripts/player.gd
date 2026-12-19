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
# --- chosen character (Shop) ---
var char_id := "knight"
var speed_mult := 1.0
var jump_mult := 1.0
var power_timer := 0.0     # power cooldown
var dashing := false       # Rogue: Shadow Dash (can't be hurt)
var dash_time := 0.0
var dash_dir := 1.0
var weapon_index := 0
var ladders := 0          # ladders we're touching
var wind_push := 0.0   # sideways push from wind (Chapter 2)
var invulnerable := false  # blinking after a hit
var safe_points: Array[Vector2] = []   # recent spots on wide, safe ground
var safe_timer := 0.0
var held: Sprite2D        # hammer / bow shown in hand
var climbing := false
var climb_dir := 0.0
var current_ladder: Node2D
var last_ground := Vector2.INF   # where we last stood on solid tiles
const PROJECTILE := preload("res://scenes/player_projectile.tscn")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dust: CPUParticles2D = $Dust
@onready var slash: Area2D = $Slash

func _ready() -> void:
	sprite.animation_finished.connect(_on_sprite_animation_finished)
	_load_character()
	LevelManager.reset_inputs()   # after a respawn too
	safe_points.append(global_position)   # the start is safe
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
	if _handle_climb():
		return
	_apply_gravity(delta)
	_handle_jump(delta)
	_handle_run(delta)
	_handle_attack(delta)
	_handle_power(delta)
	move_and_slide()
	if global_position.y > 900.0:
		fall_out()  # safety net: fell out of the world
	_track_safe(delta)
	if is_on_floor() and not climbing and _surface_below(global_position) != INF:
		last_ground = global_position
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
		# Ranger: Glide - hold jump while falling to float
		if char_id == "ranger" and velocity.y > 55.0 and Input.is_action_pressed("jump"):
			velocity.y = 55.0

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
	velocity.y = JUMP_VELOCITY * jump_mult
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
	velocity.x = move_toward(velocity.x, direction * SPEED * speed_mult + wind_push, accel * delta)
	wind_push = 0.0   # wind gusts / puff clouds set this every frame
	if direction != 0.0:
		sprite.flip_h = direction < 0.0

# ---------- Sword slash ----------
func _handle_attack(delta: float) -> void:
	attack_timer -= delta
	if Input.is_action_just_pressed("switch_weapon") and weapons().size() > 1:
		weapon_index += 1
		AudioManager.play_sfx("tap")
		_show_weapon()
	if Input.is_action_just_pressed("attack") and attack_timer <= 0.0 and current_weapon() != "sword":
		_use_weapon(current_weapon())
		return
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
	if sprite.animation == "attack" or sprite.animation == "throw":
		attacking = false

# Called by enemies when we land on them.
func bounce() -> void:
	velocity.y = STOMP_BOUNCE
	jumps_left = MAX_JUMPS - 1
	double_jumping = false

# Called by anything that kills the player (killzones, enemies).
func die() -> void:
	if is_dead or dashing or invulnerable:
		return
	if LevelManager.in_tutorial or LevelManager.lives > 1:
		_take_hit()
		return
	_final_death()

# Falling out of the world: back to the last safe ground (costs a heart).
func fall_out() -> void:
	if is_dead:
		return
	if LevelManager.in_tutorial or LevelManager.lives > 1:
		invulnerable = false
		force_respawn = true
		_take_hit()
	else:
		_final_death()

var force_respawn := false

func _take_hit() -> void:
	if not LevelManager.in_tutorial:
		LevelManager.lives -= 1
	var hud := get_tree().current_scene.get_node_or_null("HUD")
	if hud:
		hud.set_lives(LevelManager.lives)
	AudioManager.play_sfx("hurt")
	Settings.vibrate(120)
	var camera := get_node_or_null("Camera2D")
	if camera and camera.has_method("shake"):
		camera.shake(3.0, 0.2)
	invulnerable = true
	dashing = false
	var ref := last_ground if last_ground != Vector2.INF else _safe_point()
	if force_respawn or (ref != Vector2.INF and global_position.y > ref.y + 30.0):
		force_respawn = false
		global_position = _edge_respawn()   # fell in a ditch: back at its edge
		velocity = Vector2.ZERO
	else:
		velocity = Vector2(_away_from_danger() * 160.0, -180.0)   # knocked AWAY from what hit us
	var t := create_tween()
	for i in 8:
		t.tween_property(sprite, "modulate:a", 0.25, 0.1)
		t.tween_property(sprite, "modulate:a", 1.0, 0.1)
	t.tween_callback(_end_invulnerable)

func _end_invulnerable() -> void:
	invulnerable = false

func _final_death() -> void:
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

# ---------- Characters from the Shop ----------
func _load_character() -> void:
	char_id = SaveData.selected_character
	var c: Dictionary = GameData.CHARACTERS.get(char_id, GameData.CHARACTERS["knight"])
	var lvl: int = SaveData.character_levels.get(char_id, 0)
	speed_mult = c.speed + c.per_level.speed * lvl
	jump_mult = c.jump + c.per_level.jump * lvl
	var frames: SpriteFrames = sprite.sprite_frames.duplicate()
	if char_id != "knight":   # same animations, recoloured sheets
		var sheet: Texture2D = load(c.sheet)
		var attack_sheet: Texture2D = load(String(c.sheet).replace(".png", "_attack.png"))
		for anim in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				var tex := frames.get_frame_texture(anim, i)
				if tex is AtlasTexture:
					var copy: AtlasTexture = tex.duplicate()
					copy.atlas = attack_sheet if anim == "attack" else sheet
					frames.set_frame(anim, i, copy, frames.get_frame_duration(anim, i))
	# "throw": the lunge without a sword (boomerang, bow, hammer)
	var empty_path := "res://assets/sprites/knight_attack_empty.png" if char_id == "knight" else String(c.sheet).replace(".png", "_attack_empty.png")
	var empty: Texture2D = load(empty_path)
	frames.add_animation("throw")
	frames.set_animation_loop("throw", false)
	frames.set_animation_speed("throw", 16.0)
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = empty
		at.region = Rect2(i * 48, 0, 48, 32)
		frames.add_frame("throw", at)
	sprite.sprite_frames = frames
	held = Sprite2D.new()
	held.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	held.hide()
	add_child(held)
	_show_weapon.call_deferred()

# Rogue: Shadow Dash.  Mage: Fire Burst.  (Knight: stomp, Ranger: glide = automatic)
func _handle_power(delta: float) -> void:
	power_timer -= delta
	if dashing:
		dash_time -= delta
		velocity = Vector2(dash_dir * 340.0, 0.0)
		if dash_time <= 0.0:
			dashing = false
			modulate.a = 1.0
	if not Input.is_action_just_pressed("power") or power_timer > 0.0:
		return
	match char_id:
		"rogue":
			dashing = true
			dash_time = 0.25
			dash_dir = -1.0 if sprite.flip_h else 1.0
			power_timer = 1.5
			modulate.a = 0.45
			AudioManager.play_sfx("slash")
		"mage":
			power_timer = 4.0
			_area_damage(80.0, 80.0, Color(1, 0.55, 0.15))

# Hurt every enemy close by (Fire Burst, Hammer).
func _area_damage(width: float, height: float, color: Color) -> void:
	for n in get_tree().current_scene.get_children():
		if n.has_method("hurt") and n is Node2D:
			var d: Vector2 = (n as Node2D).global_position - global_position
			if absf(d.x) < width and absf(d.y) < height:
				n.hurt()
	var burst := CPUParticles2D.new()
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 40
	burst.lifetime = 0.5
	burst.spread = 180.0
	burst.initial_velocity_min = 120.0
	burst.initial_velocity_max = 200.0
	burst.gravity = Vector2.ZERO
	burst.scale_amount_max = 3.0
	burst.color = color
	burst.global_position = global_position
	get_parent().add_child(burst)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)
	var camera := get_node_or_null("Camera2D")
	if camera and camera.has_method("shake"):
		camera.shake(2.5, 0.25)
	AudioManager.play_sfx("stomp")

# ---------- Weapons from the Shop (switch with Q / L) ----------
func weapons() -> Array:
	return ["sword", "bow"] if LevelManager.in_tutorial else SaveData.equipped_weapons

func current_weapon() -> String:
	var eq: Array = weapons()
	if eq.is_empty():
		return "sword"
	var w: String = eq[weapon_index % eq.size()]
	return w if GameData.WEAPONS.has(w) else "sword"   # never return a weapon the game doesn't know

func _show_weapon() -> void:
	var hud := get_tree().current_scene.get_node_or_null("HUD")
	if hud and hud.has_method("set_weapon"):
		hud.set_weapon(current_weapon())

func _use_weapon(w: String) -> void:
	attack_timer = GameData.WEAPONS[w].cooldown
	attacking = true
	sprite.play("throw")   # no sword in hand for other weapons
	var facing := -1.0 if sprite.flip_h else 1.0
	if w == "hammer" or w == "bow":
		held.texture = load(GameData.WEAPONS[w].icon)
		held.flip_h = facing < 0.0
		held.position = Vector2(12.0 * facing, 2.0)
		held.rotation = -1.8 * facing if w == "hammer" else 0.0
		held.show()
		var t := create_tween()
		if w == "hammer":
			t.tween_property(held, "rotation", 0.9 * facing, 0.16).set_trans(Tween.TRANS_BACK)
			t.tween_interval(0.12)
		else:
			t.tween_interval(0.25)
		t.tween_callback(held.hide)
	match w:
		"boomerang", "bow":
			var p := PROJECTILE.instantiate()
			p.mode = w
			p.direction = facing
			p.owner_player = self
			p.global_position = global_position + Vector2(facing * 10.0, 2.0)
			get_parent().add_child(p)
			AudioManager.play_sfx("slash")
		"hammer":
			_area_damage(56.0, 28.0, Color(0.85, 0.75, 0.55))

# ---------- Ladders: up/down (W/S, arrows, joystick) to climb, jump to let go ----------
func _handle_climb() -> bool:
	var up := Input.get_action_strength("move_up") > 0.35
	var down := Input.get_action_strength("move_down") > 0.35
	if ladders <= 0:
		if climbing and climb_dir < 0.0:
			_top_out()             # climbed past the top: step onto the ledge
		climbing = false
		if down and is_on_floor():
			_grab_ladder_below()   # standing next to a ladder top: climb down
		return false
	if not climbing and (up or (down and not is_on_floor())):
		climbing = true
		if current_ladder:
			global_position.x = current_ladder.center_x()
	if not climbing:
		return false
	if Input.is_action_just_pressed("jump"):
		climbing = false
		_jump(false)
		return false
	climb_dir = -1.0 if up else (1.0 if down else 0.0)
	velocity.y = climb_dir * 95.0
	velocity.x = 0.0 if climb_dir != 0.0 else Input.get_axis("move_left", "move_right") * 60.0
	jumps_left = MAX_JUMPS
	move_and_slide()
	if sprite.animation != "idle":
		sprite.play("idle")
	if is_on_floor() and climb_dir > 0.0:
		climbing = false   # reached the bottom
	return true

# At the top of a ladder: land on whichever side has ground.
func _top_out() -> void:
	if current_ladder == null:
		return
	var space := get_world_2d().direct_space_state
	for side in [1.0, -1.0] if not sprite.flip_h else [-1.0, 1.0]:
		var from := Vector2(current_ladder.center_x() + side * 18.0, global_position.y - 8.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 40), 1))
		if not hit.is_empty():
			global_position = Vector2(from.x, hit.position.y - 13.0)
			velocity = Vector2.ZERO
			return

# Pressing down at a ledge next to a ladder grabs it (no more falling past it).
func _grab_ladder_below() -> void:
	var feet := global_position.y + 12.0
	for l in get_tree().get_nodes_in_group("ladder"):
		var lx: float = l.center_x()
		if absf(lx - global_position.x) < 26.0 and l.global_position.y >= feet - 20.0 and l.global_position.y <= feet + 8.0:
			global_position = Vector2(lx, l.global_position.y + 14.0)
			climbing = true
			climb_dir = 1.0
			current_ladder = l
			velocity = Vector2.ZERO
			return

# ---------- Safe respawn points ----------
# A spot is remembered only after standing still-ish on it for a moment, with solid
# ground about 2 blocks to BOTH sides (so never at a pit edge) and no danger nearby.
func _track_safe(delta: float) -> void:
	if is_on_floor() and not climbing and not invulnerable and _wide_ground() and not _near_hazard(global_position):
		safe_timer += delta
		if safe_timer >= 0.3:
			safe_timer = 0.0
			if safe_points.is_empty() or safe_points.back().distance_to(global_position) > 20.0:
				safe_points.append(global_position)
				if safe_points.size() > 8:
					safe_points.pop_front()
	else:
		safe_timer = 0.0

func _wide_ground() -> bool:
	var space := get_world_2d().direct_space_state
	for dx in [-40.0, -16.0, 16.0, 40.0]:
		var from := global_position + Vector2(dx, 6.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 16), 1))
		if hit.is_empty() or not hit.collider is TileMapLayer:
			return false
	return true

func _hazard_distance(h: Node2D, pos: Vector2) -> float:
	var half := 0.0
	var hx := h.global_position.x
	if "count" in h:   # a row of spikes
		half = h.count * 8.0
		hx += half
	return Vector2(maxf(absf(hx - pos.x) - half, 0.0), absf(h.global_position.y - pos.y)).length()

func _near_hazard(pos: Vector2, radius := 64.0) -> bool:
	for h in get_tree().get_nodes_in_group("hazard"):
		if h is Node2D and _hazard_distance(h, pos) < radius:
			return true
	return false

# Newest remembered spot that is still clear of danger (enemies move!).
func _safe_point() -> Vector2:
	for i in range(safe_points.size() - 1, -1, -1):
		if not _near_hazard(safe_points[i]):
			return safe_points[i]
	return safe_points[0] if not safe_points.is_empty() else Vector2.INF

func _away_from_danger() -> float:
	var best := INF
	var dir := 1.0 if sprite.flip_h else -1.0
	for h in get_tree().get_nodes_in_group("hazard"):
		if h is Node2D:
			var d := _hazard_distance(h, global_position)
			if d < best:
				best = d
				var hx: float = h.global_position.x + (h.count * 8.0 if "count" in h else 0.0)
				dir = 1.0 if global_position.x >= hx else -1.0
	return dir

# Solid tile directly under this point's centre (not just a corner)? Returns its top y.
func _surface_below(pos: Vector2) -> float:
	var from := pos + Vector2(0, -6)
	var hit := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 30), 1))
	if hit.is_empty() or not hit.collider is TileMapLayer:
		return INF
	return hit.position.y

# The edge we jumped/fell from, moved one tile back from the drop, if it's solid and
# not next to danger; otherwise the newest safe spot.
func _edge_respawn() -> Vector2:
	if last_ground != Vector2.INF:
		var away := -1.0 if global_position.x > last_ground.x else 1.0
		for back in [16.0, 28.0, 40.0]:
			var p := last_ground + Vector2(away * back, 0)
			var top := _surface_below(p)
			if top != INF and not _near_hazard(p, 28.0):
				return Vector2(p.x, top - 13.0)
	var safe := _safe_point()
	return safe if safe != Vector2.INF else global_position
