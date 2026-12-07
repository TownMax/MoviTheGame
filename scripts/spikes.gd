@tool
extends Area2D
# A row of spikes. Place it ON the ground (origin = bottom-left corner)
# and set "count" in the Inspector to make the row longer.

@export_range(1, 32) var count := 1:
	set(value):
		count = value
		_resize()

func _ready() -> void:
	_resize()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)

func _resize() -> void:
	if not is_node_ready():
		return
	$Sprite2D.region_rect = Rect2(0, 0, 16 * count, 16)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16 * count - 4, 7)   # a little smaller than the art = fair
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(8 * count, -3.5)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
