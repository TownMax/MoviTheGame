extends Area2D
# Lava geyser: bubbles as a warning, then shoots a burning column up.
@export var interval := 3.0
@export var start_delay := 0.0
@export var height := 72.0
@export var one_shot := false   # the boss spawns single geysers
var timer := 0.0
var state := "idle"

func _enter_tree() -> void:
	add_to_group("hazard")

func _ready() -> void:
	timer = -start_delay
	monitoring = false
	body_entered.connect(_burn)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, height)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(0, -height / 2.0)
	$Column.emission_rect_extents = Vector2(5, height / 2.0)
	$Column.position = Vector2(0, -height / 2.0)

func _burn(b: Node2D) -> void:
	if b.has_method("die"):
		b.die()

func _physics_process(delta: float) -> void:
	timer += delta
	match state:
		"idle":
			if timer >= interval or (one_shot and timer >= 0.0):
				timer = 0.0
				state = "warn"
				$Bubbles.emitting = true
		"warn":
			if timer >= 0.8:
				timer = 0.0
				state = "fire"
				$Bubbles.emitting = false
				$Column.emitting = true
				set_deferred("monitoring", true)
				AudioManager.play_sfx("stomp")
		"fire":
			if timer >= 1.0:
				timer = 0.0
				state = "idle"
				$Column.emitting = false
				set_deferred("monitoring", false)
				if one_shot:
					queue_free()
