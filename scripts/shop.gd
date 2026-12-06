extends Control
# The Shop: characters (buy, select, upgrade), weapons (buy, equip up to 3),
# hearts (heart containers). Arrows flip through items.

const ANIM_FPS := 6.0
var mode := "characters"
var ids: Array = []
var index := 0
var frame := 0
var frame_time := 0.0
var portrait_tex := AtlasTexture.new()

func _ready() -> void:
	%Portrait.texture = portrait_tex
	for tab in [%CharTab, %WeaponTab, %HeartTab]:
		tab.custom_minimum_size.x = 160
	_set_mode("characters")

func _set_mode(new_mode: String) -> void:
	mode = new_mode
	match mode:
		"characters": ids = GameData.CHARACTERS.keys()
		"weapons": ids = GameData.WEAPONS.keys()
		_: ids = ["heart"]
	index = 0
	%Title.text = {"characters": "CHOOSE YOUR CHARACTER", "weapons": "CHOOSE YOUR WEAPONS", "hearts": "HEART CONTAINERS"}[mode]
	%CharTab.disabled = mode == "characters"
	%WeaponTab.disabled = mode == "weapons"
	%HeartTab.disabled = mode == "hearts"
	%Prev.visible = ids.size() > 1
	%Next.visible = ids.size() > 1
	_show()

func _show() -> void:
	%CoinsLabel.text = "Total coins: %d" % SaveData.total_coins
	var id: String = ids[index]
	%UpgradeButton.visible = false
	%Lock.visible = false
	%Portrait.modulate = Color.WHITE
	if mode == "characters":
		var c: Dictionary = GameData.CHARACTERS[id]
		var owned: bool = id in SaveData.owned_characters
		var level: int = SaveData.character_levels.get(id, 0)
		portrait_tex.atlas = load(c.sheet)
		portrait_tex.region = Rect2(0, 0, 32, 32)
		%Name.text = c.name.to_upper()
		%Class.text = "POWER: " + c.power.to_upper()
		%Level.text = "LV %d/%d" % [level + 1, c.max_level + 1]
		_stats(["HEARTS: %d" % c.hearts, "SPEED: %d" % roundi((c.speed + c.per_level.speed * level) * 100),
				"JUMP: %d" % roundi((c.jump + c.per_level.jump * level) * 100), "MAX LV: %d" % (c.max_level + 1)])
		%Description.text = c.power_description + "\n\n" + c.description
		%Lock.visible = not owned
		%Portrait.modulate = Color.WHITE if owned else Color(0.35, 0.3, 0.35)
		if id == SaveData.selected_character:
			_action("SELECTED", true)
		elif owned:
			_action("SELECT", false)
		else:
			_action("BUY %d" % c.price, SaveData.total_coins < c.price)
		if owned:
			%UpgradeButton.visible = true
			if level >= c.max_level:
				%UpgradeButton.text = "MAX LEVEL"
				%UpgradeButton.disabled = true
			else:
				var cost: int = c.upgrade_costs[level]
				%UpgradeButton.text = "UPGRADE %d" % cost
				%UpgradeButton.disabled = SaveData.total_coins < cost
	elif mode == "weapons":
		var w: Dictionary = GameData.WEAPONS[id]
		var owned: bool = id in SaveData.owned_weapons
		var equipped: bool = id in SaveData.equipped_weapons
		portrait_tex.atlas = load(w.icon)
		portrait_tex.region = Rect2(0, 0, 16, 16)
		%Name.text = w.name.to_upper()
		%Class.text = "WEAPON"
		%Level.text = "EQUIPPED" if equipped else ""
		_stats(["DAMAGE: %d" % w.damage, "SPEED: %.2fs" % w.cooldown,
				"PRICE: %s" % ("FREE" if w.price == 0 else str(w.price)), "SLOTS: %d/%d" % [SaveData.equipped_weapons.size(), GameData.MAX_EQUIPPED_WEAPONS]])
		%Description.text = w.description + "\n\nSwitch weapons in a level with Q / L (phone: the arrows button)."
		%Lock.visible = not owned
		%Portrait.modulate = Color.WHITE if owned else Color(0.35, 0.3, 0.35)
		if not owned:
			_action("BUY %d" % w.price, SaveData.total_coins < w.price)
		elif equipped:
			_action("UNEQUIP", SaveData.equipped_weapons.size() <= 1)   # keep at least one
		else:
			_action("EQUIP", SaveData.equipped_weapons.size() >= GameData.MAX_EQUIPPED_WEAPONS)
	else:
		var bought := SaveData.bonus_hearts
		portrait_tex.atlas = load("res://assets/sprites/heart.png")
		portrait_tex.region = Rect2(0, 0, 16, 16)
		%Name.text = "HEART CONTAINER"
		%Class.text = "+1 MAX HEART"
		%Level.text = "%d/%d" % [bought, GameData.HEART_PRICES.size()]
		_stats(["YOUR HEARTS: %d" % LevelManager.max_lives(), "BOUGHT: %d" % bought, "", ""])
		%Description.text = "Start every level with one more heart. Works for every character."
		if bought >= GameData.HEART_PRICES.size():
			_action("SOLD OUT", true)
		else:
			var price: int = GameData.HEART_PRICES[bought]
			_action("BUY %d" % price, SaveData.total_coins < price)

func _stats(lines: Array) -> void:
	var labels := %Stats.get_children()
	for i in labels.size():
		labels[i].text = lines[i]

func _action(text: String, disabled: bool) -> void:
	%ActionButton.text = text
	%ActionButton.disabled = disabled

func _pay(price: int) -> bool:
	if SaveData.total_coins < price:
		AudioManager.play_sfx("hurt")
		return false
	SaveData.total_coins -= price
	AudioManager.play_sfx("powerup")
	return true

func _on_action_pressed() -> void:
	var id: String = ids[index]
	if mode == "characters":
		if id in SaveData.owned_characters:
			SaveData.selected_character = id
			AudioManager.play_sfx("tap")
		elif _pay(GameData.CHARACTERS[id].price):
			SaveData.owned_characters.append(id)
			SaveData.character_levels[id] = 0
			SaveData.selected_character = id
	elif mode == "weapons":
		if not id in SaveData.owned_weapons:
			if _pay(GameData.WEAPONS[id].price):
				SaveData.owned_weapons.append(id)
				if SaveData.equipped_weapons.size() < GameData.MAX_EQUIPPED_WEAPONS:
					SaveData.equipped_weapons.append(id)
		elif id in SaveData.equipped_weapons:
			SaveData.equipped_weapons.erase(id)
			AudioManager.play_sfx("tap")
		else:
			SaveData.equipped_weapons.append(id)
			AudioManager.play_sfx("tap")
	else:
		if _pay(GameData.HEART_PRICES[SaveData.bonus_hearts]):
			SaveData.bonus_hearts += 1
	SaveData.save_game()
	_show()

func _on_upgrade_pressed() -> void:
	var id: String = ids[index]
	var c: Dictionary = GameData.CHARACTERS[id]
	var level: int = SaveData.character_levels.get(id, 0)
	if level < c.max_level and _pay(c.upgrade_costs[level]):
		SaveData.character_levels[id] = level + 1
		SaveData.save_game()
		_show()

func _process(delta: float) -> void:
	if mode != "characters":
		return
	frame_time += delta
	if frame_time >= 1.0 / ANIM_FPS:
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

func _on_char_tab_pressed() -> void:
	AudioManager.play_sfx("tap")
	_set_mode("characters")

func _on_weapon_tab_pressed() -> void:
	AudioManager.play_sfx("tap")
	_set_mode("weapons")

func _on_heart_tab_pressed() -> void:
	AudioManager.play_sfx("tap")
	_set_mode("hearts")

func _on_back_button_pressed() -> void:
	AudioManager.play_sfx("tap")
	if LevelManager.shop_return_level >= 0:   # came from the "visit the shop?" film
		var lvl := LevelManager.shop_return_level
		LevelManager.shop_return_level = -1
		LevelManager.start_level(lvl)
		return
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
