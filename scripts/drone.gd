extends Node3D

var target: Node3D
var elapsed := 0.0
var orb: MeshInstance3D

func _ready() -> void:
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.05, 0.65, 0.95)
	glow.emission_enabled = true
	glow.emission = Color(0.02, 0.5, 1.0)
	glow.emission_energy_multiplier = 2.0
	orb = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = 0.44
	orb.mesh = sphere
	orb.material_override = glow
	add_child(orb)
	for i in range(3):
		var mote := MeshInstance3D.new()
		var mote_mesh := SphereMesh.new()
		mote_mesh.radius = 0.045
		mote_mesh.height = 0.09
		mote.mesh = mote_mesh
		mote.material_override = glow
		mote.position = Vector3(cos(i * TAU / 3.0) * 0.34, sin(i * TAU / 3.0) * 0.18, 0)
		add_child(mote)
	var light := OmniLight3D.new()
	light.light_color = Color(0.05, 0.55, 1.0)
	light.light_energy = 0.8
	light.omni_range = 3.5
	add_child(light)

func _process(delta: float) -> void:
	elapsed += delta
	if not is_instance_valid(target):
		target = get_meta("follow_target") if has_meta("follow_target") else null
	if is_instance_valid(target):
		var desired := target.global_position + Vector3(1.25, 1.8 + sin(elapsed * 2.0) * 0.18, 0.7)
		global_position = global_position.lerp(desired, minf(delta * 4.0, 1.0))
		rotation.y += delta * 0.7
		orb.scale = Vector3.ONE * (1.0 + sin(elapsed * 3.0) * 0.06)
