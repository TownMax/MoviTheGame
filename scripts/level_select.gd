extends Control

@export var star_full: Texture2D
@export var star_empty: Texture2D

func _ready() -> void:
	var max_stars := LevelManager.LEVELS.size() * 3
	%StarsTotal.text = "%d / %d" % [SaveData.total_stars(), max_stars]
	for i in LevelManager.LEVELS.size():
		%Grid.add_child(_make_level_button(i))

# Builds one level button: number, 3 stars, best time.
func _make_level_button(index: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(128, 136)
	button.disabled = index > SaveData.unlocked_level
	button.pressed.connect(_on_level_pressed.bind(index))

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)

	var number := Label.new()
	number.text = str(index + 1)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if button.disabled:
		number.modulate = Color(1, 1, 1, 0.35)
	box.add_child(number)

	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var earned: int = SaveData.stars.get(index, 0)
	for s in 3:
		var star := TextureRect.new()
		star.texture = star_full if s < earned else star_empty
		star.custom_minimum_size = Vector2(28, 28)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star_row.add_child(star)
	box.add_child(star_row)

	var best := Label.new()
	best.add_theme_font_size_override("font_size", 16)
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best.text = LevelManager.format_time(SaveData.best_times[index]) if SaveData.best_times.has(index) else "--"
	box.add_child(best)
	return button

func _on_level_pressed(index: int) -> void:
	AudioManager.play_sfx("tap")
	LevelManager.start_level(index)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
