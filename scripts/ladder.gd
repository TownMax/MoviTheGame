@tool
extends Area2D
# Climbable ladder. Origin = top-left. Set "height" in tiles.
@export_range(1, 30) var height := 4:
	set(v):
		height = v
		_resize()

func _ready() -> void:
	_resize()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_enter)
		body_exited.connect(_on_exit)

func _on_enter(b: Node2D) -> void:
	if "ladders" in b:
		b.ladders += 1
		b.current_ladder = self

func _on_exit(b: Node2D) -> void:
	if "ladders" in b:
		b.ladders -= 1

func _resize() -> void:
	if not is_node_ready():
		return
	$Sprite2D.region_rect = Rect2(0, 0, 16, 16 * height)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 16 * height)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(7, 8 * height)

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("ladder")

func center_x() -> float:
	return global_position.x + 7.0
