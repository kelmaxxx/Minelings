extends Label
## Shows GameState.coins and keeps up with it.

func _ready() -> void:
	GameState.coins_changed.connect(_show_coins)
	_show_coins(GameState.coins)


func _show_coins(coins: int) -> void:
	text = "%d coins" % coins
