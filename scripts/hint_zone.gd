extends Area2D
# Walk into this box and a hint drops from the sky.
# Origin = bottom-left corner on the ground. Set the size in the Inspector.

@export_multiline var pc_text := ""
@export_multiline var phone_text := ""   # leave empty to reuse pc_text
@export var size := Vector2(96, 128)

const SKY_HINT := preload("res://scenes/ui/sky_hint.tscn")

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(size.x / 2.0, -size.y / 2.0)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		var text := phone_text if Settings.is_phone() and phone_text != "" else pc_text
		_sky().show_text(text, self)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("die"):
		_sky().hide_text(self)

# One shared popup per level, created the first time it's needed.
func _sky() -> Node:
	var scene := get_tree().current_scene
	var sky := scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = SKY_HINT.instantiate()
		scene.add_child(sky)
	return sky
