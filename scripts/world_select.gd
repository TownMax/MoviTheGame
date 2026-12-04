extends Control
# Swipe through worlds. Locked worlds: beat the previous boss or pay coins.

const PADLOCK := preload("res://assets/sprites/padlock.png")
const CARD_W := 330.0

func _ready() -> void:
	%CoinsLabel.text = "Total coins: %d" % SaveData.total_coins
	for i in LevelManager.WORLDS.size():
		%Cards.add_child(_card(i))
	await get_tree().process_frame
	%Scroll.scroll_horizontal = int(LevelManager.current_world * (CARD_W + 28))

func _card(i: int) -> Control:
	var w: Dictionary = LevelManager.WORLDS[i]
	var unlocked := LevelManager.world_unlocked(i)
	var has_levels: bool = w.levels.size() > 0
	var card := Button.new()            # the whole card is clickable
	card.custom_minimum_size = Vector2(CARD_W, 440)
	card.theme_type_variation = &"WorldCard"
	card.add_theme_stylebox_override("normal", %StyleCard.get_theme_stylebox("panel"))
	card.add_theme_stylebox_override("hover", %StyleCardHover.get_theme_stylebox("panel"))
	card.add_theme_stylebox_override("pressed", %StyleCardHover.get_theme_stylebox("panel"))
	card.add_theme_stylebox_override("focus", %StyleCardHover.get_theme_stylebox("panel"))
	card.pressed.connect(_on_card_pressed.bind(i))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 14
	box.offset_top = 14
	box.offset_right = -14
	box.offset_bottom = -14
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var number := _label("WORLD %d" % (i + 1), 16, Color(0.55, 0.33, 0.12))
	box.add_child(number)
	var name_label := _label(w.name.to_upper(), 21, Color(0.45, 0.24, 0.07))
	box.add_child(name_label)
	var pic := TextureRect.new()
	pic.texture = load(w.preview)
	pic.custom_minimum_size = Vector2(296, 140)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pic)
	if unlocked and has_levels:
		var stars := 0
		for l in w.levels:
			stars += SaveData.stars.get(l, 0)
		box.add_child(_label("Stars: %d / %d" % [stars, w.levels.size() * 3], 20, Color(0.75, 0.5, 0.05)))
		box.add_child(_label("Boss: " + w.boss + (" (beaten!)" if i in SaveData.beaten_bosses else ""), 14, Color(0.5, 0.3, 0.1)))
	else:
		pic.modulate = Color(0.4, 0.4, 0.45)
		var lock := TextureRect.new()
		lock.texture = PADLOCK
		lock.custom_minimum_size = Vector2(48, 48)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(lock)
		var text := "Coming soon!" if unlocked else "Beat the World %d boss\nor pay %s coins" % [i, _fmt(LevelManager.world_price(i))]
		if not unlocked and not has_levels:
			text += "\n(coming soon)"
		box.add_child(_label(text, 13, Color(0.45, 0.24, 0.07)))
		if not unlocked:
			var pay := Button.new()
			pay.text = "PAY %s" % _fmt(LevelManager.world_price(i))
			pay.custom_minimum_size = Vector2(220, 44)
			pay.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			pay.disabled = not has_levels or SaveData.total_coins < LevelManager.world_price(i)
			pay.pressed.connect(_on_pay_pressed.bind(i))
			box.add_child(pay)
	return card

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	if LevelManager.world_unlocked(i) and LevelManager.WORLDS[i].levels.size() > 0:
		AudioManager.play_sfx("tap")
		LevelManager.current_world = i
		get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
	else:
		AudioManager.play_sfx("hurt")
		var card: Control = %Cards.get_child(i)
		var tween := create_tween()
		for k in 3:
			tween.tween_property(card, "rotation", 0.03, 0.05)
			tween.tween_property(card, "rotation", -0.03, 0.05)
		tween.tween_property(card, "rotation", 0.0, 0.05)

func _on_pay_pressed(i: int) -> void:
	var price := LevelManager.world_price(i)
	if SaveData.total_coins >= price:
		SaveData.total_coins -= price
		SaveData.unlocked_worlds.append(i)
		SaveData.save_game()
		AudioManager.play_sfx("powerup")
		get_tree().reload_current_scene()

func _on_prev_pressed() -> void:
	create_tween().tween_property(%Scroll, "scroll_horizontal", %Scroll.scroll_horizontal - int(CARD_W + 28), 0.25)

func _on_next_pressed() -> void:
	create_tween().tween_property(%Scroll, "scroll_horizontal", %Scroll.scroll_horizontal + int(CARD_W + 28), 0.25)

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
