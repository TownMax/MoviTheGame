extends StaticBody2D
# Root gate: opened for a few seconds by a timed switch with the same link.
# It never closes on top of Movi - it waits until he is through.
@export var link := 0
@export var height := 7
var left := 0.0

func _ready() -> void:
	add_to_group("gate_%d" % link)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 16 * height)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(8, 8 * height)
	var inside := RectangleShape2D.new()
	inside.size = Vector2(20, 16 * height)
	$Inside/CollisionShape2D.shape = inside
	$Inside/CollisionShape2D.position = Vector2(8, 8 * height)
	$Sprite2D.region_rect = Rect2(0, 0, 16, 16 * height)
	$Count.position = Vector2(-12, -26)

func open_for(time: float) -> void:
	left = time
	$CollisionShape2D.set_deferred("disabled", true)
	modulate.a = 0.25
	$Count.show()

func _process(delta: float) -> void:
	if left <= 0.0:
		return
	left -= delta
	$Count.text = str(ceili(maxf(left, 0.0)))
	if left < 2.0:   # flashing: hurry!
		modulate.a = 0.25 + 0.5 * absf(sin(left * 12.0))
	if left <= 0.0:
		if $Inside.get_overlapping_bodies().any(func(b: Node2D) -> bool: return b.has_method("die")):
			left = 0.2   # Movi is standing in the doorway: wait for him
			return
		$CollisionShape2D.set_deferred("disabled", false)
		modulate.a = 1.0
		$Count.hide()
		AudioManager.play_sfx("stomp")
