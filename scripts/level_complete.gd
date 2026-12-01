extends CanvasLayer

@export var star_full: Texture2D
@export var star_empty: Texture2D

func show_result(collected: int, total: int, time: float, earned: int, new_best: bool) -> void:
	%CoinsLabel.text = "%d / %d" % [collected, total]
	%TimeLabel.text = LevelManager.format_time(time)
	%BestLabel.visible = new_best
	%ParLabel.text = "3rd star: under " + LevelManager.format_time(LevelManager.par_time(LevelManager.current_level))
	var stars := %Stars.get_children()
	for i in stars.size():
		stars[i].texture = star_full if i < earned else star_empty
	visible = true
	get_tree().paused = true
	# pop the stars in one by one
	for i in stars.size():
		stars[i].scale = Vector2.ZERO
		stars[i].pivot_offset = stars[i].size / 2
	for i in stars.size():
		var tween := create_tween()
		tween.tween_interval(0.15 + i * 0.2)
		tween.tween_property(stars[i], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_next_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	LevelManager.next_level()

func _on_menu_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
