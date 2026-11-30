class_name AreaMood
extends Node
## Blends the scene's WorldEnvironment + DirectionalLight3D to an AreaTheme.

@export var world_environment: WorldEnvironment
@export var sun: DirectionalLight3D
## Optional: accent light for the ore / props. Leave empty until you add one.
@export var glow_light: OmniLight3D
@export var default_theme: AreaTheme
@export var transition_duration: float = 1.0

var _tween: Tween


func _ready() -> void:
	if world_environment == null or sun == null or world_environment.environment == null:
		push_warning("AreaMood: assign WorldEnvironment (with an Environment) and Sun in the inspector.")
		return
	# Duplicate so tweens don't edit the shared Environment resource of other scenes.
	world_environment.environment = world_environment.environment.duplicate()
	if default_theme != null:
		apply_theme(default_theme, 0.0)


func apply_theme(theme: AreaTheme, duration: float = -1.0) -> void:
	if theme == null:
		return
	if duration < 0.0:
		duration = transition_duration
	var env: Environment = world_environment.environment
	# Force the modes that make the theme colors actually visible.
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR

	if _tween != null and _tween.is_valid():
		_tween.kill()

	if duration <= 0.0:
		_apply_values(env, theme)
		return

	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(env, "background_color", theme.sky_color, duration)
	_tween.tween_property(env, "fog_light_color", theme.fog_color, duration)
	_tween.tween_property(env, "fog_density", theme.fog_density, duration)
	_tween.tween_property(env, "ambient_light_color", theme.ambient_color, duration)
	_tween.tween_property(env, "ambient_light_energy", theme.ambient_energy, duration)
	_tween.tween_property(sun, "light_color", theme.sun_color, duration)
	_tween.tween_property(sun, "light_energy", theme.sun_energy, duration)
	if glow_light != null:
		_tween.tween_property(glow_light, "light_color", theme.glow_color, duration)
		_tween.tween_property(glow_light, "light_energy", theme.glow_energy, duration)


func _apply_values(env: Environment, theme: AreaTheme) -> void:
	env.background_color = theme.sky_color
	env.fog_light_color = theme.fog_color
	env.fog_density = theme.fog_density
	env.ambient_light_color = theme.ambient_color
	env.ambient_light_energy = theme.ambient_energy
	sun.light_color = theme.sun_color
	sun.light_energy = theme.sun_energy
	if glow_light != null:
		glow_light.light_color = theme.glow_color
		glow_light.light_energy = theme.glow_energy
