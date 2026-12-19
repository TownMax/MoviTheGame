extends StaticBody2D
# A wall of purple magic. It opens when its Shade crystal (same link) is broken.
@export var link := 0
@export var height := 7

func _ready() -> void:
	add_to_group("barrier_%d" % link)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 16 * height)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(8, 8 * height)
	$Sprite2D.region_rect = Rect2(0, 0, 16, 16 * height)

func open() -> void:
	$CollisionShape2D.set_deferred("disabled", true)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text("Shade's link is broken! The way is open.", self)
	get_tree().create_timer(2.0).timeout.connect(sky.hide_text.bind(self))
