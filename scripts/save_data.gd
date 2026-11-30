extends Node

const SAVE_PATH := "user://save.cfg"

var unlocked_level := 0
var total_coins := 0
var best_coins := {}

func _ready() -> void:
	load_game()

func complete_level(index: int, coins: int) -> void:
	total_coins += coins
	if coins > best_coins.get(index, 0):
		best_coins[index] = coins
	unlocked_level = max(unlocked_level, index + 1)
	save_game()

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("progress", "total_coins", total_coins)
	config.set_value("progress", "best_coins", best_coins)
	config.save(SAVE_PATH)

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	unlocked_level = config.get_value("progress", "unlocked_level", 0)
	total_coins = config.get_value("progress", "total_coins", 0)
	best_coins = config.get_value("progress", "best_coins", {})
