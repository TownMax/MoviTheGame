extends Node2D
# Sends hay bales rolling towards the left while Movi is near.
const BALE := preload("res://scenes/hay_bale.tscn")
@export var interval := 2.8
@export var speed := 90.0
@export var start_delay := 0.0
@export var bale_texture: Texture2D   # e.g. kitchen barrels
var t := 0.0

func _enter_tree() -> void:
	add_to_group("hazard")

func _ready() -> void:
	t = interval - 0.5 - start_delay
	if bale_texture:
		$Pile.texture = bale_texture
		$Pile2.texture = bale_texture

func _physics_process(delta: float) -> void:
	t += delta
	if t < interval:
		return
	t = 0.0
	var p := (get_tree().current_scene.get_node_or_null("Player") if get_tree().current_scene else null) as Node2D
	if p and absf(p.global_position.x - global_position.x) < 420.0:
		var b := BALE.instantiate()
		b.position = position
		b.speed = speed
		get_parent().add_child(b)
		if bale_texture:
			b.get_node("Sprite2D").texture = bale_texture
