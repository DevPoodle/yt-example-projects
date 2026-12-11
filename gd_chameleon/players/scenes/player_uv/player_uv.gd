extends PlayerBase

@export var brush_texture: Texture2D
@export var player_material: Material

var col_texture := DrawableTexture2D.new()
var mat_texture := DrawableTexture2D.new()
var mesh: Mesh

func _ready() -> void:
	col_texture.setup(Global.TEXTURE_SIZE, Global.TEXTURE_SIZE,
		DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.WHITE)
	mat_texture.setup(Global.TEXTURE_SIZE, Global.TEXTURE_SIZE,
		DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color("#ff0000"))
	
	var mesh_instance: MeshInstance3D = $Mesh.find_child("Player")
	mesh_instance.material_override = player_material
	player_material.set_shader_parameter("col_texture", col_texture)
	player_material.set_shader_parameter("mat_texture", mat_texture)
	
	mesh = mesh_instance.mesh
	$PaintCollision/Shape.shape = mesh.create_trimesh_shape()
	super()

func update_animation() -> void:
	pass

func draw(viewport_position: Vector2, brush_size: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var space_state := get_world_3d().direct_space_state
	
	var origin := cam.project_ray_origin(viewport_position)
	var end := origin + cam.project_ray_normal(viewport_position) * 24.0
	var query := PhysicsRayQueryParameters3D.create(origin, end, 1 << 31)
	
	var result := space_state.intersect_ray(query)
	if !result.is_empty():
		var face: int = result.face_index
		var surface := mesh.surface_get_arrays(0)
		
		var p1: int = surface[Mesh.ARRAY_INDEX][3 * face + 0]
		var p2: int = surface[Mesh.ARRAY_INDEX][3 * face + 1]
		var p3: int = surface[Mesh.ARRAY_INDEX][3 * face + 2]
		
		var vert1: Vector3 = surface[Mesh.ARRAY_VERTEX][p1]
		var vert2: Vector3 = surface[Mesh.ARRAY_VERTEX][p2]
		var vert3: Vector3 = surface[Mesh.ARRAY_VERTEX][p3]
		
		var center: Vector3 = $Mesh.global_transform.inverse() * result.position
		var weights := Geometry3D.get_triangle_barycentric_coords(
			center, vert1, vert2, vert3
		)
		
		var uv1: Vector2 = surface[Mesh.ARRAY_TEX_UV][p1]
		var uv2: Vector2 = surface[Mesh.ARRAY_TEX_UV][p2]
		var uv3: Vector2 = surface[Mesh.ARRAY_TEX_UV][p3]
		
		var uv := uv1 * weights.x + uv2 * weights.y + uv3 * weights.z
		var int_uv := Vector2i(uv * Global.TEXTURE_SIZE)
		var rect_size: Vector2i = Vector2i.ONE * brush_size * 512.0
		
		col_texture.blit_rect(
			Rect2i(int_uv - rect_size / 2, rect_size),
			brush_texture, Global.brush_color
		)
		
		var mat := Color(Global.brush_roughness, Global.brush_metallic, Global.brush_emission)
		mat_texture.blit_rect(
			Rect2i(int_uv - rect_size / 2, rect_size),
			brush_texture, mat
		)
