extends PlayerBase

const IMAGE_PATH := "res://players/scenes/render_textures/"

@export var brush_material: Material
@export var player_material: Material

var position_textures: Array[Texture2D]
var normal_textures: Array[Texture2D]

var col_texture := DrawableTexture2D.new()
var mat_texture := DrawableTexture2D.new()
var mesh_instance: MeshInstance3D
var mesh: Mesh

func _ready() -> void:
	$Mesh.rotation.y = deg_to_rad($Cam.rot.x)
	$PaintCollision.rotation.y = $Mesh.rotation.y
	
	col_texture.setup(Global.TEXTURE_SIZE, Global.TEXTURE_SIZE,
		DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.WHITE)
	mat_texture.setup(Global.TEXTURE_SIZE, Global.TEXTURE_SIZE,
		DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color("#ff0000"))
	
	mesh_instance = $Mesh.get_node("Armature/Skeleton3D/Player")
	mesh_instance.material_override = player_material
	player_material.set_shader_parameter("col_texture", col_texture)
	player_material.set_shader_parameter("mat_texture", mat_texture)
	
	super()
	
	for anim: String in animations:
		position_textures.append(load(IMAGE_PATH + anim + "_position_texture.exr"))
		normal_textures.append(load(IMAGE_PATH + anim + "_normal_texture.exr"))

func update_animation() -> void:
	var anim_player: AnimationPlayer = $Mesh.get_node("AnimationPlayer")
	if animations.is_empty():
		animations = anim_player.get_animation_list()
		current_anim = animations.find("default")
	anim_player.play(animations[current_anim])
	await get_tree().create_timer(0.01).timeout
	mesh = mesh_instance.bake_mesh_from_current_skeleton_pose()
	$PaintCollision/Shape.shape = mesh.create_trimesh_shape()

func draw(viewport_position: Vector2, brush_size: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var cam_forward := Basis.from_euler(cam.global_rotation) * Vector3.FORWARD
	var space_state := get_world_3d().direct_space_state
	
	var origin := cam.project_ray_origin(viewport_position)
	var end := origin + cam.project_ray_normal(viewport_position) * 24.0
	var query := PhysicsRayQueryParameters3D.create(origin, end, 1 << 31)
	
	var result := space_state.intersect_ray(query)
	if !result.is_empty():
		var center: Vector3 = $Mesh.global_transform.inverse() * result.position
		var normal: Vector3 = $Mesh.global_transform.basis.inverse() * cam_forward
		brush_material.set_shader_parameter("brush_center", center)
		brush_material.set_shader_parameter("brush_radius", brush_size)
		brush_material.set_shader_parameter("camera_normal", normal)
		brush_material.set_shader_parameter("normal_texture", normal_textures[current_anim])
		
		col_texture.blit_rect(
			Rect2i(Vector2.ZERO, Vector2i.ONE * Global.TEXTURE_SIZE),
			position_textures[current_anim], Global.brush_color, 0, brush_material
		)
		var mat := Color(Global.brush_roughness, Global.brush_metallic, Global.brush_emission)
		mat_texture.blit_rect(
			Rect2i(Vector2.ZERO, Vector2i.ONE * Global.TEXTURE_SIZE),
			position_textures[current_anim], mat, 0, brush_material
		)
