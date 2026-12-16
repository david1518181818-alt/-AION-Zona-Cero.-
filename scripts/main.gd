extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const DRONE_SCRIPT = preload("res://scripts/drone.gd")
const MOBILE_SCRIPT = preload("res://scripts/mobile_controls.gd")

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_ruins()
	_create_player()
	_create_mobile_controls()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.035, 0.075, 0.12)
	sky_mat.sky_horizon_color = Color(0.22, 0.29, 0.32)
	sky_mat.ground_bottom_color = Color(0.035, 0.045, 0.04)
	sky_mat.ground_horizon_color = Color(0.16, 0.19, 0.17)
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.57, 0.65)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.17, 0.20, 0.17)
	mat.roughness = 1.0
	mesh.material_override = mat
	ground.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 0.3, 100)
	collision.shape = shape
	collision.position.y = -0.15
	ground.add_child(collision)
	add_child(ground)

func _build_ruins() -> void:
	_add_box(Vector3(-8, 1.5, -10), Vector3(5, 3, 5), Color(0.22, 0.27, 0.29))
	_add_box(Vector3(8, 2, -13), Vector3(4, 4, 7), Color(0.25, 0.29, 0.30))
	_add_box(Vector3(-13, 1, 5), Vector3(3, 2, 8), Color(0.27, 0.28, 0.25))
	_add_box(Vector3(13, 1.5, 6), Vector3(6, 3, 4), Color(0.20, 0.25, 0.27))
	_add_box(Vector3(0, 0.35, -18), Vector3(15, 0.7, 2), Color(0.12, 0.16, 0.18))
	_add_crystal(Vector3(4, 0.8, -5))
	_add_crystal(Vector3(-5, 0.8, 8))
	_add_crystal(Vector3(11, 0.8, -2))

func _add_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh.material_override = mat
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	add_child(body)

func _add_crystal(pos: Vector3) -> void:
	var crystal := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.8, 1.6, 0.8)
	crystal.mesh = mesh
	crystal.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.72, 0.9)
	mat.emission_enabled = true
	mat.emission = Color(0.02, 0.45, 0.8)
	mat.emission_energy_multiplier = 1.4
	crystal.material_override = mat
	add_child(crystal)

func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "AndroidPlayer"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.1, 3)
	add_child(player)

	var drone := Node3D.new()
	drone.name = "NEX_Companion"
	drone.set_script(DRONE_SCRIPT)
	add_child(drone)
	drone.set_meta("follow_target", player)

func _create_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	var controls := Control.new()
	controls.set_script(MOBILE_SCRIPT)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(controls)
	add_child(layer)
