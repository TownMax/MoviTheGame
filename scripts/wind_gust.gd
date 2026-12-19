extends Area2D
# Wind gust: blows on and off, pushing Movi sideways (no damage). push < 0 = towards the left.
@export var size := Vector2(160, 144)
@export var push := -60.0
@export var on_time := 2.2
@export var off_time := 1.6
@export var start_delay := 0.0
var t := 0.0
var on := false

func _ready() -> void:
	t = -start_delay
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = size / 2.0
	$Lines.position = size / 2.0
	$Lines.emission_rect_extents = size / 2.0
	$Lines.direction = Vector2(signf(push), 0)

func _physics_process(delta: float) -> void:
	t += delta
	if t > (on_time if on else off_time):
		t = 0.0
		on = not on
		$Lines.emitting = on
	if on:
		for b in get_overlapping_bodies():
			if "wind_push" in b:
				b.wind_push += push
