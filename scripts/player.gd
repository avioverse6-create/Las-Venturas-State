extends CharacterBody3D

@export var walk_speed := 5.2
@export var acceleration := 18.0
@export var gravity := 19.0
var hud: Node
var camera_yaw := 0.0
var camera_pitch := -12.0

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
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#9babb4")
	torso.material_override = skin
	visual.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position.y = 1.88
	head.material_override = skin
	visual.add_child(head)
	var coat := StandardMaterial3D.new()
	coat.albedo_color = Color("#263747")
	torso.material_override = coat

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
	if Input.is_action_pressed("move_left"):
		move.x -= 1.0
	if Input.is_action_pressed("move_right"):
		move.x += 1.0
	if Input.is_action_pressed("move_forward"):
		move.y -= 1.0
	if Input.is_action_pressed("move_back"):
		move.y += 1.0
	move = move.limit_length(1.0)

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var direction := (right * move.x + forward * -move.y).normalized()
	var target := direction * walk_speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.15
	if direction.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
	move_and_slide()
