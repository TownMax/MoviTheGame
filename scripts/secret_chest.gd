extends Area2D
# The hidden treasure of the Greenlands: a free character and 25,000 coins.
var opened := false

func _ready() -> void:
	body_entered.connect(_on_body)
	if SaveData.secret_chest_found:
		opened = true
		$Sprite2D.region_rect = Rect2(16, 0, 16, 16)

func _on_body(b: Node2D) -> void:
	if opened or not b.has_method("die"):
		return
	opened = true
	SaveData.secret_chest_found = true
	$Sprite2D.region_rect = Rect2(16, 0, 16, 16)
	SaveData.total_coins += 25000
	var prize := "+25,000 coins!"
	for c in ["rogue", "mage", "ranger"]:
		if not c in SaveData.owned_characters:
			SaveData.owned_characters.append(c)
			SaveData.character_levels[c] = 0
			prize = "%s unlocked!\n+25,000 coins!" % GameData.CHARACTERS[c].name
			break
	SaveData.save_game()
	AudioManager.play_sfx("powerup")
	$Burst.emitting = true
	var sky := get_tree().current_scene.get_node_or_null("SkyHint")
	if sky == null:
		sky = preload("res://scenes/ui/sky_hint.tscn").instantiate()
		get_tree().current_scene.add_child(sky)
	sky.show_text("SECRET TREASURE! " + prize, self)
	await get_tree().create_timer(4.0).timeout
	sky.hide_text(self)
