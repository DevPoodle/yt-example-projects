@tool
extends Node2D
class_name WindowFrame

enum States {
	Visible, Unpopped
}

@export var size := Vector2i(160, 90):
	set(new_size):
		size = new_size
		$Window.size = size
		$Window.position = -size / 2
		$BG.size = size - Vector2i(6, 14)
		$BG.position = -size / 2 + Vector2i(3, 11)
		$Title.position = -size / 2 + Vector2i(3, 3)
		
		if has_node("Clip"):
			var clip: ColorRect = get_node("Clip")
			clip.size = $BG.size
			clip.position = $BG.position

@export var title := "window":
	set(new_title):
		title = new_title
		$Title.text = title

@export var reduced_icons := false:
	set(new_reduced_icons):
		reduced_icons = new_reduced_icons
		if !reduced_icons:
			$Window.texture = preload("window_nine_patch.png")
		else:
			$Window.texture = preload("window_nine_patch_reduced_icons.png")

@export var starting_state := States.Visible

@export var bg_color := Color.WHITE:
	set(new_bg_color):
		bg_color = new_bg_color
		$BG.color = bg_color

var _tween: Tween

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	match starting_state:
		States.Visible:
			pass
		States.Unpopped:
			scale = Vector2(1.2, 0.0)

func pop_in() -> Signal:
	if _tween:
		_tween.stop()
	_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_tween.tween_property(self, "scale", Vector2.ONE, 0.4)
	return _tween.finished

func pop_out() -> Signal:
	if _tween:
		_tween.stop()
	_tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	_tween.tween_property(self, "scale", Vector2(1.2, 0.0), 0.4)
	return _tween.finished
