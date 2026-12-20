extends Area2D
# Hidden coin stash: off the main path. Pays out ONCE per save file.
@export var stash_id := ""
@export var amount := 30
var opened := false

func _ready() -> void:
	body_entered.connect(_on_body)
	if stash_id in SaveData.stashes_found:
		_show_open()

func _show_open() -> void:
	opened = true
	$Sprite2D.frame = 1
	$Sparkle.emitting = false

func _on_body(b: Node2D) -> void:
	if opened or not b.has_method("die"):
		return
	_show_open()
	SaveData.stashes_found.append(stash_id)
	SaveData.total_coins += amount
	SaveData.save_game()
	AudioManager.play_sfx("powerup")
	$Burst.emitting = true
	_tip("HIDDEN STASH! +%d coins" % amount, 2.4)

func _tip(text: String, time := 2.2) -> void:
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text(text, self)
	get_tree().create_timer(time).timeout.connect(func() -> void:
		if is_instance_valid(sky) and is_instance_valid(self):
			sky.hide_text(self))
