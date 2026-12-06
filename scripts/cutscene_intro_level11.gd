extends "res://scripts/cutscene_base.gd"
# Level 11: Movi returns, sees tougher enemies, the chief teases him about the shop.
var movi: AnimatedSprite2D
var chief: Sprite2D
var folk: Array[Sprite2D] = []

func _ready() -> void:
	setup(Color(0.35, 0.65, 1.0), Color(0.85, 0.95, 1.0))
	ground(-40, 60)
	house(Vector2(-150, 16), Color(0.85, 0.3, 0.25))
	house(Vector2(-95, 16), Color(0.3, 0.5, 0.85))
	house(Vector2(-40, 16), Color(0.85, 0.6, 0.2))
	var sheets: Array = ["res://assets/sprites/knight.png", "res://assets/sprites/hero_mage.png", "res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png"]
	for i in 4:
		folk.append(hero(sheets[i], Vector2(-160 + i * 30, 4), i % 2 == 1))
	chief = hero("res://assets/sprites/hero_mage.png", Vector2(-10, 4), true)
	movi = make_movi(Vector2(140, 4))
	movi.flip_h = true
	# the new enemies, far to the right
	sprite_strip("res://assets/sprites/beetle.png", 16, 16, Vector2(300, 8), 1.0)
	sprite_strip("res://assets/sprites/spitter.png", 16, 16, Vector2(330, 8), 1.0)
	sprite_strip("res://assets/sprites/beetle.png", 16, 16, Vector2(360, 8), 1.0).flip_h = true
	var toad := sprite_strip("res://assets/sprites/toad.png", 32, 24, Vector2(420, -40), 3.0)
	toad.modulate = Color(0, 0, 0, 0.5)
	cam.position = Vector2(-60, -20)
	var tl := create_tween()
	tl.tween_callback(_return)               # 0
	tl.tween_interval(3.0)
	tl.tween_callback(_glimpse)              # 3
	tl.tween_interval(3.0)
	tl.tween_callback(_promise)              # 6
	tl.tween_interval(3.0)
	tl.tween_callback(_tease)                # 9
	tl.tween_interval(3.2)
	tl.tween_callback(_title)                # 12.2
	tl.tween_interval(1.6)
	tl.tween_callback(fade.bind(1.0, 0.6))
	tl.tween_interval(0.7)
	tl.tween_callback(finish)                # ~14.5

func _return() -> void:
	movi.play("run")
	create_tween().tween_property(movi, "position:x", 20.0, 1.6)
	create_tween().tween_interval(1.6)
	say("Movi returns home. The Slime King is down!", 2.4)
	for v in folk:
		var t := create_tween().set_loops(4)
		t.tween_property(v, "position:y", v.position.y - 7.0, 0.18)
		t.tween_property(v, "position:y", v.position.y, 0.18)
	var t2 := create_tween()
	t2.tween_interval(1.6)
	t2.tween_callback(movi.play.bind("idle"))

func _glimpse() -> void:
	movi.flip_h = false
	create_tween().tween_property(cam, "position", Vector2(340, -30), 1.2).set_trans(Tween.TRANS_SINE)
	say("...but new enemies are coming. Tougher. Trickier.", 2.4)

func _promise() -> void:
	create_tween().tween_property(cam, "position", Vector2(0, -16), 1.0).set_trans(Tween.TRANS_SINE)
	movi.flip_h = true
	say("Movi: \"We're still in tough times... but we WILL get through this!\"", 2.6)

func _tease() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(4, 4), 0.5)
	say("Chief: \"Will you manage? The merchant's shop has better weapons...\"", 1.3)
	var t := create_tween()
	t.tween_interval(1.6)
	t.tween_callback(say.bind("\"...and we'll leave coins on the path for you!\"", 1.2))
	particles(Vector2(-40, -40), Color.WHITE, 20, 90.0, true, _coin_tex())
	AudioManager.play_sfx("coin")

func _title() -> void:
	create_tween().tween_property(cam, "zoom", Vector2(3, 3), 0.4)
	banner("LEVEL 11", Color(1, 0.84, 0.3), 56, 120.0)
	banner("Return to the Village", Color(1, 1, 1), 32, 200.0)

func _coin_tex() -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = COIN_SHEET
	at.region = Rect2(0, 0, 16, 16)
	return at

func _on_finished() -> void:
	if not "L10" in SaveData.intros_seen:
		SaveData.intros_seen.append("L10")
		SaveData.save_game()
	LevelManager.start_level(10, true)
