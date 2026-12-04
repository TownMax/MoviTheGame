extends TileMapLayer
# Paint fake walls on this layer: they look solid but you walk right through.
# They fade when you're inside, so you can see the hidden tunnel.

var found := false

func _ready() -> void:
	collision_enabled = false
	var used := get_used_rect()
	if used.size == Vector2i.ZERO:
		return
	var tile := Vector2(tile_set.tile_size)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(used.size) * tile
	shape.shape = box
	shape.position = (Vector2(used.position) + Vector2(used.size) / 2.0) * tile
	area.add_child(shape)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		if not found:
			found = true
			AudioManager.play_sfx("powerup")
		create_tween().tween_property(self, "modulate:a", 0.3, 0.25)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("die"):
		create_tween().tween_property(self, "modulate:a", 1.0, 0.25)
