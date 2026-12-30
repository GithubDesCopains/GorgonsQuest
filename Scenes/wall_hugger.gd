extends Enemy
class_name WallHugger

## Wall hugger: walks along the wall or water edge it stands against. In the middle of open ground it first heads for the
## nearest wall. It cannot be petrified (the gaze does nothing), so it can never become a statue.
## Right-hand rule: keep the wall on the right; turn right if open, then straight, then left, then back.

const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const SEARCH_LIMIT := 60   # how far (in cells) it looks for the nearest wall

var facing_direction: Vector2i = Vector2i.DOWN

func _ready():
	super._ready()
	move_speed = 150.0
	wait_time = 0.25

func is_immune_to_petrification() -> bool:
	return true

func petrify() -> void:
	# Immune: the base class shows the "no effect" flash (show_immune_flash) and does nothing else.
	super.petrify()

func show_immune_flash() -> void:
	if not is_instance_valid(creature_art) or not is_inside_tree():
		return
	var tween := create_tween()
	tween.tween_property(creature_art, "modulate", Color(1.7, 1.7, 1.7, 1.0), 0.07)
	tween.tween_property(creature_art, "modulate", Color.WHITE, 0.12)

func try_patrol_move() -> void:
	if not grid_manager or petrified or is_squashed:
		return
	var chosen := choose_wall_follow_direction(grid_manager, current_grid_pos, facing_direction)
	if chosen == Vector2i.ZERO:
		return
	var next_pos := current_grid_pos + chosen
	var player = get_tree().get_first_node_in_group("player")
	if player and player.is_alive and next_pos == player.current_grid_pos:
		game_manager.player_hit_by_enemy()
		return
	facing_direction = chosen
	current_direction = direction_to_enum(chosen)
	target_grid_pos = next_pos
	is_moving = true

func is_wall_cell(grid: GridManager, cell: Vector2i) -> bool:
	"""What counts as a wall for the hugger: anything it cannot walk on (wall, water, pit, border, block, mirror)."""
	return not grid.is_enemy_walkable(cell)

func is_touching_wall(grid: GridManager, from_pos: Vector2i) -> bool:
	for dir in DIRECTIONS:
		if is_wall_cell(grid, from_pos + dir):
			return true
	return false

func nearest_wall_direction(grid: GridManager, from_pos: Vector2i) -> Vector2i:
	"""First step toward the nearest wall, found by walking out in rings (breadth-first over walkable cells).
	ZERO when there is no wall to reach."""
	var frontier: Array[Vector2i] = [from_pos]
	var first_step: Dictionary = {from_pos: Vector2i.ZERO}
	var head := 0
	while head < frontier.size() and head < 4000:
		var current: Vector2i = frontier[head]
		head += 1
		if absi(current.x - from_pos.x) + absi(current.y - from_pos.y) > SEARCH_LIMIT:
			break
		for dir in DIRECTIONS:
			var next := current + dir
			if first_step.has(next):
				continue
			if is_wall_cell(grid, next):
				return first_step[current] if current != from_pos else Vector2i.ZERO
			if not _can_step(grid, current, next):
				continue
			first_step[next] = dir if current == from_pos else first_step[current]
			frontier.append(next)
	return Vector2i.ZERO

func _can_step(grid: GridManager, from_pos: Vector2i, to_pos: Vector2i) -> bool:
	return grid.is_enemy_walkable(to_pos) and grid.get_tile(to_pos) != Constants.TileType.WATER and not grid.edge_blocked(from_pos, to_pos)

func choose_wall_follow_direction(grid: GridManager, from_pos: Vector2i, facing: Vector2i) -> Vector2i:
	"""Away from any wall: head for the nearest one. Against a wall: keep it on the right-hand side (turn right if open,
	then straight, left, back). ZERO in a dead end with no move."""
	if not grid or facing == Vector2i.ZERO:
		return Vector2i.ZERO
	if not is_touching_wall(grid, from_pos):
		var toward := nearest_wall_direction(grid, from_pos)
		if toward != Vector2i.ZERO and _can_step(grid, from_pos, from_pos + toward) and not is_cell_taken_by_other_enemy(from_pos + toward):
			return toward
	var candidates := [rotate_clockwise(facing), facing, rotate_counterclockwise(facing), -facing]
	for candidate in candidates:
		var destination: Vector2i = from_pos + candidate
		if _can_step(grid, from_pos, destination):
			return candidate
	return Vector2i.ZERO

func rotate_clockwise(direction: Vector2i) -> Vector2i:
	return Vector2i(-direction.y, direction.x)

func rotate_counterclockwise(direction: Vector2i) -> Vector2i:
	return Vector2i(direction.y, -direction.x)

func direction_to_enum(direction: Vector2i) -> int:
	if direction == Vector2i.RIGHT:
		return Constants.Direction.RIGHT
	if direction == Vector2i.DOWN:
		return Constants.Direction.DOWN
	if direction == Vector2i.LEFT:
		return Constants.Direction.LEFT
	return Constants.Direction.UP
