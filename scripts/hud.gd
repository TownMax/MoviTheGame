extends CanvasLayer

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

func set_coins(collected: int, total: int) -> void:
	%CoinLabel.text = "%d / %d" % [collected, total]

func set_lives(lives: int) -> void:
	var hearts := %Hearts.get_children()
	for i in hearts.size():
		hearts[i].texture = heart_full if i < lives else heart_empty

func set_time(seconds: float) -> void:
	%TimeLabel.text = LevelManager.format_time(seconds)

func _on_pause_button_pressed() -> void:
	$"../PauseMenu".toggle()
