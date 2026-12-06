extends StaticBody2D
# "?" box: bump it from below (or hit it with a weapon) for a coin prize.
@export var min_coins := 10
@export var max_coins := 30
var opened := false

func _ready() -> void:
	$Bump.body_entered.connect(_on_bump)

func _on_bump(body: Node2D) -> void:
	if body.has_method("die") and body.velocity.y <= 0.0:
		_open()

func hurt() -> void:
	_open()

func _open() -> void:
	if opened:
		return
	opened = true
	$Sprite2D.region_rect = Rect2(16, 0, 16, 16)
	var prize := randi_range(min_coins, max_coins)
	SaveData.total_coins += prize
	SaveData.save_game()
	AudioManager.play_sfx("coin")
	var t := create_tween()
	t.tween_property($Sprite2D, "position:y", -5.0, 0.08)
	t.tween_property($Sprite2D, "position:y", 0.0, 0.08)
	var label := Label.new()
	label.text = "+%d coins" % prize
	label.theme_type_variation = &"LightLabel"
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(1, 0.86, 0.35))
	label.position = Vector2(-28, -36)
	label.scale = Vector2(0.5, 0.5)
	add_child(label)
	var f := create_tween().set_parallel()
	f.tween_property(label, "position:y", -56.0, 0.9)
	f.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.4)
