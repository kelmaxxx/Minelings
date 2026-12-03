extends Node
## Coins and save/load. Registered as the "GameState" autoload.

signal coins_changed(coins: int)

const SAVE_PATH := "user://save.json"

var coins: int = 0


func _ready() -> void:
	load_game()


func _exit_tree() -> void:
	save_game()


func add_coins(amount: int) -> void:
	if amount == 0:
		return
	coins = maxi(coins + amount, 0)
	coins_changed.emit(coins)


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("GameState: could not write %s." % SAVE_PATH)
		return
	file.store_string(JSON.stringify({"coins": coins}))
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("GameState: %s is corrupt, starting fresh." % SAVE_PATH)
		return
	var data: Dictionary = parsed
	coins = maxi(int(data.get("coins", 0)), 0)
	coins_changed.emit(coins)
