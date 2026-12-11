extends SpringArm3D

var zoom := 0.5:
	set(new_zoom):
		zoom = clampf(new_zoom, 0.0, 1.0)
		var weighted := 1.0 + pow(zoom - 1.0, 3.0)
		var dist := lerpf(20.0, 4.0, weighted)
		spring_length = dist
var desired_zoom := 0.5:
	set(new_desired_zoom):
		desired_zoom = clampf(new_desired_zoom, 0.0, 1.0)
var panning := false
var rot := Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			panning = event.is_pressed()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			desired_zoom += 0.03
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			desired_zoom -= 0.03
	
	if Global.mode == Global.Mode.BRUSH_SIZE_CHANGING:
		return
	
	if event is InputEventMouseMotion and (panning or Global.mode == Global.Mode.MOVE):
		rot -= 0.3 * event.relative
		rot.y = clampf(rot.y, -85.0, 85.0)
		rotation_degrees = Vector3(rot.y, rot.x, 0.0)

func _process(delta: float) -> void:
	zoom = lerpf(zoom, desired_zoom, 1.0 - exp(-16.0 * delta))
