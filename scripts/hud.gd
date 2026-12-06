extends CanvasLayer

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

func set_coins(collected: int, total: int) -> void:
	%CoinLabel.text = "%d / %d" % [collected, total]

func set_lives(lives: int) -> void:
	while %Hearts.get_child_count() < LevelManager.max_lives():   # extra heart slots
		%Hearts.add_child(%Hearts.get_child(0).duplicate())
	var hearts := %Hearts.get_children()
	for i in hearts.size():
		hearts[i].texture = heart_full if i < lives else heart_empty

func set_time(seconds: float) -> void:
	%TimeLabel.text = LevelManager.format_time(seconds)

func _on_pause_button_pressed() -> void:
	$"../PauseMenu".toggle()

# Small icon under the hearts showing the weapon in hand.
func set_weapon(weapon: String) -> void:
	var icon: TextureRect = get_node_or_null("WeaponIcon")
	if icon == null:
		icon = TextureRect.new()
		icon.name = "WeaponIcon"
		icon.position = Vector2(26, 128)
		icon.custom_minimum_size = Vector2(36, 36)
		icon.size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(icon)
	icon.texture = load(GameData.WEAPONS[weapon].icon)
	icon.visible = SaveData.equipped_weapons.size() > 1 or weapon != "sword"
