extends Control

const PADLOCK := preload("res://assets/sprites/padlock.png")

@export var star_full: Texture2D
@export var star_empty: Texture2D

func _ready() -> void:
	var max_stars := LevelManager.LEVELS.size() * 3
	%StarsTotal.text = "%d / %d" % [SaveData.total_stars(), max_stars]
	var world: Dictionary = LevelManager.WORLDS[LevelManager.current_world]
	$Panel/VBox/Title.text = world.name
	var got := 0
	for i in world.levels:
		got += SaveData.stars.get(i, 0)
	%StarsTotal.text = "%d / %d" % [got, world.levels.size() * 3]
	pages = ceili(world.levels.size() / 10.0)
	page = clampi(mini(SaveData.unlocked_level, world.levels.back()) / 10 - world.levels[0] / 10, 0, pages - 1)
	_build_page()
	if pages > 1:   # "< Levels 1-10 >" bar
		var bar := HBoxContainer.new()
		bar.alignment = BoxContainer.ALIGNMENT_CENTER
		bar.add_theme_constant_override("separation", 16)
		var prev := Button.new()
		prev.text = "<"
		prev.custom_minimum_size = Vector2(64, 48)
		prev.pressed.connect(_turn.bind(-1))
		page_label = Label.new()
		page_label.custom_minimum_size = Vector2(240, 0)
		page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		page_label.add_theme_font_size_override("font_size", 24)
		var next := Button.new()
		next.text = ">"
		next.custom_minimum_size = Vector2(64, 48)
		next.pressed.connect(_turn.bind(1))
		bar.add_child(prev)
		bar.add_child(page_label)
		bar.add_child(next)
		%Grid.get_parent().add_child(bar)
		%Grid.get_parent().move_child(bar, %Grid.get_index())
		_update_page_label()
	# replay the tutorial any time
	var tutorial := Button.new()
	tutorial.text = "Tutorial"
	tutorial.theme_type_variation = &"YellowButton"
	tutorial.custom_minimum_size = Vector2(220, 56)
	tutorial.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tutorial.pressed.connect(LevelManager.start_tutorial)
	# Tutorial and Back side by side (saves height on short screens)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	var back: Button = $Panel/VBox/BackButton
	$Panel/VBox.add_child(row)
	back.reparent(row)
	back.custom_minimum_size.x = 220
	row.add_child(tutorial)

var page := 0
var pages := 1
var page_label: Label

func _build_page() -> void:
	for c in %Grid.get_children():
		c.queue_free()
	var world: Dictionary = LevelManager.WORLDS[LevelManager.current_world]
	for i in world.levels.slice(page * 10, page * 10 + 10):
		%Grid.add_child(_make_level_button(i))

func _turn(dir: int) -> void:
	page = wrapi(page + dir, 0, pages)
	AudioManager.play_sfx("tap")
	_build_page()
	_update_page_label()

func _update_page_label() -> void:
	var world: Dictionary = LevelManager.WORLDS[LevelManager.current_world]
	var first: int = world.levels[page * 10] + 1
	page_label.text = "Levels %d - %d" % [first, mini(first + 9, world.levels.back() + 1)]

# Builds one level button: number, 3 stars, best time.
func _make_level_button(index: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(176, 132)
	button.theme_type_variation = &"CardButton"
	button.disabled = index > SaveData.unlocked_level and not (index % LevelManager.LEVELS_PER_WORLD == 0 and LevelManager.world_unlocked(index / LevelManager.LEVELS_PER_WORLD))
	button.pressed.connect(_on_level_pressed.bind(index))

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	button.add_child(box)

	var number := Label.new()
	number.text = str(index + 1)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 28)
	if button.disabled:
		number.modulate = Color(1, 1, 1, 0.35)
	box.add_child(number)

	var feature := Label.new()   # what's new in this level
	feature.text = LevelManager.LEVEL_FEATURES[index]
	feature.add_theme_font_size_override("font_size", 18)
	feature.add_theme_color_override("font_color", Color(0.72, 0.42, 0.04) if not button.disabled else Color(0.55, 0.5, 0.45))
	feature.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feature.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(feature)

	if button.disabled:          # locked: padlock instead of stars
		var lock := TextureRect.new()
		lock.texture = PADLOCK
		lock.custom_minimum_size = Vector2(44, 44)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box.add_child(lock)
		return button

	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var earned: int = SaveData.stars.get(index, 0)
	for s in 3:
		var star := TextureRect.new()
		star.texture = star_full if s < earned else star_empty
		star.custom_minimum_size = Vector2(20, 20)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star_row.add_child(star)
	box.add_child(star_row)

	var best := Label.new()
	best.add_theme_font_size_override("font_size", 18)
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best.text = LevelManager.format_time(SaveData.best_times[index]) if SaveData.best_times.has(index) else "--"
	box.add_child(best)
	return button

func _on_level_pressed(index: int) -> void:
	AudioManager.play_sfx("tap")
	LevelManager.start_level(index)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file(LevelManager.WORLD_SELECT)
