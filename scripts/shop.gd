extends Control
# "CHOOSE YOUR CHARACTER" screen. Arrows flip through characters (or weapons).
# Buying and upgrading are templates for Phase 5 Part 3.

const SHOW_TIME := 6.0  # idle animation frames per second
var mode := "characters"
var ids: Array = []
var index := 0
var frame := 0
var frame_time := 0.0
var portrait_tex := AtlasTexture.new()

func _ready() -> void:
	%CoinsLabel.text = "Total coins: %d" % SaveData.total_coins
	%Portrait.texture = portrait_tex
	_set_mode("characters")

func _set_mode(new_mode: String) -> void:
	mode = new_mode
	ids = (GameData.CHARACTERS if mode == "characters" else GameData.WEAPONS).keys()
	index = 0
	%Title.text = "CHOOSE YOUR CHARACTER" if mode == "characters" else "CHOOSE YOUR WEAPONS"
	%CharTab.disabled = mode == "characters"
	%WeaponTab.disabled = mode == "weapons"
	_show()

func _show() -> void:
	var id: String = ids[index]
	if mode == "characters":
		var c: Dictionary = GameData.CHARACTERS[id]
		var owned: bool = id in SaveData.owned_characters
		var level: int = SaveData.character_levels.get(id, 0)
		portrait_tex.atlas = load(c.sheet)
		portrait_tex.region = Rect2(0, 0, 32, 32)
		%Name.text = c.name.to_upper()
		%Class.text = "POWER: " + c.power.to_upper()
		%Level.text = "LV %d/%d" % [level + 1, c.max_level + 1]
		_stats(["HEARTS: %d" % c.hearts, "SPEED: %d" % roundi(c.speed * 100),
				"JUMP: %d" % roundi(c.jump * 100), "MAX LV: %d" % (c.max_level + 1)])
		%Description.text = c.power_description + "\n\n" + c.description
		%Lock.visible = not owned
		%Portrait.modulate = Color.WHITE if owned else Color(0.35, 0.3, 0.35)
		if id == SaveData.selected_character:
			_action("SELECTED", true)
		elif owned:
			_action("SELECT", false)
		else:
			_action("BUY %d" % c.price, true)
		%UpgradeButton.visible = owned
		%UpgradeButton.text = "UPGRADE %d" % c.upgrade_costs[mini(level, c.upgrade_costs.size() - 1)]
	else:
		var w: Dictionary = GameData.WEAPONS[id]
		var owned: bool = id in SaveData.owned_weapons
		portrait_tex.atlas = load(w.icon)
		portrait_tex.region = Rect2(0, 0, 16, 16)
		%Name.text = w.name.to_upper()
		%Class.text = "WEAPON"
		%Level.text = "EQUIPPED" if id in SaveData.equipped_weapons else ""
		_stats(["DAMAGE: %d" % w.damage, "SPEED: %.2fs" % w.cooldown,
				"PRICE: %s" % ("FREE" if w.price == 0 else str(w.price)), "SLOTS: %d/%d" % [SaveData.equipped_weapons.size(), GameData.MAX_EQUIPPED_WEAPONS]])
		%Description.text = w.description
		%Lock.visible = not owned
		%Portrait.modulate = Color.WHITE if owned else Color(0.35, 0.3, 0.35)
		_action("EQUIPPED" if owned else "BUY %d" % w.price, true)
		%UpgradeButton.visible = false

func _stats(lines: Array) -> void:
	var labels := %Stats.get_children()
	for i in labels.size():
		labels[i].text = lines[i]

func _action(text: String, disabled: bool) -> void:
	%ActionButton.text = text
	%ActionButton.disabled = disabled   # buying comes in Part 3

func _process(delta: float) -> void:
	if mode != "characters":
		return
	frame_time += delta
	if frame_time >= 1.0 / SHOW_TIME:
		frame_time = 0.0
		frame = (frame + 1) % 4
		portrait_tex.region = Rect2(frame * 32, 0, 32, 32)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_on_prev_pressed()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_on_next_pressed()

func _on_prev_pressed() -> void:
	AudioManager.play_sfx("tap")
	index = (index - 1 + ids.size()) % ids.size()
	_show()

func _on_next_pressed() -> void:
	AudioManager.play_sfx("tap")
	index = (index + 1) % ids.size()
	_show()

func _on_action_pressed() -> void:
	if mode == "characters" and ids[index] in SaveData.owned_characters:
		SaveData.selected_character = ids[index]
		SaveData.save_game()
		AudioManager.play_sfx("powerup")
		_show()

func _on_char_tab_pressed() -> void:
	AudioManager.play_sfx("tap")
	_set_mode("characters")

func _on_weapon_tab_pressed() -> void:
	AudioManager.play_sfx("tap")
	_set_mode("weapons")

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
