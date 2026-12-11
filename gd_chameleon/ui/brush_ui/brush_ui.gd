extends Node2D

var prev_mouse_pos: Vector2i
var tween: Tween

func _ready() -> void:
	%Color.color = Global.brush_color
	%Size.value = Global.brush_size
	%Roughness.value = Global.brush_roughness
	%Metallic.value = Global.brush_metallic
	%Emission.value = Global.brush_emission
	$ColorWindow.scale = Vector2(1.2, 0.0)
	$ColorWindow.visible = false
	$PaintControlsWindow.scale = Vector2(1.2, 0.0)
	
	Global.mode_changed.connect(mode_changed)
	mode_changed(Global.mode)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and Global.mode != Global.Mode.MOVE:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			Global.mode = Global.Mode.BRUSH_SIZE_CHANGING if event.is_pressed() else Global.Mode.PAINT
	
	if event is InputEventMouseMotion:
		match Global.mode:
			Global.Mode.BRUSH_SIZE_CHANGING:
				%Size.value += float(event.relative.x) / 96.0
			Global.Mode.COLOR_PICKING:
				$ColorPicker.pick(event.position)
				prev_mouse_pos = DisplayServer.mouse_get_position()
	
	if event is InputEventKey:
		if event.is_action("paint") and event.is_pressed():
			Global.mode = Global.Mode.PAINT if Global.mode == Global.Mode.MOVE else Global.Mode.MOVE
		elif event.is_action("eyedropper") and Global.mode != Global.Mode.MOVE:
			Global.mode = Global.Mode.COLOR_PICKING if event.is_pressed() else Global.Mode.PAINT

func _on_color_color_changed(color: Color) -> void:
	Global.brush_color = color

func _on_size_value_changed(value: float) -> void:
	Global.brush_size = value

func _on_roughness_value_changed(value: float) -> void:
	Global.brush_roughness = value

func _on_metallic_value_changed(value: float) -> void:
	Global.brush_metallic = value

func _on_emission_value_changed(value: float) -> void:
	Global.brush_emission = value

func mode_changed(mode: Global.Mode) -> void:
	match mode:
		Global.Mode.MOVE:
			prev_mouse_pos = DisplayServer.mouse_get_position()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
			if tween and tween.is_running():
				tween.stop()
			tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK).set_parallel(true)
			tween.tween_property($ColorWindow, "scale", Vector2(1.2, 0.0), 0.3)
			tween.tween_property($PaintControlsWindow, "scale", Vector2(1.2, 0.0), 0.3).set_delay(0.1)
			tween.tween_interval(0.3).finished.connect($ColorWindow.set.bind("visible", false))
			
			Input.set_custom_mouse_cursor(preload("paint_cursor.png"))
		Global.Mode.PAINT:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			DisplayServer.warp_mouse(prev_mouse_pos - DisplayServer.window_get_position())
			$ColorWindow.visible = true
			
			if tween and tween.is_running():
				tween.stop()
			tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_parallel(true)
			tween.tween_property($ColorWindow, "scale", Vector2(1.0, 1.0), 0.3)
			tween.tween_property($PaintControlsWindow, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.1)
			
			Input.set_custom_mouse_cursor(preload("paint_cursor.png"))
		Global.Mode.BRUSH_SIZE_CHANGING:
			prev_mouse_pos = DisplayServer.mouse_get_position()
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		Global.Mode.COLOR_PICKING:
			prev_mouse_pos = DisplayServer.mouse_get_position()
			Input.set_custom_mouse_cursor(preload("eyedropper_cursor.png"), Input.CURSOR_ARROW, Vector2(24.0, 48.0))
