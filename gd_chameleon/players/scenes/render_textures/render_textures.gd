extends Node2D

const IMAGE_PATH := "res://players/scenes/render_textures/"

@export var player_material: Material

func _ready() -> void:
	%Viewport.size = Vector2i.ONE * Global.TEXTURE_SIZE
	%Margins.material_override.set_shader_parameter("res", float(Global.TEXTURE_SIZE))
	var mesh_instance: MeshInstance3D = %Player.get_node("Armature/Skeleton3D/Player")
	mesh_instance.material_override = player_material
	mesh_instance.extra_cull_margin = 100.0
	
	var anim_player: AnimationPlayer = %Player.get_node("AnimationPlayer")
	for anim: String in anim_player.get_animation_list():
		anim_player.play(anim)
		
		player_material.set_shader_parameter("render_type", 0)
		await get_tree().create_timer(0.1).timeout
		%Viewport.get_texture().get_image().save_exr(
			IMAGE_PATH + anim + "_position_texture.exr")
		
		player_material.set_shader_parameter("render_type", 1)
		await get_tree().create_timer(0.1).timeout
		%Viewport.get_texture().get_image().save_exr(
			IMAGE_PATH + anim + "_normal_texture.exr")
	get_tree().quit()
