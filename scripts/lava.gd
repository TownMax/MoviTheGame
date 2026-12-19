@tool
extends Area2D
# Bubbling lava. Origin = top-left of the lava surface. "count" = width in tiles.
# Art: 4 seamless 32 px frames (2x detail), drawn at half size so it stays crisp on every screen.
const FRAMES := [preload("res://assets/sprites/lava_f0.png"), preload("res://assets/sprites/lava_f1.png"),
		preload("res://assets/sprites/lava_f2.png"), preload("res://assets/sprites/lava_f3.png")]
@export_range(1, 40) var count := 3:
	set(v):
		count = v
		_resize()
var t := 0.0

func _ready() -> void:
	_resize()
	t = randf() * 2.0
	if not Engine.is_editor_hint():
		body_entered.connect(_burn)

func _burn(b: Node2D) -> void:
	if b.has_method("die"):
		b.die()

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")

func _process(delta: float) -> void:
	t += delta
	$Sprite2D.texture = FRAMES[int(t * 5.0) % 4]
	$Sprite2D.region_rect.position.x = fmod(t * 6.0, 32.0)   # a slow, lazy flow

func _resize() -> void:
	if not is_node_ready():
		return
	$Sprite2D.region_rect = Rect2(0, 0, 32 * count, 32)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16 * count, 12)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(8 * count, 8)
	$Glow.position = Vector2(8 * count, 0)
	$Glow.emission_rect_extents = Vector2(8 * count, 1)
