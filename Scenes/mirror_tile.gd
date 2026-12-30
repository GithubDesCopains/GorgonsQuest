extends Node2D
class_name MirrorTile

## 45-degree mirror on a marble pedestal. Solid like a wall; the laser bends by 90 degrees on it.
## "slash" is drawn "/" (right -> up), "backslash" is drawn "\" (right -> down).

const INK := Color("1A1418")
const MARBLE := Color("E3D6B4")
const MARBLE_SHADE := Color("BFAE86")
const GLASS := Color("BFE8F2")
const GLASS_SHINE := Color("F5FDFF")
const PX := 6.0

var grid_pos: Vector2i
var orientation: String = "slash"
var grid_manager: GridManager

func initialize(pos: Vector2i, new_orientation: String, grid: GridManager) -> void:
	grid_manager = grid
	grid_pos = pos
	orientation = new_orientation
	position = grid.grid_to_world(pos)
	z_index = Constants.LAYER_OBJECTS
	add_to_group("mirrors")
	grid.set_mirror(pos, new_orientation)
	queue_redraw()

func set_orientation(new_orientation: String) -> void:
	orientation = new_orientation
	queue_redraw()
	if is_inside_tree():
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.06)
		tween.tween_property(self, "scale", Vector2.ONE, 0.1)

func pane_ends() -> Array[Vector2]:
	"""The two ends of the glass pane, in local coordinates."""
	var h := Constants.TILE_SIZE * 0.5 - 14.0
	if orientation == "backslash":
		return [Vector2(-h, -h), Vector2(h, h)]
	return [Vector2(-h, h), Vector2(h, -h)]

func _draw() -> void:
	# Pedestal: ink frame, marble face, darker base, all on the 6 px grid.
	draw_rect(Rect2(Vector2(-30, -30), Vector2(60, 60)), INK)
	draw_rect(Rect2(Vector2(-24, -24), Vector2(48, 48)), MARBLE)
	draw_rect(Rect2(Vector2(-24, 12), Vector2(48, 12)), MARBLE_SHADE)
	# Glass pane as a diagonal staircase of 6 px squares, three wide.
	var slope := -1.0 if orientation == "backslash" else 1.0
	for i in range(-3, 4):
		var at := Vector2(i * PX, -i * PX * slope)
		draw_rect(Rect2(at + Vector2(-PX * 1.5, -PX * 1.5), Vector2(PX * 3.0, PX * 3.0)), INK)
	for i in range(-3, 4):
		var at := Vector2(i * PX, -i * PX * slope)
		draw_rect(Rect2(at + Vector2(-PX * 0.5, -PX * 0.5), Vector2(PX, PX)), GLASS)
	# Shine on the upper-left end of the pane.
	var shine := Vector2(-PX * 2.0, PX * 2.0 * slope)
	draw_rect(Rect2(shine + Vector2(-PX * 0.5, -PX * 0.5), Vector2(PX, PX)), GLASS_SHINE)
