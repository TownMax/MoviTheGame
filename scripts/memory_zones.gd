extends Node
# Memory Road (levels 89-90): the level is three worlds in one. As Movi runs from
# Greenlands to Frostpeak to Autumnwood, the sky, the backdrop and the weather change with him.
@export var frost_x := 1000.0
@export var autumn_x := 2000.0
const SKY := [Color(0.2, 0.55, 0.85), Color(0.36, 0.58, 0.84), Color(0.84, 0.38, 0.24)]
const GROUND := [Color(0.3, 0.2, 0.1), Color(0.886, 0.933, 0.98), Color(0.47, 0.17, 0.13)]
const WEATHER := [Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 0.6, 0.2, 0.85)]
var level: Node

func _ready() -> void:
	level = get_parent()
	_apply(_zone(), 1.0)

func _zone() -> int:
	var p := level.get_node_or_null("Player") as Node2D
	if p == null:
		return 0
	return 0 if p.global_position.x < frost_x else (1 if p.global_position.x < autumn_x else 2)

func _process(delta: float) -> void:
	_apply(_zone(), clampf(delta * 2.0, 0.0, 1.0))

func _apply(z: int, k: float) -> void:
	var bg := level.get_node_or_null("Background") as CanvasItem
	if bg:
		bg.modulate.a = lerpf(bg.modulate.a, 1.0 if z == 0 else 0.0, k)
	var fit := level.get_node_or_null("Backdrop/Fit")
	if fit:
		fit.get_node("PanoFrost").modulate.a = lerpf(fit.get_node("PanoFrost").modulate.a, 1.0 if z == 1 else 0.0, k)
		fit.get_node("Pano").modulate.a = lerpf(fit.get_node("Pano").modulate.a, 1.0 if z == 2 else 0.0, k)
		fit.get_node("Sky").color = fit.get_node("Sky").color.lerp(SKY[z], k)
		fit.get_node("Meadow").color = fit.get_node("Meadow").color.lerp(GROUND[z], k)
	var w := level.get_node_or_null("Player/Camera2D/FallingLeaves") as CPUParticles2D
	if w:
		w.color = w.color.lerp(WEATHER[z], k)
