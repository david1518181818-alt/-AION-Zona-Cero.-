extends Area3D
var phase := 0.0
var crystal_mesh: MeshInstance3D
func _ready() -> void:
	add_to_group("energy_crystals")
	var shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = 1.25
	shape.shape = sphere_shape
	add_child(shape)
	crystal_mesh = MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.65, 1.1, 0.65)
	crystal_mesh.mesh = prism
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.04, 0.65, 0.95)
	mat.emission_enabled = true
	mat.emission = Color(0.02, 0.48, 1.0)
	mat.emission_energy_multiplier = 1.8
	crystal_mesh.material_override = mat
	add_child(crystal_mesh)
	var light := OmniLight3D.new()
	light.light_color = Color(0.05, 0.55, 1.0)
	light.light_energy = 0.55
	light.omni_range = 2.8
	add_child(light)
func _process(delta: float) -> void:
	phase += delta
	rotation.y += 1.2 * delta
	crystal_mesh.position.y = 0.8 + sin(phase * 2.2) * 0.12
	var player := get_tree().get_first_node_in_group("player")
	if player and global_position.distance_to(player.global_position) < 1.45:
		if player.has_method("collect_energy_crystal"):
			player.collect_energy_crystal()
			queue_free()
func set_scanned(active: bool) -> void:
	if crystal_mesh:
		crystal_mesh.scale = Vector3.ONE * (1.35 if active else 1.0)
