extends Node2D
# Wall lever: hit it to lower every drawbridge with the same link.
@export var link := 0
var pulled := false

func _ready() -> void:
	if LevelManager.is_shortcut_open(self):
		_pull.call_deferred(false)   # wait until the drawbridge has loaded too

func hurt() -> void:
	if not pulled:
		_pull(true)

func _pull(fx: bool) -> void:
	pulled = true
	$Sprite2D.frame = 1
	LevelManager.open_shortcut(self)
	for b in get_tree().get_nodes_in_group("bridge_%d" % link):
		b.lower(fx)
	if fx:
		AudioManager.play_sfx("tap")
		_tip("Clunk! The drawbridge comes down.")

func _tip(text: String) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(2.2).timeout.connect(sky.hide_text.bind(self))

func _dust(at: Vector2, col := Color(0.6, 0.58, 0.7)) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 24
	p.spread = 180.0
	p.gravity = Vector2(0, 200)
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 90.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = col
	add_child(p)
	p.emitting = true
