extends Control
# End credits, timed to the credits song ("Upbeat" by HitsLab, 123 BPM).
# Every card enters on a bar line, a warm glow pulses on every beat and the heroes
# hop on the downbeats. The WHOLE song plays (the menu music is paused).
# After the song: the teaser under a night sky, then THE END.
const SONG := preload("res://assets/music/credits_theme.mp3")
const SONG_END := 96.4
# [in, out, role, text, font size, kind]  (times in seconds, measured from the song)
const CARDS := [
	[1.533, 5.364, "MOVI", "Movi & Friends' First Adventure\nA Maximus Labs game", 56, "title"],
	[5.364, 9.195, "Created by", "Kazibwe Augustine Maxwell", 44, ""],
	[9.195, 13.05, "Game Design & Story", "Atwijuka Shon\nKazibwe Augustine Maxwell", 44, ""],
	[13.05, 18.808, "Programming", "Kazibwe Augustine Maxwell\nAtwijuka Shon\nMulungi Asher\n\nwith guidance from Claude Code & Codex", 38, ""],
	[18.808, 22.639, "Art", "Brackeys Assets\nKenney Assets\nClaude AI Assets", 44, ""],
	[22.639, 26.494, "Music", "Generated using Google Gemini", 44, ""],
	[26.494, 30.325, "Sound Effects", "PlayTest Community\nClaude AI", 44, ""],
	[30.325, 36.084, "Playtesters", "Mulungi Asher\nWakabi Patrick\nZeeba Daniel\nAleksis Bricis\nKatende Amra", 40, ""],
	[36.084, 39.915, "Special Thanks", "Maxis Group of Tech, for investing\nThe PlayTest Community", 40, ""],
	[39.915, 43.77, "Inspired by", "Brackeys' Godot Platformer Tutorial\nRetro 2D Games", 40, ""],
	[43.77, 47.601, "Dedicated to", "GameDev, SWE & AI Students", 44, ""],
	[47.601, 51.455, "Made with", "Godot Engine 4", 44, ""],
	[51.455, 55.287, "Credits Song", "\"Upbeat\" by HitsLab\nfrom Pixabay", 44, ""],
	[55.287, 62.973, "To every game dev, software engineering and AI student:", "Don't fear AI. Learn it, question it, and build with it.\nIt won't replace your ideas - it will help you reach them faster.", 32, "msg"],
	[62.973, 70.658, "", "This game started as a beginner tutorial and became a world,\nbuilt by friends and a few curious tools.", 32, "msg"],
	[70.658, 78.321, "", "Your first project doesn't have to be perfect.\nIt just has to be finished.\nStart small. Ship it. Then build the next one.\n\n- Kazibwe Augustine Maxwell", 32, "msg"],
	[78.321, 84.079, "To our fans", "To everyone who played, retried and believed in Movi:\nyou made this real. Thank you.", 34, "msg"],
	[84.079, 89.861, "", "Thank you for playing Movi & Friends.\nYou finished our very first adventure!", 38, ""],
	[89.861, 96.4, "", "Every jump, every retry, every victory mattered.\nUntil our next adventure.", 38, "last"],
]
const BEATS := [0.093, 0.557, 1.045, 1.533, 1.997, 2.508, 2.972, 3.437, 3.924, 4.412, 4.899, 5.364, 5.851, 6.316, 6.803, 7.291, 7.779, 8.243, 8.731, 9.195, 9.683, 10.17, 10.658, 11.122, 11.61, 12.098, 12.562, 13.05, 13.514, 14.002, 14.489, 14.954, 15.441, 15.929, 16.417, 16.881, 17.369, 17.856, 18.344, 18.808, 19.296, 19.76, 20.248, 20.735, 21.2, 21.687, 22.175, 22.639, 23.127, 23.615, 24.102, 24.567, 25.054, 25.519, 26.006, 26.494, 26.982, 27.446, 27.934, 28.398, 28.886, 29.373, 29.861, 30.325, 30.813, 31.3, 31.765, 32.253, 32.717, 33.205, 33.692, 34.18, 34.644, 35.132, 35.619, 36.084, 36.571, 37.036, 37.523, 38.011, 38.475, 38.963, 39.451, 39.915, 40.403, 40.89, 41.378, 41.842, 42.33, 42.818, 43.282, 43.77, 44.234, 44.722, 45.209, 45.697, 46.161, 46.649, 47.137, 47.601, 48.089, 48.576, 49.041, 49.528, 50.016, 50.503, 50.968, 51.455, 51.92, 52.407, 52.895, 53.359, 53.847, 54.335, 54.822, 55.287, 55.774, 56.239, 56.726, 57.214, 57.678, 58.166, 58.654, 59.141, 59.606, 60.093, 60.581, 61.045, 61.533, 62.02, 62.485, 62.973, 63.46, 63.925, 64.412, 64.9, 65.387, 65.852, 66.339, 66.804, 67.291, 67.779, 68.243, 68.731, 69.219, 69.683, 70.171, 70.658, 71.123, 71.61, 72.098, 72.562, 73.05, 73.538, 74.025, 74.49, 74.977, 75.442, 75.929, 76.417, 76.904, 77.369, 77.857, 78.321, 78.809, 79.296, 79.784, 80.248, 80.736, 81.223, 81.688, 82.175, 82.64, 83.127, 83.615, 84.079, 84.567, 85.055, 85.542, 86.007, 86.494, 86.959, 87.446, 87.934, 88.422, 88.886, 89.374, 89.861, 90.326, 90.813, 91.301, 91.765, 92.253, 92.74, 93.228, 93.693, 94.18, 94.645, 95.132, 95.62, 96.107]
const TEASER := [
	"Pip: Did that star just blink at us?",
	"Lira: Looks like the map is not finished yet.",
	"Movi: Then we will be ready.",
	"More adventures are coming...\nwatch out for updates and a sequel!",
]
const HEROES := ["res://assets/sprites/knight.png", "res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png", "res://assets/sprites/hero_mage.png"]
const WORLD_PICS := ["res://assets/sprites/world_greenlands.png", "res://assets/sprites/world_frostpeak.png", "res://assets/sprites/world_autumnwood.png"]

var song: AudioStreamPlayer
var pic: TextureRect
var sky: ColorRect
var glow: TextureRect
var walkers: Array[Sprite2D] = []
var shown := 0
var beat_i := 0
var frame := 0
var walk_t := 0.0
var leaving := false
var song_done := false
var skip: Button
const SKIP_AT := 36.084   # the Skip button only appears once the playtesters card has been shown

func _ready() -> void:
	var bgm := AudioManager.get_node_or_null("Music") as AudioStreamPlayer
	if bgm:
		bgm.stream_paused = true    # the credits song plays alone
	_build()
	song = AudioStreamPlayer.new()
	song.stream = SONG
	song.bus = &"Music"
	add_child(song)
	song.finished.connect(_teaser)
	song.play()

func _now() -> float:   # where the song is right now (sound-card accurate)
	return song.get_playback_position() + AudioServer.get_time_since_last_mix()

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	sky = ColorRect.new()
	sky.color = Color(0.1, 0.07, 0.16)
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	pic = TextureRect.new()
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.modulate = Color(0.45, 0.42, 0.55, 0.0)
	add_child(pic)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	glow = TextureRect.new()   # a warm light behind the text that breathes with the beat
	var g := GradientTexture2D.new()
	g.width = 256
	g.height = 256
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.75, 0.35, 0.55))
	grad.set_color(1, Color(1, 0.6, 0.2, 0.0))
	g.gradient = grad
	glow.texture = g
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.offset_bottom = -120
	glow.modulate.a = 0.25
	add_child(glow)
	var leaves := CPUParticles2D.new()
	leaves.amount = 40
	leaves.lifetime = 9.0
	leaves.preprocess = 9.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(1400, 10)
	leaves.position = Vector2(get_viewport_rect().size.x / 2.0, -20)
	leaves.direction = Vector2(-0.3, 1)
	leaves.gravity = Vector2(0, 12)
	leaves.initial_velocity_min = 30.0
	leaves.initial_velocity_max = 60.0
	leaves.angular_velocity_min = -90.0
	leaves.angular_velocity_max = 90.0
	leaves.scale_amount_min = 2.0
	leaves.scale_amount_max = 4.0
	leaves.color = Color(1, 0.7, 0.3, 0.8)
	add_child(leaves)
	for i in 5:   # the heroes and Pip walk along the bottom
		var sp := Sprite2D.new()
		var at := AtlasTexture.new()
		at.atlas = load(HEROES[i] if i < 4 else "res://assets/sprites/pip.png")
		at.region = Rect2(0, 64, 32, 32) if i < 4 else Rect2(0, 0, 16, 16)
		sp.texture = at
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.scale = Vector2(3, 3)
		add_child(sp)
		walkers.append(sp)
	skip = Button.new()
	skip.text = "Skip >"
	skip.theme_type_variation = &"YellowButton"
	skip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip.position = Vector2(-150, 18)
	skip.custom_minimum_size = Vector2(130, 50)
	skip.pressed.connect(_leave)
	skip.visible = false
	skip.modulate.a = 0.0
	add_child(skip)
	_place_walkers()
	resized.connect(_place_walkers)

func _place_walkers() -> void:
	var v := get_viewport_rect().size
	for i in walkers.size():
		walkers[i].position = Vector2(v.x / 2.0 + (i - 2) * 110.0 - (20.0 if i == 4 else 0.0), v.y - 70.0 + (22.0 if i == 4 else 0.0))

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = get_viewport_rect().size.x - 120.0   # wrap width known up front
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.08))
	l.add_theme_constant_override("outline_size", 10)
	return l

func _process(delta: float) -> void:
	walk_t += delta
	if walk_t > 0.1:   # run cycle
		walk_t = 0.0
		frame = (frame + 1) % 8
		for i in 4:
			(walkers[i].texture as AtlasTexture).region = Rect2(frame * 32, 64, 32, 32)
	if leaving or song_done or not song.playing:
		return
	var t := _now()
	if not skip.visible and t >= SKIP_AT:
		skip.visible = true
		create_tween().tween_property(skip, "modulate:a", 1.0, 0.6)
	if t >= SONG_END + 0.6:   # the music is over (the file ends with a few silent seconds)
		_teaser()
		return
	while shown < CARDS.size() and t >= CARDS[shown][0]:
		_card(shown)
		shown += 1
	while beat_i < BEATS.size() and t >= BEATS[beat_i]:
		_beat(beat_i % 4 == 3)
		beat_i += 1

func _beat(down: bool) -> void:   # the glow breathes on every beat; downbeats make the heroes hop
	var t := create_tween()
	glow.modulate.a = 0.55 if down else 0.4
	t.tween_property(glow, "modulate:a", 0.2, 0.4).set_ease(Tween.EASE_OUT)
	if down:
		for i in walkers.size():
			var h := create_tween()
			h.tween_property(walkers[i], "offset:y", -5.0, 0.1).set_ease(Tween.EASE_OUT)
			h.tween_property(walkers[i], "offset:y", 0.0, 0.16).set_ease(Tween.EASE_IN)

func _world(i: int, alpha := 0.35) -> void:
	var t := create_tween()
	t.tween_property(pic, "modulate:a", 0.0, 0.8)
	t.tween_callback(func() -> void: pic.texture = load(WORLD_PICS[i]))
	t.tween_property(pic, "modulate:a", alpha, 1.2)

# One card: enters with a smooth motion, holds, then drifts up and fades before the next bar.
func _card(i: int) -> void:
	var c: Array = CARDS[i]
	match i:   # the background follows the journey
		0: _world(0)
		5: _world(1)
		9: _world(2)
		13: create_tween().tween_property(pic, "modulate:a", 0.15, 2.0)   # calm for the message
		17: create_tween().tween_property(pic, "modulate:a", 0.35, 2.0)
	var hold: float = (SONG_END if c[5] == "last" else float(c[1])) - float(c[0])
	_show_card(c[2], c[3], int(c[4]), c[5], i, hold)

func _show_card(role: String, text: String, size: int, kind: String, style: int, hold: float) -> void:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_bottom = -120
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	move_child(box, glow.get_index() + 1)
	var r: Label = null
	if role != "":
		r = _label(role, 30 if kind != "title" else 40, Color(1, 0.78, 0.3))
		box.add_child(r)
	var n := _label(text, size if kind != "title" else 64, Color(1, 0.97, 0.9))
	if kind == "title":   # MOVI big, subtitle small
		r.text = "MOVI"
		r.add_theme_font_size_override("font_size", 96)
		n.add_theme_font_size_override("font_size", 34)
	box.add_child(n)
	box.pivot_offset = get_viewport_rect().size / 2.0
	box.modulate.a = 0.0
	var t := create_tween().set_parallel()
	if kind == "msg":   # the message: a slow, gentle rise
		box.position.y = 18.0
		t.tween_property(box, "modulate:a", 1.0, 1.0)
		t.tween_property(box, "position:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	elif kind == "title":
		box.scale = Vector2(1.35, 1.35)
		t.tween_property(box, "modulate:a", 1.0, 0.6)
		t.tween_property(box, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		match style % 4:
			0:   # rise
				box.position.y = 40.0
				t.tween_property(box, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
			1:   # slide in with a little overshoot
				box.position.x = -90.0
				t.tween_property(box, "position:x", 0.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			2:   # zoom
				box.scale = Vector2(0.82, 0.82)
				t.tween_property(box, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			3:   # the role drops in, the names rise up
				if r:
					r.modulate.a = 0.0
					t.tween_property(r, "modulate:a", 1.0, 0.5).set_delay(0.15)
				box.position.y = 30.0
				t.tween_property(box, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(box, "modulate:a", 1.0, 0.5)
	var out_time := 1.4 if kind == "last" else 0.45
	get_tree().create_timer(maxf(0.5, hold - out_time)).timeout.connect(func() -> void:
		if not is_instance_valid(box):
			return
		var o := create_tween().set_parallel()
		o.tween_property(box, "modulate:a", 0.0, out_time)
		o.tween_property(box, "position:y", box.position.y - 24.0, out_time).set_ease(Tween.EASE_IN)
		o.tween_property(box, "scale", Vector2(1.04, 1.04), out_time)
		o.chain().tween_callback(box.queue_free))

func _teaser() -> void:   # after the song: night falls, one blue star blinks
	if leaving or song_done:
		return
	song_done = true
	create_tween().tween_property(pic, "modulate:a", 0.0, 1.5)
	create_tween().tween_property(sky, "color", Color(0.02, 0.03, 0.09), 1.5)
	create_tween().tween_property(glow, "modulate:a", 0.0, 1.5)
	var star := Polygon2D.new()
	star.polygon = PackedVector2Array([Vector2(0, -7), Vector2(2, -2), Vector2(7, 0), Vector2(2, 2), Vector2(0, 7), Vector2(-2, 2), Vector2(-7, 0), Vector2(-2, -2)])
	star.color = Color(0.5, 0.75, 1.0)
	star.position = Vector2(get_viewport_rect().size.x * 0.72, get_viewport_rect().size.y * 0.2)
	star.scale = Vector2(3, 3)
	add_child(star)
	var blink := create_tween().set_loops()
	blink.tween_property(star, "modulate:a", 0.25, 0.6)
	blink.tween_property(star, "modulate:a", 1.0, 0.6)
	await get_tree().create_timer(1.0).timeout
	for i in TEASER.size():
		if leaving:
			return
		_show_card("", TEASER[i], 38, "", i, 4.2)
		await get_tree().create_timer(4.2).timeout
	if leaving:
		return
	_show_card("", "THE END", 64, "", 2, 4.5)
	await get_tree().create_timer(4.5).timeout
	_leave()

func _leave() -> void:
	if leaving:
		return
	leaving = true
	var fade := ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fade)
	var t := create_tween().set_parallel()
	t.tween_property(fade, "color:a", 1.0, 1.0)
	t.tween_property(song, "volume_db", -40.0, 1.0)
	await t.finished
	song.stop()
	var bgm := AudioManager.get_node_or_null("Music") as AudioStreamPlayer
	if bgm:
		bgm.stream_paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
