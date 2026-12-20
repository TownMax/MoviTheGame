extends Node2D
# Timed switch: hit it and every root gate with the same link opens for a few seconds.
@export var link := 0
@export var open_time := 8.0
var cool := 0.0

func _process(delta: float) -> void:
	cool -= delta

func hurt() -> void:
	if cool > 0.0:
		return
	cool = 0.6
	$Sprite2D.frame = 1
	AudioManager.play_sfx("powerup")
	for g in get_tree().get_nodes_in_group("gate_%d" % link):
		g.open_for(open_time)
	_tip("The root gate is open... RUN! (%d seconds)" % int(open_time), 2.0)
	get_tree().create_timer(open_time).timeout.connect(func() -> void:
		if is_instance_valid(self):
			$Sprite2D.frame = 0)

func _tip(text: String, time := 2.2) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(time).timeout.connect(func() -> void:
		if is_instance_valid(sky) and is_instance_valid(self):
			sky.hide_text(self))
