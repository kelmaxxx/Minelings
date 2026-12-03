class_name OreNode
extends Node3D
## Pays coins on a timer. Stats live in data/ores.json; the model is a child node.

@export var ore_id: StringName = &"stone"
@export var ores_path: String = "res://data/ores.json"

var _coins_per_tick: int = 0
var _seconds_per_tick: float = 1.0
var _elapsed: float = 0.0


func _ready() -> void:
	_load_stats()


func _process(delta: float) -> void:
	if _seconds_per_tick <= 0.0:
		return
	_elapsed += delta
	while _elapsed >= _seconds_per_tick:
		_elapsed -= _seconds_per_tick
		GameState.add_coins(_coins_per_tick)


func _load_stats() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ores_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("OreNode: could not read %s." % ores_path)
		return
	var data: Dictionary = parsed
	for entry: Dictionary in data.get("ores", []):
		if StringName(entry.get("id", "")) == ore_id:
			_coins_per_tick = int(entry.get("coins_per_tick", 0))
			_seconds_per_tick = float(entry.get("seconds_per_tick", 1.0))
			return
	push_warning("OreNode: no ore with id '%s' in %s." % [ore_id, ores_path])
