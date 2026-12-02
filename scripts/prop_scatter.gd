extends Node3D
## Scatters placeholder props from data/props.json.
## When real models arrive, only _make_mesh() changes; the data file stays.

@export var props_path: String = "res://data/props.json"
@export var scatter_seed: int = 1
## Props keep out of this radius around the centre, where the ore sits.
@export var clear_radius: float = 1.4
## Props stay inside this square (half the island, minus a margin).
@export var half_extent: float = 4.4


func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(props_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("PropScatter: could not read %s as JSON." % props_path)
		return
	var data: Dictionary = parsed
	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed
	for entry: Dictionary in data.get("props", []):
		for _i in int(entry.get("count", 0)):
			_spawn(entry, rng)


func _spawn(entry: Dictionary, rng: RandomNumberGenerator) -> void:
	var spot := Vector3.ZERO
	for _attempt in 12:
		spot = Vector3(
			rng.randf_range(-half_extent, half_extent), 0.0,
			rng.randf_range(-half_extent, half_extent)
		)
		if spot.length() >= clear_radius:
			break
	var size: float = float(entry.get("size", 0.4)) * rng.randf_range(0.8, 1.2)
	var mesh := _make_mesh(String(entry.get("shape", "rock")), size)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(String(entry.get("color", "#9a9a9a")))
	var prop := MeshInstance3D.new()
	prop.mesh = mesh
	prop.material_override = material
	# Sit the mesh on the ground: half its own height.
	prop.position = spot + Vector3(0.0, mesh.get_aabb().size.y * 0.5, 0.0)
	prop.rotation.y = rng.randf() * TAU
	add_child(prop)


func _make_mesh(shape: String, size: float) -> Mesh:
	match shape:
		"stump":
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = size
			cylinder.bottom_radius = size * 1.2
			cylinder.height = size * 1.8
			return cylinder
		"flower":
			var box := BoxMesh.new()
			box.size = Vector3(size, size, size)
			return box
		_:
			var sphere := SphereMesh.new()
			sphere.radius = size
			sphere.height = size * 1.4
			return sphere
