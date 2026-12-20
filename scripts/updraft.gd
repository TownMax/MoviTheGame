extends Area2D
# Leaf updraft: a column of rising wind that lifts Movi (it turns gravity upside down inside).
# on_time = 0 keeps it blowing all the time.
@export var size := Vector2(48, 160)
@export var lift := 520.0
@export var on_time := 0.0
@export var off_time := 1.4
@export var start_delay := 0.0
var t := 0.0
var on := true

func _ready() -> void:
	t = -start_delay
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(size.x / 2.0, -size.y / 2.0)
	$Leaves.position = Vector2(size.x / 2.0, 0)
	$Leaves.emission_rect_extents = Vector2(size.x / 2.0, 4)
	$Leaves.lifetime = size.y / 110.0
	gravity_direction = Vector2(0, -1)
	gravity = lift
	_toggle(on)

func _toggle(v: bool) -> void:
	on = v
	gravity_space_override = Area2D.SPACE_OVERRIDE_REPLACE if v else Area2D.SPACE_OVERRIDE_DISABLED
	$Leaves.emitting = v

func _physics_process(delta: float) -> void:
	if on_time <= 0.0:
		return
	t += delta
	if t > (on_time if on else off_time):
		t = 0.0
		_toggle(not on)
