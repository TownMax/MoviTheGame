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
	var btn: Button = get_node_or_null("WeaponButton")
	if btn == null:   # small wooden badge under the hearts: tap it to swap weapons
		btn = Button.new()
		btn.name = "WeaponButton"
		btn.position = Vector2(20, 122)
		btn.custom_minimum_size = Vector2(52, 52)
		btn.size = Vector2(52, 52)
		btn.focus_mode = Control.FOCUS_NONE
		btn.theme_type_variation = &"CardButton"
		btn.expand_icon = true
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.pressed.connect(_swap_weapon)
		add_child(btn)
		var tip := Label.new()
		tip.name = "Tip"
		tip.text = "SWAP"
		tip.theme_type_variation = &"LightLabel"
		tip.add_theme_font_size_override("font_size", 14)
		tip.position = Vector2(6, 52)
		btn.add_child(tip)
	if not GameData.WEAPONS.has(weapon):
		weapon = "sword"
	btn.icon = load(GameData.WEAPONS[weapon].icon)
	var player := get_tree().current_scene.get_node_or_null("Player")
	var count: int = player.weapons().size() if player and player.has_method("weapons") else SaveData.equipped_weapons.size()
	btn.visible = count > 1
	btn.get_node("Tip").visible = count > 1

func _swap_weapon() -> void:
	Input.action_press("switch_weapon")
	# release after two physics frames - even if the level changes in between
	get_tree().create_timer(0.05, true, true).timeout.connect(Input.action_release.bind("switch_weapon"))
