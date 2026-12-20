extends Node

const SAVE_PATH := "user://save.cfg"

var unlocked_level := 0
var total_coins := 0
var best_coins := {}
var stars := {}       # level index -> best stars (1-3)
var best_times := {}  # level index -> fastest finish in seconds

# --- Meta progress (templates for Part 3: shop / characters / weapons) ---
var tutorial_done := false
var owned_characters := ["knight"]
var selected_character := "knight"
var character_levels := {"knight": 0}   # upgrade level per character
var owned_weapons := ["sword"]
var equipped_weapons := ["sword"]       # up to GameData.MAX_EQUIPPED_WEAPONS
var bonus_hearts := 0                   # extra max hearts bought in the shop
var unlocked_worlds := [0]
var beaten_bosses := []
var intros_seen := []
var secret_chest_found := false
var stashes_found := []          # hidden coin stashes already opened
var game_finished := false

func _ready() -> void:
	load_game()

# Saves the result and returns how many stars this run earned.
func complete_level(index: int, coins: int, coins_in_level: int, time: float) -> int:
	total_coins += coins
	best_coins[index] = maxi(best_coins.get(index, 0), coins)
	var earned := 1                       # star 1: finish the level
	if coins >= coins_in_level:
		earned += 1                        # star 2: collect every coin
	if time <= LevelManager.par_time(index):
		earned += 1                        # star 3: beat the par time
	stars[index] = maxi(stars.get(index, 0), earned)
	if not best_times.has(index) or time < best_times[index]:
		best_times[index] = time
	unlocked_level = maxi(unlocked_level, index + 1)
	save_game()
	return earned

func total_stars() -> int:
	var sum := 0
	for s in stars.values():
		sum += s
	return sum

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("progress", "total_coins", total_coins)
	config.set_value("progress", "best_coins", best_coins)
	config.set_value("progress", "stars", stars)
	config.set_value("progress", "best_times", best_times)
	for key in ["tutorial_done", "owned_characters", "selected_character", "character_levels",
			"owned_weapons", "equipped_weapons", "bonus_hearts", "unlocked_worlds", "beaten_bosses", "intros_seen", "secret_chest_found", "stashes_found", "game_finished"]:
		config.set_value("meta", key, get(key))
	config.save(SAVE_PATH)

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	unlocked_level = config.get_value("progress", "unlocked_level", 0)
	total_coins = config.get_value("progress", "total_coins", 0)
	best_coins = config.get_value("progress", "best_coins", {})
	stars = config.get_value("progress", "stars", {})
	best_times = config.get_value("progress", "best_times", {})
	for key in ["tutorial_done", "owned_characters", "selected_character", "character_levels",
			"owned_weapons", "equipped_weapons", "bonus_hearts", "unlocked_worlds", "beaten_bosses", "intros_seen", "secret_chest_found", "stashes_found", "game_finished"]:
		set(key, config.get_value("meta", key, get(key)))
	_clean_up()

# Old saves can name weapons or heroes the game no longer has (e.g. a removed test weapon).
# Drop those so weapon switching and the shop never look up something that doesn't exist.
func _clean_up() -> void:
	owned_weapons = owned_weapons.filter(func(w): return GameData.WEAPONS.has(w))
	equipped_weapons = equipped_weapons.filter(func(w): return GameData.WEAPONS.has(w) and w in owned_weapons)
	if not "sword" in owned_weapons:
		owned_weapons.push_front("sword")
	if equipped_weapons.is_empty():
		equipped_weapons = ["sword"]
	owned_characters = owned_characters.filter(func(c): return GameData.CHARACTERS.has(c))
	if not "knight" in owned_characters:
		owned_characters.push_front("knight")
	if not selected_character in owned_characters:
		selected_character = "knight"
