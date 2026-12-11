@tool
extends WindowFrame

var slide_tween: Tween
var size_tween: Tween

var showing := false:
	set(new_showing):
		showing = new_showing
		if showing:
			slide_up()
		else:
			slide_down()

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	position.y += 256.0
	
	Global.mode_changed.connect(mode_changed)
	mode_changed(Global.mode)
	Global.move_mode_changed.connect(move_mode_changed)
	move_mode_changed(Global.move_mode)

func mode_changed(mode: Global.Mode) -> void:
	showing = mode == Global.Mode.MOVE and Global.move_mode != Global.MoveMode.GROUND

func move_mode_changed(mode: Global.MoveMode) -> void:
	match mode:
		Global.MoveMode.GROUND:
			showing = false
			shrink()
		Global.MoveMode.CAN_CLIMB:
			match Global.move_mode:
				Global.MoveMode.GROUND:
					showing = true
				Global.MoveMode.CLIMBING:
					shrink()
		Global.MoveMode.CLIMBING:
			expand()

func slide_up() -> void:
	if slide_tween:
		slide_tween.stop()
	slide_tween = create_tween()
	slide_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	slide_tween.tween_property(self, "position:y", 1008.0, 0.4)

func slide_down() -> void:
	if slide_tween:
		slide_tween.stop()
	slide_tween = create_tween()
	slide_tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	slide_tween.tween_property(self, "position:y", 1008.0 + 256.0, 0.4)

func shrink() -> void:
	if size_tween:
		size_tween.stop()
	size_tween = create_tween().set_parallel(true)
	size_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	size_tween.tween_property(self, "size:x", 61, 0.2)
	size_tween.tween_property(%ClimbControls, "position", Vector2(-48.0, 3.0), 0.2)
	
	%CenterAction/Action.text = "climb"
	%CenterAction/Input.text = "- space -"

func expand() -> void:
	if size_tween:
		size_tween.stop()
	size_tween = create_tween().set_parallel(true)
	size_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	size_tween.tween_property(self, "size:x", 165, 0.2)
	size_tween.tween_property(%ClimbControls, "position", Vector2(1.0, 3.0), 0.2)
	
	%CenterAction/Action.text = "detach"
	%CenterAction/Input.text = "- shift -"
