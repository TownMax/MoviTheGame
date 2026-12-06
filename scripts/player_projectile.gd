extends Area2D
# Boomerang (flies out and comes back) or Bow arrow (straight, far).
var mode := "bow"
var direction := 1.0
var owner_player: Node2D
var t := 0.0
var hit := {}

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	if mode == "bow":
		var at := load("res://assets/sprites/arrow.png") as Texture2D
		$Sprite2D.texture = at
		$Sprite2D.flip_h = direction > 0.0
	else:
		$Sprite2D.texture = load("res://assets/sprites/icon_boomerang.png")

func _physics_process(delta: float) -> void:
	t += delta
	if mode == "bow":
		position.x += direction * 300.0 * delta
		if t > 1.5:
			queue_free()
	else:
		$Sprite2D.rotation += delta * 20.0
		if t < 0.4:
			position.x += direction * 260.0 * delta
		elif is_instance_valid(owner_player):
			position = position.move_toward(owner_player.global_position, 300.0 * delta)
			if position.distance_to(owner_player.global_position) < 10.0:
				queue_free()
		else:
			queue_free()

func _on_area_entered(area: Area2D) -> void:
	var target: Node = area if area.has_method("hurt") else area.get_parent()
	if target.has_method("hurt") and not hit.has(target):
		hit[target] = true
		target.hurt()
		if mode == "bow":
			queue_free()

func _on_body_entered(_body: Node2D) -> void:
	if mode == "bow":
		queue_free()   # arrows stop at walls
	else:
		t = maxf(t, 0.4)   # boomerang bounces back
