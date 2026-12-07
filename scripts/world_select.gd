extends Control
# Hill-Climb-Racing style carousel: the chosen world sits in the middle,
# neighbours shrink and fade. Swipe, drag, arrows or keys to move.

const PADLOCK := preload("res://assets/sprites/padlock.png")
const CARD := Vector2(380, 452)
const SPACING := 430.0

var index := 0
var cards: Array[Control] = []
var dragging := false
var drag_start := 0.0
var drag_offset := 0.0

func _ready() -> void:
	%CoinsLabel.text = "Total coins: %s" % _fmt(SaveData.total_coins)
	index = clampi(LevelManager.current_world, 0, LevelManager.WORLDS.size() - 1)
	for i in LevelManager.WORLDS.size():
		var card := _card(i)
		%Track.add_child(card)
		cards.append(card)
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(16, 16)
		%Dots.add_child(dot)
	resized.connect(_layout.bind(false))
	_layout(false)

# Places every card around the chosen one. animate = slide smoothly.
func _layout(animate := true) -> void:
	var center := Vector2(%Track.size.x / 2.0, %Track.size.y / 2.0)
	var fit := minf(1.0, (%Track.size.y - 8.0) / CARD.y)   # short screens: smaller cards
	for i in cards.size():
		var card := cards[i]
		var rel := i - index
		var target_pos := center + Vector2(rel * SPACING * fit + drag_offset, 0) - CARD / 2.0
		var target_scale := Vector2.ONE * (1.0 if rel == 0 else 0.82) * fit
		var target_alpha := 1.0 if rel == 0 else (0.55 if absi(rel) == 1 else 0.0)
		card.z_index = 10 - absi(rel)
		if animate:
			var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.tween_property(card, "position", target_pos, 0.35)
			t.tween_property(card, "scale", target_scale, 0.35)
			t.tween_property(card, "modulate:a", target_alpha, 0.35)
		else:
			card.position = target_pos
			card.scale = target_scale
			card.modulate.a = target_alpha
	for i in %Dots.get_child_count():
		var dot: Panel = %Dots.get_child(i)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 0.84, 0.3) if i == index else Color(1, 1, 1, 0.55)
		style.set_corner_radius_all(8)
		style.border_color = Color(0.38, 0.2, 0.07)
		style.set_border_width_all(2)
		dot.add_theme_stylebox_override("panel", style)
	%Prev.disabled = index == 0
	%Next.disabled = index == cards.size() - 1

func _go(new_index: int) -> void:
	new_index = clampi(new_index, 0, cards.size() - 1)
	if new_index != index:
		AudioManager.play_sfx("tap")
	index = new_index
	drag_offset = 0.0
	dragging = false
	_layout(true)

func _card(i: int) -> Control:
	var w: Dictionary = LevelManager.WORLDS[i]
	var unlocked := LevelManager.world_unlocked(i)
	var has_levels: bool = w.levels.size() > 0
	var card := Button.new()
	card.theme_type_variation = &"CardButton"
	card.size = CARD
	card.pivot_offset = CARD / 2.0
	card.focus_mode = Control.FOCUS_NONE
	card.pressed.connect(_on_card_pressed.bind(i))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 18
	box.offset_top = 16
	box.offset_right = -18
	box.offset_bottom = -16
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	box.add_child(_label("WORLD %d" % (i + 1), 16, Color(0.6, 0.38, 0.14)))
	box.add_child(_label(w.name.to_upper(), 24, Color(0.42, 0.22, 0.07)))
	var pic := TextureRect.new()
	pic.texture = load(w.preview)
	pic.custom_minimum_size = Vector2(320, 180)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pic)
	if not has_levels:   # red "COMING SOON" ribbon across the picture
		var ribbon := Label.new()
		ribbon.text = "COMING SOON"
		ribbon.theme_type_variation = &"LightLabel"
		ribbon.add_theme_font_size_override("font_size", 24)
		ribbon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var red := StyleBoxFlat.new()
		red.bg_color = Color(0.85, 0.22, 0.18)
		red.content_margin_top = 4
		red.content_margin_bottom = 4
		ribbon.add_theme_stylebox_override("normal", red)
		ribbon.size = Vector2(380, 40)
		ribbon.position = Vector2(-30, 70)
		ribbon.pivot_offset = Vector2(190, 20)
		ribbon.rotation = -0.18
		pic.add_child(ribbon)
	if unlocked and has_levels:
		var stars := 0
		for l in w.levels:
			stars += SaveData.stars.get(l, 0)
		box.add_child(_label("Stars: %d / %d" % [stars, w.levels.size() * 3], 24, Color(0.78, 0.48, 0.04)))
		box.add_child(_label("Bosses: " + w.boss, 16, Color(0.5, 0.3, 0.1)))
		var play := Button.new()
		play.text = "PLAY"
		play.custom_minimum_size = Vector2(200, 52)
		play.add_theme_font_size_override("font_size", 24)
		play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		play.focus_mode = Control.FOCUS_NONE
		play.pressed.connect(_on_card_pressed.bind(i))
		box.add_child(play)
	elif not unlocked:
		pic.modulate = Color(0.55, 0.55, 0.6)
		var row := VBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lock := TextureRect.new()
		lock.texture = PADLOCK
		lock.custom_minimum_size = Vector2(40, 40)
		lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lock)
		row.add_child(_label("Beat the World %d boss" % i, 16, Color(0.42, 0.22, 0.07)))
		box.add_child(row)
		var pay := Button.new()
		pay.text = "OR PAY %s" % _fmt(LevelManager.world_price(i))
		pay.custom_minimum_size = Vector2(260, 52)
		pay.add_theme_font_size_override("font_size", 24)
		pay.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pay.focus_mode = Control.FOCUS_NONE
		pay.disabled = not has_levels or SaveData.total_coins < LevelManager.world_price(i)
		pay.pressed.connect(_on_pay_pressed.bind(i))
		box.add_child(pay)
	else:
		box.add_child(_label("Unlocked! New levels are on the way.", 16, Color(0.42, 0.22, 0.07)))
	return card

func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# 30000 -> "30,000"
func _fmt(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

func _on_card_pressed(i: int) -> void:
	if just_swiped:
		return   # it was a swipe, not a tap
	if i != index:
		_go(i)   # tapping a side card brings it to the middle
	elif LevelManager.world_unlocked(i) and LevelManager.WORLDS[i].levels.size() > 0:
		AudioManager.play_sfx("tap")
		LevelManager.current_world = i
		get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
	else:
		AudioManager.play_sfx("hurt")
		var t := create_tween()
		for k in 3:
			t.tween_property(cards[i], "rotation", 0.03, 0.05)
			t.tween_property(cards[i], "rotation", -0.03, 0.05)
		t.tween_property(cards[i], "rotation", 0.0, 0.05)

func _on_pay_pressed(i: int) -> void:
	var price := LevelManager.world_price(i)
	if SaveData.total_coins >= price:
		SaveData.total_coins -= price
		SaveData.unlocked_worlds.append(i)
		SaveData.save_game()
		AudioManager.play_sfx("powerup")
		LevelManager.current_world = i
		get_tree().reload_current_scene()

# Swipe / drag anywhere on the carousel (works with mouse and touch)
var just_swiped := false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and %Track.get_global_rect().has_point(event.position):
			dragging = true
			drag_start = event.position.x
			drag_offset = 0.0
		elif not event.pressed and dragging:
			dragging = false
			if absf(drag_offset) > 70.0:
				just_swiped = true
				get_tree().create_timer(0.15).timeout.connect(_clear_swipe)
				_go(index + (1 if drag_offset < 0.0 else -1))
			elif absf(drag_offset) > 10.0:
				just_swiped = true
				get_tree().create_timer(0.15).timeout.connect(_clear_swipe)
				drag_offset = 0.0
				_layout(true)
	elif event is InputEventMouseMotion and dragging:
		drag_offset = event.position.x - drag_start
		if absf(drag_offset) > 10.0:
			_layout(false)

func _clear_swipe() -> void:
	just_swiped = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_go(index - 1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_go(index + 1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		_on_card_pressed(index)

func _on_prev_pressed() -> void:
	_go(index - 1)

func _on_next_pressed() -> void:
	_go(index + 1)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
