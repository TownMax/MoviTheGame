extends CanvasLayer

func set_coins(collected: int, total: int) -> void:
	%CoinLabel.text = "%d / %d" % [collected, total]

func _on_pause_button_pressed() -> void:
	$"../PauseMenu".toggle()
