extends Node

var score := 0
var total_coins := 0

@onready var hud = $"../HUD"

func _ready() -> void:
	total_coins = $"../coins".get_child_count()
	hud.set_coins(score, total_coins)

func add_point() -> void:
	score += 1
	hud.set_coins(score, total_coins)
