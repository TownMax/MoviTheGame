extends CanvasLayer
# The tutorial popup that drops down from the sky.

@onready var panel: PanelContainer = $Panel
@onready var label: Label = $Panel/Label
var current_owner: Node = null
var tween: Tween

func _ready() -> void:
	panel.position.y = -200

func show_text(text: String, from: Node) -> void:
	current_owner = from
	label.text = text
	_slide(72.0, Tween.EASE_OUT, Tween.TRANS_BACK)

func hide_text(from: Node) -> void:
	if from == current_owner:   # a newer hint already took over? leave it
		current_owner = null
		_slide(-200.0, Tween.EASE_IN, Tween.TRANS_QUAD)

func _slide(y: float, ease_type: Tween.EaseType, trans: Tween.TransitionType) -> void:
	if tween:
		tween.kill()
	tween = create_tween().set_ease(ease_type).set_trans(trans)
	tween.tween_property(panel, "position:y", y, 0.35)
