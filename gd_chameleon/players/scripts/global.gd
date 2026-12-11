extends Node

enum Mode {
	MOVE, PAINT, BRUSH_SIZE_CHANGING, COLOR_PICKING
}

enum MoveMode {
	GROUND, CAN_CLIMB, CLIMBING
}

const TEXTURE_SIZE := 2048

var brush_color := Color.BLACK
var brush_size := 0.5
var brush_roughness := 1.0
var brush_metallic := 0.0
var brush_emission := 0.0

var can_climb := false
var climbing := false

var mode := Mode.MOVE:
	set(new_mode):
		mode = new_mode
		mode_changed.emit(mode)
var move_mode := MoveMode.GROUND:
	set(new_mode):
		move_mode_changed.emit(new_mode)
		move_mode = new_mode

signal mode_changed(mode: Mode)
signal move_mode_changed(mode: MoveMode)
