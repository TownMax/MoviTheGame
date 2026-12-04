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
	_boss_warning(LevelManager.is_boss(LevelManager.current_level + 1) and not LevelManager.in_tutorial)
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

# "BOSS LEVEL NEXT" reminder on the level before a boss.
func _boss_warning(show_it: bool) -> void:
	var warning := get_node_or_null("%BossWarning")
	if warning == null:
		warning = Label.new()
		warning.name = "BossWarning"
		warning.text = "BOSS LEVEL NEXT!\nMax out your character\nand skills first!"
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.add_theme_font_size_override("font_size", 16)
		warning.add_theme_color_override("font_color", Color(1, 0.35, 0.3))
		warning.add_theme_color_override("font_outline_color", Color(0.15, 0, 0))
		warning.add_theme_constant_override("outline_size", 4)
		%NextButton.get_parent().add_child(warning)
		%NextButton.get_parent().move_child(warning, %NextButton.get_index())
		warning.unique_name_in_owner = true
		var pulse := create_tween().set_loops()
		pulse.tween_property(warning, "modulate:a", 0.45, 0.5)
		pulse.tween_property(warning, "modulate:a", 1.0, 0.5)
	warning.visible = show_it
