extends Control
# Studio intro: the Maximus Labs logo animation (made with Muse) plays once at start-up,
# on the same navy as the boot screen so there's no flash. Tap / click / any key skips it.
# The menu music waits until the intro is over.
const NEXT := "res://scenes/ui/main_menu.tscn"
var leaving := false
var can_skip := false

func _ready() -> void:
	var bgm := AudioManager.get_node_or_null("Music") as AudioStreamPlayer
	if bgm:
		bgm.stream_paused = true
	$Box/Video.finished.connect(_leave)
	$Box/Video.play()
	get_tree().create_timer(0.6).timeout.connect(func() -> void: can_skip = true)
	get_tree().create_timer(6.5).timeout.connect(_leave)   # safety net if the video can't play

func _input(event: InputEvent) -> void:
	if not can_skip:
		return
	if (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey) and event.is_pressed():
		_leave()

func _leave() -> void:
	if leaving:
		return
	leaving = true
	var t := create_tween()
	t.tween_property($Fade, "color:a", 1.0, 0.4)
	await t.finished
	var bgm := AudioManager.get_node_or_null("Music") as AudioStreamPlayer
	if bgm:
		bgm.stream_paused = false
	get_tree().change_scene_to_file(NEXT)
