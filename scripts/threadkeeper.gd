extends PhaseBoss
# BOSS 80 - THE THREADKEEPER: Shade's loom-sentinel. A rust guard body, a spinning
# arrow wheel and a web of purple threads. P1 needle volleys + thread dash.
# P2 relay shield (2 crystals, one per side) + loom gate. P3 puppet patrol + unravel.
const GUARD := preload("res://scenes/rust_guard.tscn")
const WISP := preload("res://scenes/candle_wisp.tscn")
var add: Node2D
var adds := 0

func _ready() -> void:
	max_hp = 36
	t1 = 24
	t2 = 12
	reward = 120
	super()

func _process(delta: float) -> void:
	$Wheel.rotation += delta * (6.0 if busy else 1.5)
	var p := _player()
	if p and not busy:
		$AnimatedSprite2D.flip_h = p.global_position.x < global_position.x

func attacks() -> Array:
	match phase:
		1: return ["volley", "dash"]
		2: return ["volley", "gate", "dash"]
		_: return ["patrol", "unravel", "volley", "gate"]

func _face() -> float:
	return -1.0 if px() < position.x else 1.0

func run_attack(n: String) -> void:
	match n:
		"volley":
			var high := randf() < 0.45   # high lane: stay on the ground. low lane: jump!
			var y := floor_y - (40.0 if high else 10.0)
			var dir := _face()
			_marker(position.x, position.x + dir * 300.0, 0.8, Color(0.8, 0.45, 1.0, 0.7), y + 3.0, 3.0)
			_flash(0.8, Color(1, 0.6, 1))
			await _wait(0.8)
			for i in 4:
				_arrow(Vector2(position.x + dir * 20.0, y), Vector2(dir, 0), 210.0 if phase < 3 else 230.0)
				await _wait(0.35)
			await _wait(2.0)
		"dash":
			var dir := _face()
			var to := position.x + dir * 16.0 * 16.0
			_marker(position.x, to, 0.9, Color(0.8, 0.45, 1.0, 0.7))
			_flash(0.9, Color(1, 0.6, 1))
			await _wait(0.9)
			AudioManager.play_sfx("jump")
			await _dash_to(to, 220.0)
			await _wait(2.0)   # his back is open: strike!
		"gate":
			var a := px() - 24.0
			var b := a + (72.0 if randf() < 0.5 else -72.0)
			for x in [a, b]:
				_marker(x, x + 48.0, 0.8, Color(1, 0.4, 0.2, 0.75))
			await _wait(0.8)
			_hazard(Rect2(a, floor_y - 160.0, 48.0, 160.0), 0.35, Color(0.4, 0.38, 0.45, 0.9))
			_shake(3.0, 0.2)
			await _wait(1.2)
			_hazard(Rect2(b, floor_y - 160.0, 48.0, 160.0), 0.35, Color(0.4, 0.38, 0.45, 0.9))
			_shake(3.0, 0.2)
			await _wait(2.2)
		"patrol":
			if is_instance_valid(add):
				await _wait(0.5)
				return
			var x := clampf(position.x + _face() * -96.0, left_limit + 16.0, right_limit - 16.0)
			_marker(x - 16.0, x + 16.0, 1.0, Color(0.8, 0.45, 1.0, 0.8))
			await _wait(1.0)
			adds += 1
			add = (GUARD if adds % 2 == 1 else WISP).instantiate()
			add.position = Vector2(x, floor_y if adds % 2 == 1 else floor_y - 40.0)
			get_parent().add_child(add)
			await _wait(1.5)
		"unravel":
			var dir := _face()
			var to := position.x + dir * 14.0 * 16.0
			_marker(position.x, to, 0.8, Color(0.8, 0.45, 1.0, 0.7))
			await _wait(0.8)
			await _dash_to(to, 230.0)
			await _wait(1.1)
			for i in 3:
				_arrow(Vector2(position.x - dir * 20.0, floor_y - 10.0), Vector2(-dir, 0), 230.0)
				await _wait(0.3)
			await _wait(2.5)

func on_phase(p: int) -> void:
	if p == 2 and points.size() >= 2:
		_tip("Zara: I found the weak points! Break the relay crystals!", 3.0)
		await _crystals([points[0], points[1]], true, func(i: int) -> void:
			_tip("Zara cuts the relay cable!" if i == 0 else "DZ burns the last thread! The shield is down!", 2.2))
	elif p == 3:
		_tip("DZ: Burn the bonds, not the people. Finish it!", 2.2)
