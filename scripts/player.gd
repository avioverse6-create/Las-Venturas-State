extends CharacterBody3D

@export var walk_speed := 5.2
@export var sprint_speed := 8.0
@export var acceleration := 18.0
@export var gravity := 19.0
@export var jump_velocity := 7.0
@export_file("*.glb", "*.gltf", "*.tscn") var character_model_path := "res://assets/characters/player.glb"

var hud: Node
var visual_root: Node3D
var camera_pivot: Node3D
var animation_player: AnimationPlayer
var animation_names := {"idle": "", "walk": "", "run": "", "jump": ""}
var current_animation := ""
var jump_animation_locked := false

func _ready() -> void:
	add_to_group("player")
	_build_character()
	_build_camera()

func set_hud(value: Node) -> void:
	hud = value

func _build_character() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.9
	collision.shape = shape
	collision.position.y = 0.95
	add_child(collision)

	visual_root = Node3D.new()
	visual_root.name = "CharacterVisual"
	add_child(visual_root)

	if ResourceLoader.exists(character_model_path):
		var packed := load(character_model_path) as PackedScene
		if packed:
			var model := packed.instantiate()
			visual_root.add_child(model)
			animation_player = _find_animation_player(model)
			if animation_player:
				_map_animations()
				_load_external_animations()
				_play_animation("idle")
			return

	_build_temporary_visual()

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _map_animations() -> void:
	if not animation_player:
		return
	for anim_name in animation_player.get_animation_list():
		var key := String(anim_name).to_lower()
		if animation_names["idle"] == "" and (key.contains("idle") or key.contains("stand") or key.contains("mannequin")):
			animation_names["idle"] = String(anim_name)
		elif animation_names["walk"] == "" and key.contains("walk"):
			animation_names["walk"] = String(anim_name)
		elif animation_names["run"] == "" and (key.contains("run") or key.contains("sprint")):
			animation_names["run"] = String(anim_name)
		elif animation_names["jump"] == "" and (key.contains("jump") or key.contains("takeoff")):
			animation_names["jump"] = String(anim_name)
	if animation_names["idle"] == "" and not animation_player.get_animation_list().is_empty():
		animation_names["idle"] = String(animation_player.get_animation_list()[0])

func _load_external_animations() -> void:
	var directory := DirAccess.open("res://assets/characters/animations")
	if directory == null:
		return
	var target_library := animation_player.get_animation_library("")
	if target_library == null:
		target_library = AnimationLibrary.new()
		animation_player.add_animation_library("", target_library)
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while file_name != "":
		if not directory.current_is_dir() and file_name.to_lower().ends_with(".glb"):
			var state := _animation_state_from_name(file_name.to_lower())
			if state != "":
				var packed := load("res://assets/characters/animations/" + file_name) as PackedScene
				if packed:
					var source_root := packed.instantiate()
					var source_player := _find_animation_player(source_root)
					if source_player:
						var source_names := source_player.get_animation_list()
						if not source_names.is_empty():
							var source_animation := source_player.get_animation(source_names[0]).duplicate(true)
							if target_library.has_animation(state):
								target_library.remove_animation(state)
							target_library.add_animation(state, source_animation)
							animation_names[state] = state
					source_root.free()
		file_name = directory.get_next()
	directory.list_dir_end()

func _animation_state_from_name(file_name: String) -> String:
	if file_name.contains("idle") or file_name.contains("stand"):
		return "idle"
	if file_name.contains("walk"):
		return "walk"
	if file_name.contains("run") or file_name.contains("sprint"):
		return "run"
	if file_name.contains("jump") or file_name.contains("takeoff"):
		return "jump"
	return ""

func _play_animation(state: String) -> void:
	if not animation_player:
		return
	var chosen: String = animation_names.get(state, "")
	if chosen == "" and state == "run":
		chosen = animation_names["walk"]
	if chosen == "" and state == "jump":
		chosen = animation_names["idle"]
	if chosen == "" or chosen == current_animation:
		return
	current_animation = chosen
	animation_player.play(chosen)

func _build_temporary_visual() -> void:
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.34
	torso_mesh.height = 1.05
	torso.mesh = torso_mesh
	torso.position.y = 1.12
	var coat := StandardMaterial3D.new()
	coat.albedo_color = Color("#263747")
	torso.material_override = coat
	visual_root.add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.position.y = 1.88
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#9babb4")
	head.material_override = skin
	visual_root.add_child(head)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.0, 6.2)
	camera.rotation_degrees.x = -12.0
	camera.current = true
	camera.fov = 70.0
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	if hud and hud.has_method("consume_look_delta"):
		var look: Vector2 = hud.consume_look_delta()
		rotation.y -= look.x * 0.006
		if camera_pivot:
			camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - look.y * 0.004, deg_to_rad(-38.0), deg_to_rad(28.0))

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
	var sprinting := hud != null and hud.has_method("is_sprint_active") and hud.is_sprint_active()
	var active_speed := sprint_speed if sprinting else walk_speed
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

	if not is_on_floor():
		_play_animation("jump")
	elif direction.length() > 0.08:
		_play_animation("run" if sprinting else "walk")
	else:
		_play_animation("idle")
