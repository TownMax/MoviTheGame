extends Node2D
# A small living scene behind the menus.
# It always sits at the bottom-centre of the screen and zooms in
# so the pixel art stays sharp on any screen size.

const VIEW_HEIGHT := 216.0  # how many game pixels tall the view should be

func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size := get_viewport_rect().size
	var zoom := maxf(1.0, floorf(size.y / VIEW_HEIGHT))
	scale = Vector2(zoom, zoom)
	position = Vector2(size.x / 2.0, size.y)
