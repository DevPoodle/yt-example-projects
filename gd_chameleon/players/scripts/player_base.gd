@abstract
extends CharacterBody3D
class_name PlayerBase

var animations: PackedStringArray
var current_anim := 0

var drawing := false
var last_drawn := Vector2.INF
var last_mouse_pos: Vector2i

var collided_walls: Array[Node3D]

@abstract func update_animation() -> void
@abstract func draw(viewport_position: Vector2, brush_size: float) -> void

func _ready() -> void:
	update_animation()
	Global.mode_changed.connect(mode_changed)
	$WallArea.body_entered.connect(_on_wall_area_body_entered)
	$WallArea.body_exited.connect(_on_wall_area_body_exited)

func _physics_process(delta: float) -> void:
	if Global.mode != Global.Mode.MOVE:
		return
	
	var dir := Input.get_vector("left", "right", "forward", "backward")
	var rot := deg_to_rad($Cam.rot.x)
	var h_vel := Vector2(velocity.x, velocity.z).rotated(rot)
	
	if dir != Vector2.ZERO:
		h_vel += 128.0 * dir * delta
		if h_vel.length() > 20.0:
			h_vel = h_vel.normalized() * 20.0
	elif h_vel != Vector2.ZERO:
		h_vel -= 128.0 * h_vel.normalized() * delta
		if h_vel.length() < 1.0:
			h_vel = Vector2.ZERO
	h_vel = h_vel.rotated(-rot)
	
	velocity = Vector3(h_vel.x, velocity.y, h_vel.y)
	if dir != Vector2.ZERO:
		var angle := -dir.rotated(-rot).angle() + PI / 2.0
		$Mesh.rotation.y = lerp_angle($Mesh.rotation.y, angle, 1.0 - exp(-PI * delta))
		$PaintCollision.rotation.y = $Mesh.rotation.y
	
	if Global.move_mode != Global.MoveMode.CLIMBING:
		velocity.y -= 80.0 * delta
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = 32.0
	else:
		var v_dir := float(Input.is_action_pressed("up")) - float(Input.is_action_pressed("down"))
		velocity.y = v_dir * 8.0
	
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action("pose") and event.is_pressed() and !animations.is_empty():
		current_anim = (current_anim + 1) % animations.size()
		update_animation()
	
	if Global.mode == Global.Mode.MOVE:
		match Global.move_mode:
			Global.MoveMode.CAN_CLIMB:
				if event.is_action("climb") and event.is_pressed():
					Global.move_mode = Global.MoveMode.CLIMBING
			Global.MoveMode.CLIMBING:
				if event.is_action("detach") and event.is_pressed():
					Global.move_mode = Global.MoveMode.CAN_CLIMB
		return
	
	var brush_size := lerpf(0.1, 1.0, Global.brush_size)
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			drawing = event.is_pressed()
			if drawing:
				if Global.mode == Global.Mode.PAINT:
					draw(event.position, brush_size)
				last_drawn = event.position
	
	if event is InputEventMouseMotion:
		if Global.mode != Global.Mode.PAINT:
			$Cursor.scale = Vector3.ONE * brush_size
			return
		
		var mouse_pos: Vector2 = event.position
		last_mouse_pos = mouse_pos
		update_cursor(mouse_pos, brush_size)
		if drawing:
			var steps := 0
			var cam_weight := lerpf(0.5, 1.0, $Cam.zoom)
			var step_size := lerpf(8.0, 64.0, brush_size * cam_weight)
			while last_drawn.distance_to(mouse_pos) > step_size and steps < 8:
				var direction := (mouse_pos - last_drawn).normalized()
				last_drawn += direction * step_size
				draw(last_drawn, brush_size)
				steps += 1
			last_drawn = mouse_pos
			draw(mouse_pos, brush_size)

func update_cursor(viewport_position: Vector2, brush_size: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var space_state := get_world_3d().direct_space_state
	
	var origin := cam.project_ray_origin(viewport_position)
	var end := origin + cam.project_ray_normal(viewport_position) * 24.0
	var query := PhysicsRayQueryParameters3D.create(origin, end, 1 << 31)
	
	var result := space_state.intersect_ray(query)
	if Global.mode == Global.Mode.BRUSH_SIZE_CHANGING:
		$Cursor.visible = true
		$Cursor.scale = Vector3.ONE * brush_size
		return
	
	$Cursor.visible = !result.is_empty()
	if !result.is_empty():
		$Cursor.scale = Vector3.ONE * brush_size
		$Cursor.global_position = result.position + result.normal * 0.1
		$Cursor.look_at($Cursor.global_position + result.normal)

func mode_changed(mode: Global.Mode) -> void:
	velocity = Vector3.ZERO
	if mode == Global.Mode.MOVE:
		$Cursor.visible = false
	else:
		update_cursor(last_mouse_pos, lerpf(0.1, 1.0, Global.brush_size))

func _on_wall_area_body_entered(body: Node3D) -> void:
	collided_walls.append(body)
	if Global.move_mode == Global.MoveMode.GROUND:
		Global.move_mode = Global.MoveMode.CAN_CLIMB

func _on_wall_area_body_exited(body: Node3D) -> void:
	collided_walls.erase(body)
	if collided_walls.is_empty():
		Global.move_mode = Global.MoveMode.GROUND
		velocity.y = 12.0 if Input.is_action_pressed("up") else 0.0
