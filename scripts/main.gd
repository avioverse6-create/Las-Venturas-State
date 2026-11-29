extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCENE := preload("res://scenes/mobile_hud.tscn")
const MTA_WINTER_ROAD := preload("res://assets/textures/winter/mta_road_tracks.png")
const MTA_WINTER_GRAVEL := preload("res://assets/textures/winter/mta_winter_gravel.png")
const MTA_WINTER_FENCE := preload("res://assets/textures/winter/mta_winter_fence.png")

func _ready() -> void:
	_build_environment()
	_build_terrain()
	_build_road()
	_build_hills_and_trees()
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 3.0, 24)
	add_child(player)
	var hud := HUD_SCENE.instantiate()
	add_child(hud)
	player.set_hud(hud)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#55748d")
	sky_mat.sky_horizon_color = Color("#dce8ee")
	sky_mat.ground_bottom_color = Color("#718594")
	sky_mat.ground_horizon_color = Color("#dce8ee")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c8d8e3")
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color("#fff4df")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _height(x: float, z: float) -> float:
	var broad := sin(x * 0.035) * 2.8 + cos(z * 0.027) * 2.2
	var ridge := sin((x + z) * 0.018) * 3.0
	var noise := sin(x * 0.11 + z * 0.07) * cos(z * 0.09) * 0.8
	return broad + ridge + noise

func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 100
	var span := 190.0
	for z_i in range(steps):
		for x_i in range(steps):
			var x0: float = -span * 0.5 + span * float(x_i) / float(steps)
			var x1: float = -span * 0.5 + span * float(x_i + 1) / float(steps)
			var z0: float = -span * 0.5 + span * float(z_i) / float(steps)
			var z1: float = -span * 0.5 + span * float(z_i + 1) / float(steps)
			_add_ground_triangle(st, Vector3(x0, _height(x0,z0), z0), Vector3(x1, _height(x1,z0), z0), Vector3(x1, _height(x1,z1), z1))
			_add_ground_triangle(st, Vector3(x0, _height(x0,z0), z0), Vector3(x1, _height(x1,z1), z1), Vector3(x0, _height(x0,z1), z1))
	st.generate_normals()
	var mesh := st.commit()
	var ground := MeshInstance3D.new()
	ground.mesh = mesh
	ground.material_override = _winter_gravel_material(0.045)
	add_child(ground)
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

func _add_ground_triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	# Clockwise vertex order as seen from above gives upward-facing normals.
	st.add_uv(Vector2(a.x * 0.035, a.z * 0.035))
	st.add_vertex(a)
	st.add_uv(Vector2(c.x * 0.035, c.z * 0.035))
	st.add_vertex(c)
	st.add_uv(Vector2(b.x * 0.035, b.z * 0.035))
	st.add_vertex(b)

func _winter_surface_material(scale_value: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = MTA_WINTER_ROAD
	mat.albedo_color = Color.WHITE
	mat.roughness = 0.98
	mat.metallic = 0.0
	mat.uv1_scale = Vector3(scale_value, scale_value, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat

func _road_x(z: float) -> float:
	return sin(z * 0.022) * 11.0

func _add_road_vertex(st: SurfaceTool, point: Vector3, uv: Vector2) -> void:
	st.add_uv(uv)
	st.add_vertex(point)

func _build_road() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 180
	for i in range(segments):
		var z0 := -92.0 + 184.0 * float(i) / segments
		var z1 := -92.0 + 184.0 * float(i + 1) / segments
		var x0: float = _road_x(z0)
		var x1: float = _road_x(z1)
		var a := Vector3(x0 - 4.8, _height(x0,z0) + 0.16, z0)
		var b := Vector3(x0 + 4.8, _height(x0,z0) + 0.16, z0)
		var c := Vector3(x1 + 4.8, _height(x1,z1) + 0.16, z1)
		var d := Vector3(x1 - 4.8, _height(x1,z1) + 0.16, z1)
		var u0 := z0 * 0.12
		var u1 := z1 * 0.12
		_add_road_vertex(st, a, Vector2(u0, 0.0))
		_add_road_vertex(st, c, Vector2(u1, 1.0))
		_add_road_vertex(st, b, Vector2(u0, 1.0))
		_add_road_vertex(st, a, Vector2(u0, 0.0))
		_add_road_vertex(st, d, Vector2(u1, 0.0))
		_add_road_vertex(st, c, Vector2(u1, 1.0))
	st.generate_normals()
	var road_mesh := st.commit()
	var road := MeshInstance3D.new()
	road.mesh = road_mesh
	road.material_override = _winter_surface_material(1.0)
	add_child(road)

	var road_body := StaticBody3D.new()
	var road_shape := CollisionShape3D.new()
	road_shape.shape = road_mesh.create_trimesh_shape()
	road_body.add_child(road_shape)
	add_child(road_body)

	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var shoulder_st := SurfaceTool.new()
		shoulder_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(segments):
			var z0 := -92.0 + 184.0 * float(i) / segments
			var z1 := -92.0 + 184.0 * float(i + 1) / segments
			var x0: float = _road_x(z0)
			var x1: float = _road_x(z1)
			var inner0 := Vector3(x0 + side * 4.8, _height(x0,z0) + 0.19, z0)
			var outer0 := Vector3(x0 + side * 6.1, _height(x0,z0) + 0.19, z0)
			var inner1 := Vector3(x1 + side * 4.8, _height(x1,z1) + 0.19, z1)
			var outer1 := Vector3(x1 + side * 6.1, _height(x1,z1) + 0.19, z1)
			_add_ground_triangle(shoulder_st, inner0, outer0, outer1)
			_add_ground_triangle(shoulder_st, inner0, outer1, inner1)
		shoulder_st.generate_normals()
		shoulder.mesh = shoulder_st.commit()
		shoulder.material_override = _winter_gravel_material(0.045)
		add_child(shoulder)
		var shoulder_body := StaticBody3D.new()
		var shoulder_shape := CollisionShape3D.new()
		shoulder_shape.shape = shoulder.mesh.create_trimesh_shape()
		shoulder_body.add_child(shoulder_shape)
		add_child(shoulder_body)
	_build_snowbanks(segments)
	_build_roadside_fences(segments)

func _winter_gravel_material(scale_value: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = MTA_WINTER_GRAVEL
	mat.roughness = 1.0
	mat.uv1_scale = Vector3(scale_value, scale_value, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat


func _build_snowbanks(segments: int) -> void:
	# Raised snow shoulders keep the road visually separated from the terrain.
	for side in [-1.0, 1.0]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(segments):
			var z0 := -92.0 + 184.0 * float(i) / segments
			var z1 := -92.0 + 184.0 * float(i + 1) / segments
			var rx0 := _road_x(z0)
			var rx1 := _road_x(z1)
			var inner0 := Vector3(rx0 + side * 6.0, _height(rx0 + side * 6.0, z0) + 0.18, z0)
			var crest0 := Vector3(rx0 + side * 6.75, _height(rx0 + side * 6.75, z0) + 0.72, z0)
			var outer0 := Vector3(rx0 + side * 7.55, _height(rx0 + side * 7.55, z0) + 0.08, z0)
			var inner1 := Vector3(rx1 + side * 6.0, _height(rx1 + side * 6.0, z1) + 0.18, z1)
			var crest1 := Vector3(rx1 + side * 6.75, _height(rx1 + side * 6.75, z1) + 0.72, z1)
			var outer1 := Vector3(rx1 + side * 7.55, _height(rx1 + side * 7.55, z1) + 0.08, z1)
			_add_ground_triangle(st, inner0, crest0, crest1)
			_add_ground_triangle(st, inner0, crest1, inner1)
			_add_ground_triangle(st, crest0, outer0, outer1)
			_add_ground_triangle(st, crest0, outer1, crest1)
		st.generate_normals()
		var bank_mesh := st.commit()
		var bank := MeshInstance3D.new()
		bank.mesh = bank_mesh
		bank.material_override = _winter_gravel_material(0.06)
		add_child(bank)
		var bank_body := StaticBody3D.new()
		var bank_collision := CollisionShape3D.new()
		bank_collision.shape = bank_mesh.create_trimesh_shape()
		bank_body.add_child(bank_collision)
		add_child(bank_body)

func _build_roadside_fences(segments: int) -> void:
	var fence_mat := StandardMaterial3D.new()
	fence_mat.albedo_texture = MTA_WINTER_FENCE
	fence_mat.roughness = 0.92
	fence_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fence_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for side in [-1.0, 1.0]:
		for i in range(0, segments, 12):
			var z0 := -92.0 + 184.0 * float(i) / segments
			var z1 := -92.0 + 184.0 * float(mini(i + 12, segments)) / segments
			var x0: float = _road_x(z0) + side * 8.15
			var x1: float = _road_x(z1) + side * 8.15
			var y0 := _height(x0, z0) + 0.2
			var y1 := _height(x1, z1) + 0.2
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_material(fence_mat)
			st.add_uv(Vector2(0, 0.0)); st.add_vertex(Vector3(x0, y0, z0))
			st.add_uv(Vector2(1, 0.0)); st.add_vertex(Vector3(x1, y1, z1))
			st.add_uv(Vector2(1, 0.34)); st.add_vertex(Vector3(x1, y1 + 1.25, z1))
			st.add_uv(Vector2(0, 0.0)); st.add_vertex(Vector3(x0, y0, z0))
			st.add_uv(Vector2(1, 0.34)); st.add_vertex(Vector3(x1, y1 + 1.25, z1))
			st.add_uv(Vector2(0, 0.34)); st.add_vertex(Vector3(x0, y0 + 1.25, z0))
			st.generate_normals()
			var panel := MeshInstance3D.new()
			panel.mesh = st.commit()
			add_child(panel)
			var fence_body := StaticBody3D.new()
			var fence_collision := CollisionShape3D.new()
			var fence_box := BoxShape3D.new()
			fence_box.size = Vector3(0.16, 1.25, Vector2(x1 - x0, z1 - z0).length())
			fence_collision.shape = fence_box
			fence_collision.position = Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 + 0.62, (z0 + z1) * 0.5)
			fence_collision.rotation.y = atan2(x1 - x0, z1 - z0)
			fence_body.add_child(fence_collision)
			add_child(fence_body)

func _build_hills_and_trees() -> void:
	for i in range(18):
		var z := -82.0 + float(i) * 9.2
		for side in [-1.0, 1.0]:
			var x: float = side * (24.0 + float((i * 13) % 17))
			_add_pine(Vector3(x, _height(x,z), z), 2.2 + float(i % 4) * 0.45)
	for i in range(8):
		var x: float = -78.0 + float(i) * 22.0
		var z := -86.0 if i % 2 == 0 else 86.0
		_add_hill(Vector3(x, _height(x,z) - 1.0, z), Vector3(16.0, 10.0 + float(i % 3) * 3.0, 18.0))

func _add_pine(pos: Vector3, scale_value: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.25
	trunk_mesh.height = 2.1 * scale_value
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, scale_value, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("#5c5148")
	trunk.material_override = bark
	add_child(trunk)
	var trunk_body := StaticBody3D.new()
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.22 * scale_value
	trunk_shape.height = 2.1 * scale_value
	trunk_collision.shape = trunk_shape
	trunk_collision.position = trunk.position
	trunk_body.add_child(trunk_collision)
	add_child(trunk_body)
	for tier in range(3):
		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = scale_value * (0.72 - tier * 0.12)
		cone.height = scale_value * 1.05
		crown.mesh = cone
		crown.position = pos + Vector3(0, scale_value * (1.25 + tier * 0.62), 0)
		var pine_mat := StandardMaterial3D.new()
		pine_mat.albedo_color = Color("#42616a")
		crown.material_override = pine_mat
		add_child(crown)

func _add_hill(pos: Vector3, size: Vector3) -> void:
	var hill := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	hill.mesh = sphere
	hill.position = pos
	hill.scale = size
	hill.material_override = _winter_gravel_material(0.045)
	add_child(hill)
	var hill_body := StaticBody3D.new()
	var hill_shape := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.0
	hill_shape.shape = shape
	hill_shape.scale = size
	hill_shape.position = pos
	hill_body.add_child(hill_shape)
	add_child(hill_body)
