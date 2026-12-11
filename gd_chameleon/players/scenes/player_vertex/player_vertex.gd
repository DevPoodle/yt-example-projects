extends PlayerBase

@export var player_material: Material

var mesh := ArrayMesh.new()
var mdt := MeshDataTool.new()

func _ready() -> void:
	var mesh_instance: MeshInstance3D = $Mesh.get_child(0)
	var surface_arrays := mesh_instance.mesh.surface_get_arrays(0)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_arrays)
	mdt.create_from_surface(mesh, 0)
	
	mesh_instance.mesh = mesh
	mesh_instance.material_override = player_material
	$PaintCollision/Shape.shape = mesh.create_trimesh_shape()
	super()

func _input(event: InputEvent) -> void:
	super(event)
	commit_draw()

func update_animation() -> void:
	pass

func draw(viewport_position: Vector2, brush_size: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var cam_forward := Basis.from_euler(cam.global_rotation) * Vector3.FORWARD
	var space_state := get_world_3d().direct_space_state
	
	var origin := cam.project_ray_origin(viewport_position)
	var end := origin + cam.project_ray_normal(viewport_position) * 24.0
	var query := PhysicsRayQueryParameters3D.create(origin, end, 1 << 31)
	
	var result := space_state.intersect_ray(query)
	if !result.is_empty():
		var brush_square := brush_size * brush_size
		var center: Vector3 = $Mesh.global_transform.inverse() * result.position
		
		for i: int in mdt.get_vertex_count():
			var vertex := mdt.get_vertex(i)
			var normal := mdt.get_vertex_normal(i)
			var same_dir := normal.dot(cam_forward) < 0.25
			if vertex.distance_squared_to(center) < brush_square and same_dir:
				mdt.set_vertex_color(i, Global.brush_color)
				mdt.set_vertex_uv(i, Vector2(
					Global.brush_roughness, Global.brush_metallic
				))

func commit_draw() -> void:
	mesh.clear_surfaces()
	mdt.commit_to_surface(mesh)
