class_name AreaTheme
extends Resource
## One area mood (colors + lights). Create these in data/ as .tres files.

@export var id: StringName
@export var sky_color: Color = Color(0.53, 0.81, 0.92)
@export var fog_color: Color = Color(0.79, 0.91, 0.95)
@export var fog_density: float = 0.01
@export var ambient_color: Color = Color(0.75, 0.85, 0.9)
@export var ambient_energy: float = 0.7
@export var sun_color: Color = Color.WHITE
@export var sun_energy: float = 1.2
## Optional accent light (ore, lantern). Energy 0 = off.
@export var glow_color: Color = Color(1.0, 0.55, 0.25)
@export var glow_energy: float = 0.0
