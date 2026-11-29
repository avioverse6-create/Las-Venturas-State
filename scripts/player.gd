extends CharacterBody3D

@export var walk_speed := 5.2
@export var sprint_speed := 8.0
@export var acceleration := 18.0
@export var gravity := 19.0
@export var jump_velocity := 7.0
var hud: Node

func _ready() -> void:
	add_to_group("player")
	_build_temporary_visual()
	_build_camera()

func set_hud(value: Node) -> void:
	hud = value

func _build_temporary_visual() -> void:
	var visual := Node3D.new()
	visual.name = "TEMPORARY_PLACEHOLDER"
	add_child(visual)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.34
	torso_mesh.height = 1.05
	torso.mesh = torso_mesh
	torso.position.y = 1.12
	var coat := StandardMaterial3D.new()
	coat.albedo_color = Color("#263747")
	torso.material_override = coat
	visual.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position.y = 1.88
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#9babb4")
	head.material_override = skin
	visual.add_child(head)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.9
	collision.shape = shape
	collision.position.y = 0.95
	add_child(collision)

func _build_camera() -> void:
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 1.55, 0)
	add_child(pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.0, 6.2)
	camera.rotation_degrees.x = -12.0
	camera.current = true
	camera.fov = 70.0
	pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	var move := Vector2.ZERO
	if hud and hud.has_method("get_move_vector"):
		move = hud.get_move_vector()
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move.y += 1.0
	move = move.limit_length(1.0)

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var direction := (right * move.x + forward * -move.y).normalized()
	var active_speed := walk_speed
	if hud and hud.has_method("is_sprint_active") and hud.is_sprint_active():
		active_speed = sprint_speed
	var target := direction * active_speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)

	var jump_pressed := false
	if hud and hud.has_method("consume_jump_request"):
		jump_pressed = hud.consume_jump_request()
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_pressed:
		velocity.y = jump_velocity
	else:
		velocity.y = -0.15

	move_and_slide()
	if direction.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
