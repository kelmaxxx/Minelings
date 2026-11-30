extends HBoxContainer
## Debug-only: two buttons that swap area moods. Delete when the real UI exists.

@export var area_mood: AreaMood
@export var day_theme: AreaTheme = preload("res://data/spawn_day.tres")
@export var night_theme: AreaTheme = preload("res://data/spawn_night.tres")

@onready var _day_button: Button = $Day
@onready var _night_button: Button = $Night


func _ready() -> void:
	if area_mood == null:
		push_warning("ThemeDebugButtons: drag the AreaMood node into 'area_mood'.")
		return
	_day_button.pressed.connect(_show_theme.bind(day_theme))
	_night_button.pressed.connect(_show_theme.bind(night_theme))


func _show_theme(theme: AreaTheme) -> void:
	area_mood.apply_theme(theme)
