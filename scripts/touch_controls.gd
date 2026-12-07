extends CanvasLayer
# Shows the on-screen buttons only on phones and tablets
# (including phone browsers), never on a PC.

@export var show_on_pc := false  # tick this to test the buttons on your PC

func _ready() -> void:
	visible = show_on_pc or Settings.is_phone()
	# only show buttons that do something for the chosen character / weapons
	$RightPad/Power.visible = SaveData.selected_character in ["rogue", "mage"]
	$RightPad/Swap.visible = false   # swap by tapping the weapon icon under the hearts (HUD)
	# buttons "push in" and bounce back so you can feel the press
	for b in $RightPad.get_children():
		if b is TouchScreenButton:
			var base: Vector2 = b.scale
			b.pressed.connect(_pop.bind(b, base * 0.9))
			b.released.connect(_pop.bind(b, base))

func _pop(b: TouchScreenButton, to: Vector2) -> void:
	var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(b, "scale", to, 0.08)
