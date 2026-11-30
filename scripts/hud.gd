extends CanvasLayer

func set_coins(collected: int, total: int) -> void:
	$CoinLabel.text = "Coins: %d / %d" % [collected, total]
