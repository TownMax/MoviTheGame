extends Node2D
# Helpers for the little films: ground, Movi, captions, fades, shakes, skip.

const TILESET := preload("res://assets/world_tileset.tres")
const PLAYER := preload("res://scenes/player.tscn")
const SLIME_SHEET := preload("res://assets/sprites/slime_green.png")
const COIN_SHEET := preload("res://assets/sprites/coin.png")

var cam: Camera2D
var ui: CanvasLayer
var caption: Label
var caption_box: PanelContainer
var fader: ColorRect
var done := false

func setup(sky_top: Color, sky_bottom: Color) -> void:
	var sky := CanvasLayer.new()
	sky.layer = -10
	add_child(sky)
	var g := Gradient.new()
	g.set_color(0, sky_top)
	g.set_color(1, sky_bottom)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_to = Vector2(0, 1)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.add_child(rect)
	cam = Camera2D.new()
	cam.zoom = Vector2(3, 3)
	add_child(cam)
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	caption_box = PanelContainer.new()
	caption_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	caption_box.offset_left = -360
	caption_box.offset_right = 360
	caption_box.offset_top = -120
	caption_box.offset_bottom = -40
	caption_box.modulate.a = 0.0
	caption_box.grow_vertical = Control.GROW_DIRECTION_BEGIN  # long lines grow upwards, never off-screen
	ui.add_child(caption_box)
	caption = Label.new()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size", 26)
	caption_box.add_child(caption)
	if Settings.ui_factor > 1.0:   # phones / tablets: slim strip at the very bottom
		caption_box.offset_top = -70
		caption_box.offset_bottom = -8
		caption_box.offset_left = -330
		caption_box.offset_right = 330
		caption.add_theme_font_size_override("font_size", 18)
		cam.offset = Vector2(0, 22)   # lift the scene so characters sit above the subtitle
		cam.zoom = Vector2(2.3, 2.3)
	var skip := Button.new()
	skip.text = "Skip >"
	skip.focus_mode = Control.FOCUS_NONE
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -150
	skip.offset_top = 16
	skip.offset_right = -16
	skip.offset_bottom = 64
	skip.pressed.connect(finish)
	ui.add_child(skip)
	fader = ColorRect.new()
	fader.color = Color.BLACK
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(fader)
	fade(0.0, 0.8)

func ground(x0: int, x1: int, top := 1, tint := Color.WHITE) -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = TILESET
	layer.modulate = tint
	for x in range(x0, x1 + 1):
		layer.set_cell(Vector2i(x, top), 0, Vector2i(0, 0))
		for y in range(top + 1, top + 16):   # deep enough for 4:3 tablets
			layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	add_child(layer)

func decor(cells: Dictionary, tint := Color.WHITE) -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = TILESET
	layer.modulate = tint
	for c in cells:
		layer.set_cell(c, 0, cells[c])
	add_child(layer)

# Movi as a puppet: the player's sprite without the player's controls.
func make_movi(pos: Vector2) -> AnimatedSprite2D:
	var p := PLAYER.instantiate()
	var spr: AnimatedSprite2D = p.get_node("AnimatedSprite2D").duplicate()
	p.free()
	# the films star whoever you play as
	var id: String = SaveData.selected_character
	if id != "knight" and GameData.CHARACTERS.has(id):
		var sheet_path: String = GameData.CHARACTERS[id].sheet
		var sheet: Texture2D = load(sheet_path)
		var attack_sheet: Texture2D = load(sheet_path.replace(".png", "_attack.png"))
		var frames: SpriteFrames = spr.sprite_frames.duplicate()
		for anim in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				var tex := frames.get_frame_texture(anim, i)
				if tex is AtlasTexture:
					var copy: AtlasTexture = tex.duplicate()
					copy.atlas = attack_sheet if anim == "attack" else sheet
					frames.set_frame(anim, i, copy, frames.get_frame_duration(anim, i))
		spr.sprite_frames = frames
	spr.position = pos
	add_child(spr)
	spr.play("idle")
	return spr

func make_slime(pos: Vector2, s: float) -> Sprite2D:
	var sp := Sprite2D.new()
	var at := AtlasTexture.new()
	at.atlas = SLIME_SHEET
	at.region = Rect2(0, 0, 24, 24)
	sp.texture = at
	sp.scale = Vector2(s, s)
	sp.position = pos
	add_child(sp)
	return sp

func hero_name() -> String:
	return GameData.HERO_NAMES.get(SaveData.selected_character, "Movi")

# captions name the hero you play as ("Movi" is swapped for your character's name)
func say(text: String, hold := 2.0) -> void:
	caption.text = text.replace("Movi", hero_name())
	var t := create_tween()
	t.tween_property(caption_box, "modulate:a", 1.0, 0.25)
	t.tween_interval(hold)
	t.tween_property(caption_box, "modulate:a", 0.0, 0.25)

func banner(text: String, color: Color, size := 64, y := 140.0) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.0))
	l.add_theme_constant_override("outline_size", 8)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = y
	l.offset_bottom = y + size + 30
	l.pivot_offset = Vector2(get_viewport().get_visible_rect().size.x / 2.0, (size + 30) / 2.0)
	l.scale = Vector2(3, 3)
	l.modulate.a = 0.0
	ui.add_child(l)
	ui.move_child(l, fader.get_index())
	var t := create_tween().set_parallel()
	t.tween_property(l, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 1.0, 0.2)
	return l

func fade(to: float, time: float) -> void:
	create_tween().tween_property(fader, "color:a", to, time)

func shake(strength: float, time: float) -> void:
	var t := create_tween()
	for i in int(time / 0.05):
		t.tween_property(cam, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.05)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.05)

func particles(pos: Vector2, color: Color, amount := 40, speed := 120.0, one_shot := true, tex: Texture2D = null) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = amount
	p.one_shot = one_shot
	p.explosiveness = 1.0 if one_shot else 0.0
	p.lifetime = 1.4
	p.spread = 180.0
	p.direction = Vector2.UP
	p.gravity = Vector2(0, 260)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = color
	if tex:
		p.texture = tex
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.0
	add_child(p)
	p.emitting = true
	return p

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("pause"):
		finish()

func finish() -> void:
	if done:
		return
	done = true
	_on_finished()

func _on_finished() -> void:
	pass

# --- shared set pieces (village, castle, heroes) ---
func hero(sheet: String, pos: Vector2, flip := false) -> Sprite2D:
	var sp := Sprite2D.new()
	var at := AtlasTexture.new()
	at.atlas = load(sheet)
	at.region = Rect2(0, 0, 32, 32)
	sp.texture = at
	sp.position = pos
	sp.flip_h = flip
	add_child(sp)
	return sp

func house(pos: Vector2, roof: Color) -> void:
	for part in [[PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(18, -24), Vector2(-18, -24)]), Color(0.95, 0.88, 0.7)],
			[PackedVector2Array([Vector2(-5, 0), Vector2(5, 0), Vector2(5, -12), Vector2(-5, -12)]), Color(0.5, 0.3, 0.12)],
			[PackedVector2Array([Vector2(-24, -24), Vector2(24, -24), Vector2(0, -44)]), roof]]:
		var p := Polygon2D.new()
		p.polygon = part[0]
		p.color = part[1]
		p.position = pos
		add_child(p)

func sprite_strip(path: String, w: int, h: int, pos: Vector2, s: float) -> Sprite2D:
	var sp := Sprite2D.new()
	var at := AtlasTexture.new()
	at.atlas = load(path)
	at.region = Rect2(0, 0, w, h)
	sp.texture = at
	sp.position = pos
	sp.scale = Vector2(s, s)
	add_child(sp)
	return sp

func choice_buttons(options: Array) -> void:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 32)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.offset_left = -300
	box.offset_right = 300
	box.offset_top = -10
	box.offset_bottom = 60
	for o in options:
		var b := Button.new()
		b.text = o[0]
		b.custom_minimum_size = Vector2(260, 64)
		b.theme_type_variation = o[2]
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(o[1])
		box.add_child(b)
	ui.add_child(box)
	ui.move_child(box, fader.get_index())
