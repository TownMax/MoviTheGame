extends Node2D
# After the boss: a peek at World 2 with a different look and mood.

func _ready() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(%Glow, "modulate:a", 0.35, 1.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property(%Glow, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE)

func _on_menu_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
