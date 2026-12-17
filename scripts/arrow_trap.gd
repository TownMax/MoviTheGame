extends StaticBody2D
# A stone block that shoots arrows. direction -1 = left, 1 = right.

const ARROW := preload("res://scenes/arrow.tscn")
@export var interval := 2.0
@export var start_delay := 0.0
@export var direction := -1
@export var arrow_speed := 150.0

func _ready() -> void:
	$Timer.timeout.connect(_shoot)
	$Timer.start(start_delay + 0.6)

func _shoot() -> void:
	$Timer.start(interval)
	if not $VisibleOnScreenNotifier2D.is_on_screen():
		return   # only shoot when the player can see it (fair!)
	var arrow := ARROW.instantiate()
	arrow.direction = direction
	arrow.speed = arrow_speed
	arrow.position = position + Vector2(direction * 16, 0)
	get_parent().add_child(arrow)

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
