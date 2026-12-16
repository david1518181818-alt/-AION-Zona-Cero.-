extends CharacterBody3D
var health := 60.0
var attack_cooldown := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
func _ready() -> void:
	add_to_group("hostile_units")
	var body_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.55
	body_shape.shape = capsule
	add_child(body_shape)
	var shell := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.55
	shell.mesh = mesh
	var armor := StandardMaterial3D.new()
	armor.albedo_color = Color(0.20, 0.12, 0.15)
	armor.metallic = 0.65
	armor.roughness = 0.35
	shell.material_override = armor
	shell.position.y = 0.78
	add_child(shell)
	var eye := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.13
	eye_mesh.height = 0.26
	eye.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.12, 0.04)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.04, 0.01)
	eye_mat.emission_energy_multiplier = 2.0
	eye.material_override = eye_mat
	eye.position = Vector3(0, 1.05, -0.42)
	add_child(eye)
func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var player := get_tree().get_first_node_in_group("player")
	if not player:
		return
	var offset: Vector3 = player.global_position - global_position
	var distance := offset.length()
	if distance > 1.5 and distance < 24.0:
		var direction := offset.normalized()
		velocity.x = direction.x * 2.2
		velocity.z = direction.z * 2.2
		rotation.y = atan2(-direction.x, -direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	if distance <= 1.7 and attack_cooldown <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(8.0)
		attack_cooldown = 1.25
	move_and_slide()
func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		queue_free()
