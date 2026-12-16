extends Node3D
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const DRONE_SCRIPT = preload("res://scripts/drone.gd")
const MOBILE_SCRIPT = preload("res://scripts/mobile_controls.gd")
const CRYSTAL_SCRIPT = preload("res://scripts/energy_crystal.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const CACHE_SCRIPT = preload("res://scripts/salvage_cache.gd")
func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_ruins()
	_build_nature()
	_build_industrial_props()
	_build_world_details()
	_build_salvage_caches()
	_build_energy_crystals()
	_create_player()
	_spawn_enemies()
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
	env.fog_enabled = true
	env.fog_light_color = Color(0.30, 0.38, 0.40)
	env.fog_density = 0.008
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
	_add_box(Vector3(-17, 1.0, -3), Vector3(2, 2, 8), Color(0.19, 0.24, 0.25))
	_add_box(Vector3(18, 1.2, -9), Vector3(3, 2.4, 5), Color(0.16, 0.22, 0.24))
func _build_nature() -> void:
	for i in range(18):
		var x := float((i * 13) % 42) - 21.0
		var z := float((i * 17) % 42) - 21.0
		if Vector2(x, z).length() < 5.0:
			continue
		var trunk := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.12
		cylinder.bottom_radius = 0.2
		cylinder.height = 1.6
		trunk.mesh = cylinder
		trunk.position = Vector3(x, 0.8, z)
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.20, 0.17, 0.12)
		trunk.material_override = bark
		add_child(trunk)
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.85
		sphere.height = 1.4
		crown.mesh = sphere
		crown.position = Vector3(x, 1.9, z)
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.12, 0.25, 0.18)
		leaves.roughness = 1.0
		crown.material_override = leaves
		add_child(crown)
func _build_energy_crystals() -> void:
	var positions := [Vector3(4, 0, -5), Vector3(-5, 0, 8), Vector3(11, 0, -2), Vector3(-14, 0, -8), Vector3(16, 0, 12), Vector3(2, 0, -22), Vector3(-20, 0, 14)]
	for pos in positions:
		var crystal := Area3D.new()
		crystal.set_script(CRYSTAL_SCRIPT)
		crystal.position = pos
		add_child(crystal)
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

func _spawn_enemies() -> void:
	var positions := [Vector3(-10, 1.0, -5), Vector3(12, 1.0, -12), Vector3(17, 1.0, 8)]
	for pos in positions:
		var enemy := CharacterBody3D.new()
		enemy.name = "CorruptedSentinel"
		enemy.set_script(ENEMY_SCRIPT)
		enemy.position = pos
		add_child(enemy)

func _build_industrial_props() -> void:
	# Broken service road through the abandoned outpost.
	_add_box(Vector3(0, 0.025, -5), Vector3(5.5, 0.08, 34), Color(0.095, 0.11, 0.115))
	for i in range(9):
		var z := -19.0 + float(i) * 3.7
		_add_box(Vector3(-2.25, 0.08, z), Vector3(0.12, 0.035, 1.25), Color(0.42, 0.39, 0.27))
		_add_box(Vector3(2.25, 0.08, z), Vector3(0.12, 0.035, 1.25), Color(0.42, 0.39, 0.27))
	# Cargo crates and weathered industrial drums.
	_add_box(Vector3(-5.2, 0.65, -8.5), Vector3(1.3, 1.3, 1.3), Color(0.20, 0.25, 0.24))
	_add_box(Vector3(-4.1, 0.48, -8.7), Vector3(0.9, 0.95, 0.9), Color(0.25, 0.28, 0.25))
	_add_barrel(Vector3(5.2, 0.0, -10.0), Color(0.24, 0.30, 0.29))
	_add_barrel(Vector3(6.0, 0.0, -9.5), Color(0.32, 0.22, 0.16))
	_add_barrel(Vector3(-10.0, 0.0, 3.5), Color(0.24, 0.30, 0.29))
	# Low concrete barricades create cover around the road.
	_add_box(Vector3(4.3, 0.55, -2.0), Vector3(2.4, 1.1, 0.45), Color(0.28, 0.29, 0.27))
	_add_box(Vector3(-4.5, 0.55, -16.0), Vector3(2.8, 1.1, 0.45), Color(0.28, 0.29, 0.27))
func _add_barrel(pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var barrel := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.38
	cylinder.bottom_radius = 0.42
	cylinder.height = 0.95
	barrel.mesh = cylinder
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.55
	mat.roughness = 0.72
	barrel.material_override = mat
	barrel.position.y = 0.48
	body.add_child(barrel)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.42
	shape.height = 0.95
	collision.shape = shape
	collision.position.y = 0.48
	body.add_child(collision)
	add_child(body)


func _build_world_details() -> void:
	# Weathered field outpost: a container, comms mast, warning beacons and ground clutter.
	_add_box(Vector3(-8.5, 1.15, -17.5), Vector3(5.2, 2.3, 2.8), Color(0.16, 0.22, 0.23))
	for i in range(9):
		var x := -10.9 + float(i) * 0.6
		_add_box(Vector3(x, 1.15, -16.06), Vector3(0.055, 2.05, 0.055), Color(0.31, 0.35, 0.34))
	_add_box(Vector3(-8.5, 2.34, -17.5), Vector3(5.25, 0.12, 2.84), Color(0.10, 0.14, 0.15))
	# Communication mast and antenna crossbars.
	_add_box(Vector3(10.5, 3.1, -19.0), Vector3(0.16, 6.2, 0.16), Color(0.20, 0.25, 0.26))
	_add_box(Vector3(10.5, 4.4, -19.0), Vector3(2.1, 0.10, 0.10), Color(0.25, 0.29, 0.29))
	_add_box(Vector3(10.5, 2.6, -19.0), Vector3(1.35, 0.10, 0.10), Color(0.25, 0.29, 0.29))
	_add_box(Vector3(10.5, 5.1, -19.0), Vector3(0.08, 0.85, 0.08), Color(0.30, 0.34, 0.34))
	# Amber hazard beacons mark the damaged road edge.
	_add_warning_beacon(Vector3(-3.5, 0.0, -5.0))
	_add_warning_beacon(Vector3(3.5, 0.0, -14.0))
	# Shallow rain puddles catch the sky tint and break up the flat ground.
	for data in [
		[Vector3(-2.8, 0.075, -2.5), Vector2(1.8, 0.85)],
		[Vector3(2.0, 0.078, -11.0), Vector2(1.25, 0.55)],
		[Vector3(-7.0, 0.072, 7.0), Vector2(2.0, 0.9)],
		[Vector3(8.0, 0.074, 3.0), Vector2(1.4, 0.65)]
	]:
		var puddle := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = data[1]
		puddle.mesh = plane
		puddle.position = data[0]
		var wet := StandardMaterial3D.new()
		wet.albedo_color = Color(0.10, 0.16, 0.18, 0.78)
		wet.metallic = 0.28
		wet.roughness = 0.16
		wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puddle.material_override = wet
		add_child(puddle)
	# Broken concrete and rock debris, kept as cheap static meshes for Android.
	for i in range(22):
		var x := float((i * 19) % 38) - 19.0
		var z := float((i * 11) % 38) - 19.0
		if Vector2(x, z).length() < 4.5:
			continue
		var rubble := MeshInstance3D.new()
		var rock := SphereMesh.new()
		rock.radius = 0.22 + float(i % 3) * 0.09
		rock.height = rock.radius * 1.2
		rubble.mesh = rock
		rubble.position = Vector3(x, rock.radius * 0.42, z)
		rubble.scale = Vector3(1.4, 0.65, 0.9)
		var stone := StandardMaterial3D.new()
		stone.albedo_color = Color(0.22 + float(i % 4) * 0.018, 0.24, 0.23)
		stone.roughness = 0.98
		rubble.material_override = stone
		add_child(rubble)

func _add_warning_beacon(pos: Vector3) -> void:
	var base := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.16
	cylinder.bottom_radius = 0.20
	cylinder.height = 0.72
	base.mesh = cylinder
	base.position = pos + Vector3(0, 0.36, 0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12, 0.16, 0.17)
	metal.metallic = 0.72
	metal.roughness = 0.5
	base.material_override = metal
	add_child(base)
	var lamp := MeshInstance3D.new()
	var bulb := SphereMesh.new()
	bulb.radius = 0.13
	bulb.height = 0.26
	lamp.mesh = bulb
	lamp.position = pos + Vector3(0, 0.78, 0)
	var amber := StandardMaterial3D.new()
	amber.albedo_color = Color(1.0, 0.42, 0.06)
	amber.emission_enabled = true
	amber.emission = Color(1.0, 0.18, 0.015)
	amber.emission_energy_multiplier = 2.2
	lamp.material_override = amber
	add_child(lamp)
	var light := OmniLight3D.new()
	light.position = pos + Vector3(0, 0.85, 0)
	light.light_color = Color(1.0, 0.34, 0.08)
	light.light_energy = 0.7
	light.omni_range = 4.0
	add_child(light)

func _build_salvage_caches() -> void:
	for pos in [Vector3(-8.0, 0.0, 11.0), Vector3(14.0, 0.0, -5.0)]:
		var cache := Area3D.new()
		cache.name = "EmergencySalvageCache"
		cache.set_script(CACHE_SCRIPT)
		cache.position = pos
		add_child(cache)
