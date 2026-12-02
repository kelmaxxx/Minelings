extends Node3D
## Scatters props from data/props.json.
## Entries with "models" load real scenes; entries without fall back to primitives.

@export var props_path: String = "res://data/props.json"
@export var scatter_seed: int = 1
## Props keep out of this radius around the centre, where the ore sits.
@export var clear_radius: float = 1.4
## Props stay inside this square (half the island, minus a margin).
@export var half_extent: float = 4.4

var _palette: Dictionary = {}
var _materials: Dictionary = {}


func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(props_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("PropScatter: could not read %s as JSON." % props_path)
		return
	var data: Dictionary = parsed
	_palette = data.get("palette", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed
	for entry: Dictionary in data.get("props", []):
		for _i in int(entry.get("count", 0)):
			_spawn(entry, rng)


func _spawn(entry: Dictionary, rng: RandomNumberGenerator) -> void:
	var clear: float = float(entry.get("clear", clear_radius))
	var spot := Vector3.ZERO
	for _attempt in 12:
		spot = Vector3(
			rng.randf_range(-half_extent, half_extent), 0.0,
			rng.randf_range(-half_extent, half_extent)
		)
		if spot.length() >= clear:
			break
	var node := _make_node(entry, rng)
	node.rotation.y = rng.randf() * TAU
	add_child(node)
	# Drop it so the model's lowest point rests on the ground.
	node.position = spot + Vector3(0.0, -_visual_aabb(node).position.y, 0.0)


func _make_node(entry: Dictionary, rng: RandomNumberGenerator) -> Node3D:
	var scale_factor: float = float(entry.get("scale", 1.0)) * rng.randf_range(0.85, 1.15)
	var models: Array = entry.get("models", [])
	if not models.is_empty():
		var path: String = models[rng.randi_range(0, models.size() - 1)]
		var packed := load(path) as PackedScene
		if packed != null:
			var model := packed.instantiate() as Node3D
			model.scale = Vector3.ONE * scale_factor
			_apply_palette(model)
			return model
		push_warning("PropScatter: could not load %s, using a primitive." % path)
	return _make_primitive(entry, scale_factor)


func _make_primitive(entry: Dictionary, scale_factor: float) -> Node3D:
	var size: float = float(entry.get("size", 0.4)) * scale_factor
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(String(entry.get("color", "#9a9a9a")))
	var prop := MeshInstance3D.new()
	prop.mesh = _primitive_mesh(String(entry.get("shape", "rock")), size)
	prop.material_override = material
	return prop


func _primitive_mesh(shape: String, size: float) -> Mesh:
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


## Recolours imported models by material name, so any kit matches our palette.
func _apply_palette(root: Node3D) -> void:
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := child as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		for surface in mesh_instance.mesh.get_surface_count():
			var source := mesh_instance.get_active_material(surface)
			if source == null or not _palette.has(source.resource_name):
				continue
			var key := String(source.resource_name)
			if not _materials.has(key):
				var material := StandardMaterial3D.new()
				material.albedo_color = Color(String(_palette[key]))
				material.roughness = 1.0
				_materials[key] = material
			mesh_instance.set_surface_override_material(surface, _materials[key])


## Bounding box of every mesh under root, in root's local space.
func _visual_aabb(root: Node3D) -> AABB:
	var meshes: Array[Node] = root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		meshes.push_front(root)
	var result := AABB()
	var found := false
	for child in meshes:
		var mesh_instance := child as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var to_root := root.global_transform.affine_inverse() * mesh_instance.global_transform
		var box: AABB = to_root * mesh_instance.mesh.get_aabb()
		result = box if not found else result.merge(box)
		found = true
	return result
