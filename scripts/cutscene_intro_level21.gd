extends "res://scripts/cutscene_base.gd"
# Level 21: beaten villagers ask Movi to face Krishku, the World Conqueror.
var movi: AnimatedSprite2D
var hurt: Array[Sprite2D] = []

func _ready() -> void:
	setup(Color(0.35, 0.3, 0.55), Color(0.95, 0.6, 0.45))
	ground(-40, 60)
	var sheets: Array = ["res://assets/sprites/knight.png", "res://assets/sprites/hero_mage.png", "res://assets/sprites/hero_ranger.png", "res://assets/sprites/hero_rogue.png"]
	for i in 3:   # wounded villagers, lying down
		var v := hero(sheets[i + 1], Vector2(40 + i * 28, 10))
		v.rotation = 1.4
		v.modulate = Color(0.8, 0.75, 0.8)
		hurt.append(v)
	movi = make_movi(Vector2(-140, 4))
	var k := sprite_strip("res://assets/sprites/krishku.png", 32, 32, Vector2(330, -60), 5.0)
	k.modulate = Color(0, 0, 0, 0)
	cam.position = Vector2(-40, -20)
	var tl := create_tween()
	tl.tween_callback(_arrive)
	tl.tween_interval(3.0)
	tl.tween_callback(say.bind("Villager: \"Movi... we tried to face the last tyrant ourselves. We failed.\"", 2.6))
	tl.tween_interval(3.0)
	tl.tween_callback(func() -> void:
		create_tween().tween_property(k, "modulate", Color(0, 0, 0, 0.6), 1.0)
		create_tween().tween_property(cam, "position", Vector2(220, -40), 1.4).set_trans(Tween.TRANS_SINE)
		say("\"KRISHKU, the World Conqueror. His alliance of monsters is everywhere.\"", 2.6))
	tl.tween_interval(3.2)
	tl.tween_callback(func() -> void:
		create_tween().tween_property(cam, "position", Vector2(0, -16), 1.0).set_trans(Tween.TRANS_SINE)
		say("\"Please help us. Defeat him and the Greenlands will finally be free!\"", 2.6))
	tl.tween_interval(3.0)
	tl.tween_callback(func() -> void:
		movi.play("attack")
		AudioManager.play_sfx("slash")
		say("Movi: \"Then let's end this. For the Greenlands!\"", 2.0))
	tl.tween_interval(2.4)
	tl.tween_callback(func() -> void:
		banner("LEVEL 21", Color(1, 0.84, 0.3), 56, 120.0)
		banner("The Alliance", Color(1, 1, 1), 32, 200.0))
	tl.tween_interval(1.8)
	tl.tween_callback(fade.bind(1.0, 0.6))
	tl.tween_interval(0.7)
	tl.tween_callback(finish)

func _arrive() -> void:
	movi.play("run")
	var t := create_tween()
	t.tween_property(movi, "position:x", 10.0, 1.8)
	t.tween_callback(movi.play.bind("idle"))
	say("Fresh from beating the Toad Baron, Movi finds wounded villagers...", 2.6)

func _on_finished() -> void:
	if not "L20" in SaveData.intros_seen:
		SaveData.intros_seen.append("L20")
		SaveData.save_game()
	LevelManager.start_level(20, true)
