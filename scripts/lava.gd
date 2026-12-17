@tool
extends Area2D
# Bubbling lava. Origin = top-left of the lava surface. "count" = width in tiles.
@export_range(1, 40) var count := 3:
	set(v):
		count = v
		_resize()

func _ready() -> void:
	_resize()
	if not Engine.is_editor_hint():
		body_entered.connect(_burn)

func _burn(b: Node2D) -> void:
	if b.has_method("die"):
		b.die()

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")

func _process(delta: float) -> void:
	$Sprite2D.region_rect.position.x = fmod($Sprite2D.region_rect.position.x + delta * 10.0, 32.0)

func _resize() -> void:
	if not is_node_ready():
		return
	$Sprite2D.region_rect = Rect2(0, 0, 16 * count, 16)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16 * count, 12)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(8 * count, 8)
