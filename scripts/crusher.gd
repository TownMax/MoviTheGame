extends AnimatableBody2D
# A spiked block that slams in its "down" direction and slowly pulls back.
# Rotate the node to slam sideways: two crushers rotated -90 and 90 facing
# each other make closing spike walls.

@export var travel := 48.0        # how far it slams (pixels)
@export var wait_open := 1.2      # pause before slamming
@export var wait_closed := 0.4    # pause after slamming
@export var slam_time := 0.15     # slam speed (smaller = faster)
@export var rise_time := 0.9      # pull-back speed
@export var start_delay := 0.0    # offset so several crushers don't move together

func _ready() -> void:
	$KillArea.body_entered.connect(_on_kill_area_body_entered)
	var start := position
	var dir := Vector2.DOWN.rotated(rotation)
	var delay := create_tween()
	delay.tween_interval(maxf(start_delay, 0.01))
	delay.tween_callback(_start_loop.bind(start, dir))

func _start_loop(start: Vector2, dir: Vector2) -> void:
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(wait_open)
	tween.tween_property(self, "position", start + dir * travel, slam_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(wait_closed)
	tween.tween_property(self, "position", start, rise_time).set_trans(Tween.TRANS_SINE)

func _on_kill_area_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
