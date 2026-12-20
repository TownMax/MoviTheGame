extends PhaseBoss
# BOSS 70 - THE AMBER WARDEN: the forest's guardian, chained by Shade's purple anchors.
# P1 root sweeps + falling seeds. P2 an anchor lock (break 2 crystals) + branch slams.
# P3 twin sweeps + root eruptions. Break the anchors, not the forest.

func _ready() -> void:
	max_hp = 26
	t1 = 17
	t2 = 9
	reward = 90
	super()

func attacks() -> Array:
	match phase:
		1: return ["sweep", "seeds"]
		2: return ["slam", "sweep", "seeds"]
		_: return ["twin", "erupt", "seeds"]

func _arms(up: bool) -> void:
	$AnimatedSprite2D.frame = 1 if up else 0

func run_attack(n: String) -> void:
	match n:
		"sweep":
			var dir := 1.0 if px() > position.x else -1.0
			var to := position.x + dir * 12.0 * 16.0
			_arms(true)
			_marker(position.x, to, 0.9)
			_flash(0.9, Color(1, 0.6, 0.2))
			await _wait(0.9)
			_sweep(position.x, to, 150.0)
			_shake(2.0, 0.3)
			_arms(false)
			await _wait(2.0)
		"seeds":
			var xs := [px() - 48.0, px(), px() + 48.0]
			for x in xs:
				_marker(x - 10.0, x + 10.0, 0.8, Color(1, 0.8, 0.2, 0.8))
			await _wait(0.8)
			for x in xs:
				_bolt(clampf(x, left_limit, right_limit), Color(1, 0.6, 0.25))
			await _wait(1.6)
		"slam":
			var left_half := px() < position.x
			var x0 := left_limit if left_half else position.x
			var x1 := position.x if left_half else right_limit
			_arms(true)
			_marker(x0, x1, 1.0, Color(1, 0.3, 0.1, 0.6))
			_flash(1.0, Color(1, 0.4, 0.2))
			await _wait(1.0)
			_hazard(Rect2(x0, floor_y - 18.0, x1 - x0, 18.0), 0.3, Color(0.6, 0.3, 0.12, 0.8))
			_shake(5.0, 0.4)
			AudioManager.play_sfx("stomp")
			_arms(false)
			await _wait(2.4)
		"twin":
			for k in 2:
				var dir := -1.0 if k == 0 else 1.0
				var to := position.x + dir * 12.0 * 16.0
				_marker(position.x, to, 0.8)
				await _wait(0.8)
				_sweep(position.x, to, 175.0)
				await _wait(0.5)
			await _wait(2.2)
		"erupt":
			var lanes: Array = []
			var w := 48.0
			var x := left_limit + randf_range(0.0, w)
			while x < right_limit - w:
				if randf() < 0.5 and (lanes.is_empty() or x - lanes.back() > w * 1.5):
					lanes.append(x)
				x += w
			while lanes.size() > 3:
				lanes.remove_at(randi() % lanes.size())
			for lx in lanes:
				_marker(lx, lx + w, 0.75, Color(0.75, 0.35, 1.0, 0.8))
			await _wait(0.75)
			for lx in lanes:
				_hazard(Rect2(lx, floor_y - 40.0, w, 40.0), 0.6, Color(0.45, 0.2, 0.55, 0.85))
			_shake(3.0, 0.3)
			await _wait(2.0)

func on_phase(p: int) -> void:
	if p == 2 and points.size() >= 2:
		_tip("Lira: Break the anchors, not the forest! Climb to the crystals!", 3.0)
		_crystals([points[0], points[1]], false)   # runs on its own; unlocks when both break
		while locked:   # a root sweep every 4 s while the anchors hold
			await _wait(4.0)
			if not locked:
				break
			var dir := 1.0 if px() > position.x else -1.0
			_marker(position.x, position.x + dir * 192.0, 0.9)
			await _wait(0.9)
			_sweep(position.x, position.x + dir * 192.0, 150.0)
		_tip("The anchors shatter! The Warden is fighting the strings!", 2.4)
	elif p == 3:
		_tip("Movi: Look at its eyes... one more push!", 2.2)

func _die() -> void:
	$AnimatedSprite2D.self_modulate = Color(1, 0.9, 0.5)   # the purple is gone: freed, not destroyed
	super()
