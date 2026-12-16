extends Area3D

var collected := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape_node := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.7
	shape_node.shape = shape
	add_child(shape_node)
	_build_crate()
	body_entered.connect(_on_body_entered)

func _build_crate() -> void:
	var dark := _mat(Color(0.10, 0.15, 0.17), 0.72, 0.35)
	var metal := _mat(Color(0.28, 0.34, 0.34), 0.52, 0.7)
	var glow := _mat(Color(0.04, 0.58, 0.78), 0.28, 0.1, Color(0.02, 0.35, 0.75))
	_box(Vector3(0, 0.42, 0), Vector3(1.0, 0.78, 0.82), dark)
	_box(Vector3(0, 0.84, 0), Vector3(1.06, 0.12, 0.88), metal)
	_box(Vector3(0, 0.43, -0.42), Vector3(0.72, 0.12, 0.035), glow)
	_box(Vector3(-0.43, 0.43, 0), Vector3(0.06, 0.62, 0.76), metal)
	_box(Vector3(0.43, 0.43, 0), Vector3(0.06, 0.62, 0.76), metal)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 1.0, 0)
	lamp.light_color = Color(0.04, 0.62, 1.0)
	lamp.light_energy = 0.55
	lamp.omni_range = 3.0
	add_child(lamp)

func _mat(color: Color, rough: float, metal: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	mat.metallic = metal
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 1.5
	return mat

func _box(pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.position = pos
	mesh.material_override = material
	add_child(mesh)

func _on_body_entered(body: Node3D) -> void:
	if collected or not body.is_in_group("player"):
		return
	if not body.has_method("restore_from_salvage_cache"):
		return
	collected = true
	body.restore_from_salvage_cache()
	monitoring = false
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(0.05, 0.05, 0.05), 0.22)
	tween.tween_callback(queue_free)
