extends Node3D

func pick(viewport_position: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	
	var origin := cam.project_ray_origin(viewport_position)
	var end := origin + cam.project_ray_normal(viewport_position) * 64.0
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	
	var result := space_state.intersect_ray(query)
	if result.is_empty():
		var image := get_viewport().get_texture().get_image()
		Global.brush_color = image.get_pixelv(viewport_position)
		%Color.color = Global.brush_color
		return
	
	var node: Node3D = result.collider.get_parent()
	var mesh: Mesh = node.mesh
	var face: int = result.face_index
	var surface := mesh.surface_get_arrays(0)
	
	var p1: int = surface[Mesh.ARRAY_INDEX][3 * face + 0]
	var p2: int = surface[Mesh.ARRAY_INDEX][3 * face + 1]
	var p3: int = surface[Mesh.ARRAY_INDEX][3 * face + 2]
	
	var vert1: Vector3 = surface[Mesh.ARRAY_VERTEX][p1]
	var vert2: Vector3 = surface[Mesh.ARRAY_VERTEX][p2]
	var vert3: Vector3 = surface[Mesh.ARRAY_VERTEX][p3]
	
	result.position = node.global_transform.inverse() * result.position
	var weights := Geometry3D.get_triangle_barycentric_coords(
		result.position, vert1, vert2, vert3
	)
	
	var uv1: Vector2 = surface[Mesh.ARRAY_TEX_UV][p1]
	var uv2: Vector2 = surface[Mesh.ARRAY_TEX_UV][p2]
	var uv3: Vector2 = surface[Mesh.ARRAY_TEX_UV][p3]
	
	var uv := uv1 * weights.x + uv2 * weights.y + uv3 * weights.z
	uv = uv.posmod(1.0)
	
	if node.get_name() == "Player":
		var col_image: Image = node.col_texture.get_image()
		var mat_image: Image = node.mat_texture.get_image()
		uv *= Global.TEXTURE_SIZE
		Global.brush_color = col_image.get_pixelv(uv)
		var player_mat := mat_image.get_pixelv(uv)
		%Roughness.value = player_mat.r
		%Metallic.value = player_mat.g
		%Emission.value = player_mat.b
		%Color.color = Global.brush_color
		return
	
	var mat: Material = mesh.surface_get_material(0)
	if mat.albedo_texture:
		var image: Image = mat.albedo_texture.get_image()
		image.decompress()
		Global.brush_color = image.get_pixelv(uv * Vector2(image.get_size()))
	else:
		Global.brush_color = mat.albedo_color
	if mat.roughness_texture:
		var image: Image = mat.roughness_texture.get_image()
		image.decompress()
		%Roughness.value = image.get_pixelv(uv * Vector2(image.get_size())).r
	else:
		%Roughness.value = mat.roughness
	if mat.metallic_texture:
		var image: Image = mat.metallic_texture.get_image()
		image.decompress()
		%Metallic.value = image.get_pixelv(uv * Vector2(image.get_size())).r
	else:
		%Metallic.value = mat.metallic
	%Emission.value = (mat.emission / mat.albedo_color).r
	%Color.color = Global.brush_color
