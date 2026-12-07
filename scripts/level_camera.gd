extends Camera2D

var shake_strength := 0.0
var shake_time := 0.0

# Keeps the camera inside the level, so players never see past its edges.
func _ready() -> void:
	# (phones/tablets: the whole game is scaled up by Settings.apply_ui_scale / content_scale_factor)
	var world: TileMapLayer = owner.get_node("World")
	var rect := world.get_used_rect()
	if rect.size == Vector2i.ZERO:
		return
	var tile := world.tile_set.tile_size
	limit_left = rect.position.x * tile.x
	limit_right = rect.end.x * tile.x
	limit_bottom = rect.end.y * tile.y

# Shake the screen for a moment (used when the player dies).
func shake(strength: float, duration: float) -> void:
	shake_strength = strength
	shake_time = duration

func _process(delta: float) -> void:
	if shake_time > 0.0:
		shake_time -= delta
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
	else:
		offset = Vector2.ZERO
