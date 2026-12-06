extends Area2D
# Anything the player touches here is deadly (pits, spikes, enemies' bodies).

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("fall_out"):
		body.fall_out()
	elif body.has_method("die"):
		body.die()
