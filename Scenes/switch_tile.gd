extends Node2D
class_name SwitchTile

## Pressure plate. Held down by a pushable block or a petrified enemy resting on it.
## Its colour matches the doors that share its id.

const INK := Color("1A1418")
const PALETTE := [Color("E0645C"), Color("5C9BE0"), Color("6CC070"), Color("EBC34F"), Color("A97BD6"), Color("EE9A4D")]

var grid_pos: Vector2i
var switch_id: String = ""
var pressed: bool = false

static func color_for(id: String) -> Color:
	return PALETTE[absi(id.hash()) % PALETTE.size()]

func initialize(pos: Vector2i, id: String, grid: GridManager) -> void:
	grid_pos = pos
	switch_id = id
	position = grid.grid_to_world(pos)
	z_index = Constants.LAYER_GROUND + 1
	add_to_group("switches")
	grid.set_switch(pos, id)
	queue_redraw()

func set_pressed(value: bool) -> void:
	if pressed == value:
		return
	pressed = value
	queue_redraw()

func _draw() -> void:
	var color := color_for(switch_id)
	# 36 px plate (6 art pixels) inside a 6 px ink frame.
	draw_rect(Rect2(Vector2(-24, -24), Vector2(48, 48)), INK)
	draw_rect(Rect2(Vector2(-18, -18), Vector2(36, 36)), color.darkened(0.35) if pressed else color)
	if pressed:
		draw_rect(Rect2(Vector2(-6, -6), Vector2(12, 12)), color.lightened(0.4))   # glowing: the door is open
	else:
		draw_rect(Rect2(Vector2(-18, -18), Vector2(36, 6)), color.lightened(0.45))
