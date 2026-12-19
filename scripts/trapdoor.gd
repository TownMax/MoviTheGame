extends StaticBody2D
# Trapdoor in the floor: stand on it for a moment and it drops you into a tunnel below (stays open).
var t := 0.0

func _ready() -> void:
	if LevelManager.is_shortcut_open(self):
		_open(false)

func _physics_process(delta: float) -> void:
	if $Sprite2D.frame == 1:
		return
	var on := false
	for b in $Top.get_overlapping_bodies():
		if b.has_method("die") and b.is_on_floor():
			on = true
	t = t + delta if on else 0.0
	$Sprite2D.position.x = 16.0 + (sin(t * 70.0) * 0.6 if on else 0.0)   # it wobbles first
	if t > 0.35:
		_open(true)

func _open(fx: bool) -> void:
	$Sprite2D.frame = 1
	$CollisionShape2D.set_deferred("disabled", true)
	LevelManager.open_shortcut(self)
	if fx:
		AudioManager.play_sfx("jump")
