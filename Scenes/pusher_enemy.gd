extends Noggle
class_name PusherEnemy

## Pusher: walks like a noggle, but as soon as a petrified statue lies within PUSH_RADIUS cells it goes and pushes it.
## It is petrifiable like any enemy, but its own statue is a fixed block: the hero cannot push it (is_pushable_statue).
## Cells and distances are in grid cells (Manhattan distance, the way the hero and the enemies walk).

const PUSH_RADIUS := 4
const DIRECTIONS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var target_statue: Enemy = null   # the statue it is heading for (null while it wanders like a noggle)

func _ready():
	super._ready()
	move_speed = 140.0
	wait_time = 0.4

func is_pushable_statue() -> bool:
	return false

func is_chaseable_statue(statue: Enemy) -> bool:
	"""A statue worth going for: a real, resting statue of any other species. Its own kind never counts (fixed block)."""
	return is_instance_valid(statue) and statue != self and statue.petrified and not statue.is_squashed \
		and not statue.is_sliding and statue.is_pushable_statue()

func find_nearest_statue() -> Enemy:
	"""The closest chaseable statue within PUSH_RADIUS cells, or null. Ties go to the first one found (repeatable)."""
	if not is_instance_valid(game_manager):
		return null
	var best: Enemy = null
	var best_distance := PUSH_RADIUS + 1
	for other in game_manager.enemies:
		if not is_chaseable_statue(other):
			continue
		var gap: Vector2i = other.current_grid_pos - current_grid_pos
		var distance := absi(gap.x) + absi(gap.y)
		if distance <= PUSH_RADIUS and distance < best_distance:
			best_distance = distance
			best = other
	return best

func try_patrol_move() -> void:
	if petrified or is_squashed:
		return
	target_statue = find_nearest_statue()
	if target_statue == null:
		super.try_patrol_move()   # nothing to push: wander like a noggle
		return
	var step := choose_step_toward(current_grid_pos, target_statue.current_grid_pos)
	if step == Vector2i.ZERO:
		super.try_patrol_move()   # boxed in: wander instead of freezing
		return
	var next_pos := current_grid_pos + step
	if next_pos == target_statue.current_grid_pos:
		push_statue(target_statue, step)
		return
	var player = get_tree().get_first_node_in_group("player")
	if player and player.is_alive and next_pos == player.current_grid_pos:
		game_manager.player_hit_by_enemy()
		return
	heading = step
	target_grid_pos = next_pos
	is_moving = true

func choose_step_toward(from: Vector2i, to: Vector2i) -> Vector2i:
	"""One step along the axis with the larger gap first, then the other. A step onto the statue is allowed (that is the push)."""
	var gap := to - from
	var order: Array[Vector2i] = []
	if absi(gap.x) >= absi(gap.y):
		if gap.x != 0:
			order.append(Vector2i(signi(gap.x), 0))
		if gap.y != 0:
			order.append(Vector2i(0, signi(gap.y)))
	else:
		if gap.y != 0:
			order.append(Vector2i(0, signi(gap.y)))
		if gap.x != 0:
			order.append(Vector2i(signi(gap.x), 0))
	for step in order:
		var cell := from + step
		if cell == to or _is_open(cell):
			return step
	return Vector2i.ZERO

func push_statue(statue: Enemy, direction: Vector2i) -> void:
	"""Shove the statue one way: it slides until an obstacle, sinks into water, or squashes a living enemy it meets."""
	if not is_instance_valid(grid_manager) or not is_instance_valid(statue):
		return
	var beyond := statue.current_grid_pos + direction
	if not can_push_into(beyond, direction):
		return
	var final_pos := slide_destination(statue.current_grid_pos, direction)
	if final_pos == statue.current_grid_pos:
		return
	if grid_manager.get_tile(final_pos) == Constants.TileType.WATER:
		statue.slide_on_ground_into_water(final_pos, direction)
	else:
		statue.slide_on_ground(final_pos, direction)

func can_push_into(cell: Vector2i, direction: Vector2i) -> bool:
	return grid_manager.is_valid_grid_pos(cell) and grid_manager.can_enter_one_way(cell, direction) \
		and not grid_manager.has_mirror(cell) and not grid_manager.edge_blocked(cell - direction, cell)

func slide_destination(from: Vector2i, direction: Vector2i) -> Vector2i:
	"""Where a statue pushed from `from` ends up on plain ground: it slides until a wall, a block, an enemy or water."""
	var current := from
	var guard := 0
	while guard < grid_manager.cols + grid_manager.rows:
		guard += 1
		var next := current + direction
		if not grid_manager.is_valid_grid_pos(next) or grid_manager.has_spawner(next) or grid_manager.has_mirror(next) \
				or grid_manager.has_hammer(next) or grid_manager.has_push_block(next) or grid_manager.edge_blocked(current, next):
			break
		var tile := grid_manager.get_tile(next)
		if tile == Constants.TileType.WATER:
			return next   # it sinks there and makes a bridge
		if tile == Constants.TileType.WALL or tile == Constants.TileType.STONE_BLOCK or tile == Constants.TileType.EMPTY:
			break
		if _statue_at(next) != null:
			break
		current = next
	return current

func _statue_at(cell: Vector2i) -> Enemy:
	if not is_instance_valid(game_manager):
		return null
	for other in game_manager.enemies:
		if is_instance_valid(other) and other.petrified and not other.is_squashed and other.current_grid_pos == cell:
			return other
	return null
