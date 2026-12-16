extends CharacterBody3D
const SPEED := 5.8
const SPRINT_SPEED := 9.0
const JUMP_VELOCITY := 5.5
const TURN_SPEED := 10.0
const LOOK_SENSITIVITY := 0.006
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var camera: Camera3D
var shot_cooldown := 0.0
var pulse_cooldown := 0.0
var scan_cooldown := 0.0
var camera_pitch := -0.12
var energy := 100.0
var health := 100.0
var crystals := 0
func _ready() -> void:
	name = "AndroidPlayer"
	add_to_group("player")
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.9
	collision.shape = capsule
	add_child(collision)
	_build_android()
	_build_camera()
func _build_android() -> void:
	var dark := _material(Color(0.075, 0.105, 0.13), 0.7)
	var armor := _material(Color(0.28, 0.34, 0.37), 0.45)
	var glow := _material(Color(0.04, 0.65, 0.9), 0.25, Color(0.02, 0.35, 0.8))
	_add_capsule(Vector3(0, 0.25, 0), 0.36, 0.72, dark)
	_add_sphere(Vector3(0, 0.83, 0), 0.29, armor)
	_add_box(Vector3(0, 0.28, -0.34), Vector3(0.42, 0.36, 0.12), glow)
	for side in [-1.0, 1.0]:
		_add_box(Vector3(side * 0.48, 0.25, 0), Vector3(0.18, 0.62, 0.2), armor)
		_add_box(Vector3(side * 0.18, -0.48, 0), Vector3(0.2, 0.62, 0.25), dark)
		_add_box(Vector3(side * 0.18, -0.82, -0.08), Vector3(0.24, 0.16, 0.42), armor)
	_add_box(Vector3(0, 0.05, 0.28), Vector3(0.58, 0.55, 0.22), armor)
	_add_box(Vector3(0, -0.04, 0.405), Vector3(0.25, 0.16, 0.035), glow)
func _material(color: Color, roughness: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 1.3
	return mat
func _add_box(pos: Vector3, size: Vector3, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	mesh.material_override = mat
	add_child(mesh)
func _add_sphere(pos: Vector3, radius: float, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	mesh.mesh = sphere
	mesh.position = pos
	mesh.material_override = mat
	add_child(mesh)
func _add_capsule(pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = height
	mesh.mesh = capsule
	mesh.position = pos
	mesh.material_override = mat
	add_child(mesh)
func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.15, 0)
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 5.2
	spring.position = Vector3(0, 0.25, 0)
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72
	spring.add_child(camera)
func apply_touch_look(delta_pixels: Vector2) -> void:
	camera_pivot.rotation.y -= delta_pixels.x * LOOK_SENSITIVITY
	camera_pitch = clampf(camera_pitch - delta_pixels.y * LOOK_SENSITIVITY, -0.85, 0.35)
	camera_pivot.rotation.x = camera_pitch
func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		health = 100.0
		energy = 100.0
		global_position = Vector3(0, 1.1, 3)
		velocity = Vector3.ZERO
func collect_energy_crystal() -> void:
	crystals += 1
	energy = minf(100.0, energy + 25.0)

func restore_from_salvage_cache() -> void:
	health = minf(100.0, health + 40.0)
	energy = minf(100.0, energy + 35.0)
func _physics_process(delta: float) -> void:
	pulse_cooldown = maxf(0.0, pulse_cooldown - delta)
	shot_cooldown = maxf(0.0, shot_cooldown - delta)
	scan_cooldown = maxf(0.0, scan_cooldown - delta)
	energy = minf(100.0, energy + 5.0 * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var moving := input_vec.length() > 0.08
	var sprinting := moving and Input.is_action_pressed("sprint") and energy > 1.0
	var current_speed := SPRINT_SPEED if sprinting else SPEED
	if sprinting:
		energy = maxf(0.0, energy - 16.0 * delta)
	if moving:
		var camera_basis := camera_pivot.global_transform.basis
		var forward := -camera_basis.z
		var right := camera_basis.x
		var move_dir := (right * input_vec.x + forward * -input_vec.y).normalized()
		velocity.x = move_dir.x * current_speed
		velocity.z = move_dir.z * current_speed
		var target_angle := atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
	if Input.is_action_just_pressed("pulse") and pulse_cooldown <= 0.0 and energy >= 20.0:
		_do_pulse()
		energy -= 20.0
		pulse_cooldown = 1.8
	if Input.is_action_just_pressed("shoot") and shot_cooldown <= 0.0:
		_fire_weapon()
		shot_cooldown = 0.28
	if Input.is_action_just_pressed("scan") and scan_cooldown <= 0.0:
		_do_scan()
		scan_cooldown = 4.0
	move_and_slide()
func _do_pulse() -> void:
	for enemy in get_tree().get_nodes_in_group("hostile_units"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) < 5.5 and enemy.has_method("take_damage"):
			enemy.take_damage(35.0)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.08
	torus.outer_radius = 0.18
	ring.mesh = torus
	ring.position = Vector3(0, 0.1, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.7, 1.0, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.02, 0.45, 1.0)
	ring.material_override = mat
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3(8, 8, 8), 0.55)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.55)
	tween.tween_callback(ring.queue_free)
func _do_scan() -> void:
	for crystal in get_tree().get_nodes_in_group("energy_crystals"):
		if is_instance_valid(crystal) and crystal.has_method("set_scanned"):
			crystal.set_scanned(true)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.04
	torus.outer_radius = 0.12
	ring.mesh = torus
	ring.position = Vector3(0, 0.15, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.9, 1.0, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(0.05, 0.7, 1.0)
	ring.material_override = mat
	add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3(12, 12, 12), 0.7)
	tween.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.7)
	tween.tween_callback(ring.queue_free)

func _fire_weapon() -> void:
	if not is_instance_valid(camera):
		return
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 65.0)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var end_point := origin + direction * 65.0
	if not hit.is_empty():
		end_point = hit.position
		var target = hit.collider
		if target and target.is_in_group("hostile_units") and target.has_method("take_damage"):
			target.take_damage(35.0)
	_spawn_tracer(origin, end_point)
func _spawn_tracer(start: Vector3, finish: Vector3) -> void:
	var beam := MeshInstance3D.new()
	var line := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.12, 0.78, 1.0, 0.9)
	material.emission_enabled = true
	material.emission = Color(0.04, 0.55, 1.0)
	material.emission_energy_multiplier = 2.0
	line.surface_begin(Mesh.PRIMITIVE_LINES, material)
	line.surface_add_vertex(start)
	line.surface_add_vertex(finish)
	line.surface_end()
	beam.mesh = line
	get_tree().current_scene.add_child(beam)
	await get_tree().create_timer(0.07).timeout
	if is_instance_valid(beam):
		beam.queue_free()
