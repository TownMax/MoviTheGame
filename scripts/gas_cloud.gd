extends Area2D
# Poison gas from the Toad Baron: hurts on touch, fades away.
@export var life := 2.4

func _ready() -> void:
	body_entered.connect(_on_body)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.6, 1.6), 0.6).from(Vector2(0.3, 0.3))
	t.tween_interval(life - 1.0)
	t.tween_property(self, "modulate:a", 0.0, 0.4)
	t.tween_callback(queue_free)

func _on_body(b: Node2D) -> void:
	if b.has_method("die"):
		b.die()

# Movi never respawns next to anything in this group.
func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		add_to_group("hazard")
