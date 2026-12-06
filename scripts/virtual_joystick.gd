extends Control
# Floating joystick: touch anywhere on the left part of the screen and drag.
# Left/right move Movi (with analog strength); up/down are ready for ladders.

@export var radius := 90.0
@export var deadzone := 0.25
var touch := -1
var base := Vector2.ZERO
var knob := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _rest_pos() -> Vector2:
	return Vector2(180, size.y - 170)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch == -1 and event.position.x < get_viewport_rect().size.x * 0.45:
			touch = event.index
			base = event.position
			knob = Vector2.ZERO
		elif not event.pressed and event.index == touch:
			touch = -1
			knob = Vector2.ZERO
		_apply()
	elif event is InputEventScreenDrag and event.index == touch:
		knob = (event.position - base).limit_length(radius)
		_apply()

func _apply() -> void:
	var v := knob / radius
	_set_action("move_left", -v.x)
	_set_action("move_right", v.x)
	_set_action("move_up", -v.y)
	_set_action("move_down", v.y)
	queue_redraw()

func _set_action(action: String, strength: float) -> void:
	if not InputMap.has_action(action):
		return
	if strength > deadzone:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _draw() -> void:
	var c := base if touch != -1 else _rest_pos()
	draw_circle(c, radius, Color(1, 1, 1, 0.12))
	draw_arc(c, radius, 0, TAU, 64, Color(0.25, 0.25, 0.3, 0.75), 8.0, true)
	draw_circle(c + knob, 40.0, Color(0.3, 0.3, 0.35, 0.8))
	draw_circle(c + knob, 32.0, Color(0.85, 0.85, 0.88, 0.85))
