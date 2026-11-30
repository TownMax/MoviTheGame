extends Camera2D

# Keeps the camera inside the level, so players never see past its edges.
func _ready() -> void:
	var world: TileMapLayer = owner.get_node("World")
	var rect := world.get_used_rect()
	if rect.size == Vector2i.ZERO:
		return
	var tile := world.tile_set.tile_size
	limit_left = rect.position.x * tile.x
	limit_right = rect.end.x * tile.x
	limit_bottom = rect.end.y * tile.y
