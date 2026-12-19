extends Parallax2D
# Scales the valley backdrop so it fills the screen on phones, tablets and computers alike.
func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var s := maxf(get_viewport_rect().size.y * 0.65 / 300.0, 0.8)   # the backdrop is not zoomed by the camera: fill the part above the ground
	if not is_equal_approx($Fit.scale.x, s):
		$Fit.scale = Vector2(s, s)
		repeat_size = Vector2(1800.0 * s, 0)
