extends Area2D
# Lantern darkness: inside this zone the forest goes dark and only Pip's lantern
# (a light around Movi) shows the way. Hazards inside glow softly so they're never hidden.
@export var size := Vector2(320, 400)
@export var radius := 1.0   # lantern size (1.0 = about 120 px)
const DARK := Color(0.09, 0.08, 0.14)
static var glow_tex: Texture2D

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(size.x / 2.0, -size.y / 2.0 + 48.0)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	_mark_hazards.call_deferred()

static func glow() -> Texture2D:
	if glow_tex == null:
		var g := GradientTexture2D.new()
		g.width = 128
		g.height = 128
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(1.0, 0.5)
		var grad := Gradient.new()
		grad.set_color(0, Color(1, 1, 1, 1))
		grad.set_color(1, Color(1, 1, 1, 0))
		g.gradient = grad
		glow_tex = g
	return glow_tex

func _light(energy: float, scale_: float, color: Color) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = glow()
	l.texture_scale = scale_
	l.energy = energy
	l.color = color
	return l

func _mark_hazards() -> void:   # a soft amber glow on every hazard in the zone
	var r := Rect2(global_position + Vector2(0, -size.y + 48.0), size)
	for n in get_parent().get_children():
		if n is Node2D and n != self and r.has_point(n.global_position):
			var f: String = n.scene_file_path
			if n.is_in_group("hazard") or "spikes" in f or "trap" in f or "crusher" in f or "crystal" in f or "switch" in f or "checkpoint" in f or "stash" in f:
				n.add_child(_light(0.9, 0.7, Color(1, 0.75, 0.4)))

func _canvas() -> CanvasModulate:
	var cm := get_tree().current_scene.get_node_or_null("Darkness") as CanvasModulate
	if cm == null:
		cm = CanvasModulate.new()
		cm.name = "Darkness"
		get_tree().current_scene.add_child(cm)
	return cm

func _on_enter(b: Node2D) -> void:
	if not b.has_method("die"):
		return
	var lantern := b.get_node_or_null("Lantern") as PointLight2D
	if lantern == null:
		lantern = _light(0.0, 2.0 * radius, Color(1, 0.9, 0.65))
		lantern.name = "Lantern"
		lantern.position = Vector2(0, -8)
		b.add_child(lantern)
	create_tween().tween_property(lantern, "energy", 1.3, 0.5)
	create_tween().tween_property(_canvas(), "color", DARK, 0.6)

func _on_exit(b: Node2D) -> void:
	if not b.has_method("die") or not is_inside_tree():
		return
	var lantern := b.get_node_or_null("Lantern") as PointLight2D
	if lantern:
		create_tween().tween_property(lantern, "energy", 0.0, 0.5)
	create_tween().tween_property(_canvas(), "color", Color.WHITE, 0.6)
