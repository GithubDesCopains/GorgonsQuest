extends RefCounted
class_name LevelSolver

## Proves that a level can be finished, using the REAL rules: a real GridManager and the real Player slide code
## (springs, rotators, warps, conveyors, one-way gates, hammers, mirrors, doors).
##  - closure: levels without push blocks, mirrors, hammers or doors. Statues build bridges, so the set of bridged
##    water cells only grows; it is grown until nothing changes.
##  - exact:   every other level. Breadth-first search over the whole puzzle state; it also gives the shortest solution.
## Relaxations on purpose: living enemies are harmless, and a statue can be made on any cell a walking enemy could
## reach when the hero's gaze (bent by mirrors) covers it. "solvable" means a solution was constructed, so the level can
## be finished if the enemies cooperate; "unsolved" means none was found within the limits, which is not a proof.

var COLS := Constants.GRID_COLS   # width of the level being solved: a cell is coded as y * COLS + x
const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const DIR_NAMES := ["R", "D", "L", "U"]
const WALKING_ENEMIES := ["noggle", "wall_hugger", "jumper", "hades_shadow"]
const MAX_CHAIN := 60   # forced steps (ice, belts, springs) in a row
const MAX_RAY := 80

var max_nodes := 60000
var max_summons := 1    # statues the exact search may conjure

var gm: GridManager
var player: Node
var level: LevelData
var base_grid: Array = []
var urn_cells: Array[Vector2i] = []
var switch_cells: Dictionary = {}   # cell -> id
var mirror_pos: Array[Vector2i] = []
var hammer_pivots: Array[Vector2i] = []
var origin_cells: Array[Vector2i] = []   # holes walking enemies come out of
var nodes_used := 0
var _applied_id := -1
var _uid_counter := 0
var _region_cache: Dictionary = {}

static func solve_document(doc: Dictionary, options: Dictionary = {}) -> Dictionary:
	var parsed: Dictionary = LevelJsonLoader.new().parse_text(JSON.stringify(doc))
	if not parsed.get("ok", false):
		return {"status": "invalid", "error": parsed.get("error", "")}
	return solve_data(parsed["data"], options)

static func solve_data(data: LevelData, options: Dictionary = {}) -> Dictionary:
	var solver := LevelSolver.new()
	for key in options:
		solver.set(key, options[key])
	var result: Dictionary = solver.solve(data)
	solver.dispose()
	return result

func dispose() -> void:
	if is_instance_valid(player):
		if is_instance_valid(player.dummy_statue):
			player.dummy_statue.free()
		player.free()
	if is_instance_valid(gm):
		gm.free()

func solve(data: LevelData) -> Dictionary:
	_build(data)
	if data.is_boss_level:
		return {"status": "skipped", "reason": "boss level"}
	if urn_cells.is_empty():
		return {"status": "solvable", "mode": "trivial", "actions": 0}
	var simple: bool = data.push_blocks.is_empty() and data.mirrors.is_empty() and data.hammers.is_empty() and data.doors.is_empty()
	return _solve_closure() if simple else _solve_exact()

# --- level -> real grid -----------------------------------------------------------------------

func _c(cell: Vector2i) -> int:
	return cell.y * COLS + cell.x

func _v(code: int) -> Vector2i:
	return Vector2i(code % COLS, code / COLS)

func _build(data: LevelData) -> void:
	level = data
	gm = GridManager.new()
	gm.resize(data.cols, data.rows)
	COLS = data.cols
	# The real Player slide code asks the scene tree where statues are; here the search state answers instead.
	var probe := GDScript.new()
	probe.source_code = "extends Player\nvar statue_cells: Dictionary = {}\nvar dummy_statue: Enemy\nfunc get_statue_at(grid_pos: Vector2i) -> Enemy:\n\treturn dummy_statue if statue_cells.has(grid_pos) else null\n"
	probe.reload()
	player = probe.new()
	player.dummy_statue = Enemy.new()
	player.grid_manager = gm
	for y in range(data.grid_layout.size()):
		for x in range(data.grid_layout[y].size()):
			gm.set_tile(Vector2i(x, y), data.grid_layout[y][x])
	for entry in data.springs:
		gm.set_tile(entry["pos"], Constants.TileType.SPRING)
		gm.set_spring_direction(entry["pos"], entry["direction"])
	for entry in data.conveyors:
		if gm.get_tile(entry["pos"]) == Constants.TileType.GROUND and gm.set_conveyor_direction(entry["pos"], entry["direction"]):
			gm.set_tile(entry["pos"], Constants.TileType.CONVEYOR)
	for entry in data.one_way_gates:
		if gm.get_tile(entry["pos"]) == Constants.TileType.GROUND and gm.set_one_way_direction(entry["pos"], entry["direction"]):
			gm.set_tile(entry["pos"], Constants.TileType.ONE_WAY)
	for pos in data.slippery_tiles:
		if gm.get_tile(pos) == Constants.TileType.GROUND:
			gm.set_tile(pos, Constants.TileType.SLIPPERY)
	for entry in data.warps:
		var tile := gm.get_tile(entry["pos"])
		if (tile == Constants.TileType.GROUND or tile == Constants.TileType.ICE) and gm.register_warp_endpoint(entry["pair_id"], entry["pos"]):
			gm.set_tile(entry["pos"], Constants.TileType.WARP)
	for entry in data.rotators:
		if gm.is_walkable(entry["pos"]):
			gm.set_tile(entry["pos"], Constants.TileType.ROTATOR)
			gm.set_rotator_turn(entry["pos"], entry["quarter_turns"])
	_build_objects(data)

func _build_objects(data: LevelData) -> void:
	for entry in data.spawners + data.enemies:   # the game turns every authored enemy into a spawner hole too
		gm.set_spawner(entry["pos"])
		if WALKING_ENEMIES.has(str(entry["type"])):
			origin_cells.append(entry["pos"])
	for entry in data.mirrors:
		gm.set_mirror(entry["pos"], entry["orientation"])
		mirror_pos.append(entry["pos"])
	for entry in data.switches:
		gm.set_switch(entry["pos"], entry["id"])
		switch_cells[entry["pos"]] = entry["id"]
	for entry in data.doors:
		gm.add_door(entry["pos"], entry["direction"], entry["id"])
	for entry in data.hammers:
		gm.set_hammer(entry["pos"], entry["direction"])
		hammer_pivots.append(entry["pos"])
	for pos in data.soul_urns:
		urn_cells.append(pos)
	base_grid = gm.grid_data.duplicate(true)
	_applied_bridges = []

# --- search state -----------------------------------------------------------------------------
# state: {hero: Vector2i, urns: int mask, blocks: sorted codes, bridges: sorted codes, mirrors: [0/1], hammers: [dir index],
#         summons: int, statues: sorted codes}. Everything the rules depend on is in here and nothing else.

func _initial_state() -> Dictionary:
	var blocks: Array = []
	for pos in level.push_blocks:
		blocks.append(_c(pos))
	blocks.sort()
	var mirrors: Array = []
	for pos in mirror_pos:
		mirrors.append(0 if gm.get_mirror(pos) == GridManager.MIRROR_SLASH else 1)
	var hammers: Array = []
	for pivot in hammer_pivots:
		hammers.append(DIRS.find(gm.get_hammer_dir(pivot)))
	return {"hero": level.player_start, "urns": _collect(level.player_start, 0), "blocks": blocks, "bridges": [], "mirrors": mirrors, "hammers": hammers, "summons": 0, "statues": []}

func _collect(cell: Vector2i, mask: int) -> int:
	var index := urn_cells.find(cell)
	return mask | (1 << index) if index >= 0 else mask

func _key(st: Dictionary) -> String:
	return "%d,%d|%d|%s|%s|%s|%s|%s" % [st["hero"].x, st["hero"].y, st["urns"], st["blocks"], st["bridges"], st["mirrors"], st["hammers"], st["statues"]]

var _applied_bridges: Array = []

func _apply(st: Dictionary) -> void:
	"""Load a state into the shared grid so the real rules can be asked about it. Only the bridge cells differ from the
	base grid, so only those are rewritten (copying the whole grid for every state was the main cost of the search)."""
	for code in _applied_bridges:
		var cell := _v(code)
		gm.grid_data[cell.y][cell.x] = base_grid[cell.y][cell.x]
	_applied_bridges = (st["bridges"] as Array).duplicate()
	for code in st["bridges"]:
		gm.set_tile(_v(code), Constants.TileType.ICE)
	gm.push_block_cells.clear()
	for code in st["blocks"]:
		gm.push_block_cells[_v(code)] = true
	for i in range(mirror_pos.size()):
		gm.mirror_cells[mirror_pos[i]] = GridManager.MIRROR_SLASH if st["mirrors"][i] == 0 else GridManager.MIRROR_BACKSLASH
	gm.hammer_swing_cells.clear()
	for i in range(hammer_pivots.size()):
		gm.hammer_dirs[hammer_pivots[i]] = DIRS[st["hammers"][i]]
	player.statue_cells.clear()
	for code in st["statues"]:
		player.statue_cells[_v(code)] = true
	var held: Dictionary = {}
	for cell in switch_cells:
		var id: String = switch_cells[cell]
		held[id] = held.get(id, true) and (gm.push_block_cells.has(cell) or st["statues"].has(_c(cell)))
	for id in gm.door_ids():
		gm.set_door_open(id, held.get(id, false))
	player.current_grid_pos = st["hero"]

func _statue_at(st: Dictionary, cell: Vector2i) -> bool:
	return st["statues"].has(_c(cell))

# --- how the hero moves (mirrors Player.try_move / try_forced_slide_step / launch_from_spring) -

func _can_stand(st: Dictionary, cell: Vector2i) -> bool:
	return gm.is_walkable(cell) and not _statue_at(st, cell)

func _forced_direction(cell: Vector2i, moved: Vector2i) -> Vector2i:
	var belt := gm.get_conveyor_direction(cell)
	if belt != Vector2i.ZERO:
		return belt
	if gm.get_tile(cell) == Constants.TileType.SLIPPERY:
		return moved
	return Vector2i.ZERO

func _walk(st: Dictionary, from: Vector2i, dir: Vector2i, urns: int) -> Dictionary:
	"""Walk one step the way Player does, then keep going while ice or a belt forces the move.
	Returns {cell, urns} or {} when the first step is refused."""
	var cell := from
	var step := dir
	var collected := urns
	for i in range(MAX_CHAIN):
		var next := cell + step
		if not gm.is_valid_grid_pos(next) or gm.edge_blocked(cell, next) or not gm.can_enter_one_way(next, step) or not _can_stand(st, next):
			return {} if i == 0 else {"cell": cell, "urns": collected}
		var belt := gm.get_conveyor_direction(cell)
		if belt != Vector2i.ZERO and step != belt:
			return {} if i == 0 else {"cell": cell, "urns": collected}
		cell = next
		collected = _collect(cell, collected)
		if gm.get_tile(cell) == Constants.TileType.WARP:
			var exit := gm.get_warp_destination(cell)
			if exit == Vector2i(-1, -1) or not _can_stand(st, exit) or exit == cell:
				return {"cell": cell, "urns": collected}
			cell = exit
			collected = _collect(cell, collected)
		if gm.get_tile(cell) == Constants.TileType.SPRING:
			var launch := gm.get_spring_direction(cell)
			var landing := cell + launch
			if launch != Vector2i.ZERO and gm.is_walkable(landing) and not gm.edge_blocked(cell, landing) and not _statue_at(st, landing):
				step = launch
				continue
			return {"cell": cell, "urns": collected}
		var forced := _forced_direction(cell, step)
		if forced == Vector2i.ZERO:
			return {"cell": cell, "urns": collected}
		step = forced
	return {"cell": cell, "urns": collected}

# --- hero actions -----------------------------------------------------------------------------
# Each action yields a successor state (a Dictionary copy) or nothing. Pushing and gazing are expressed with the same
# Player code the game runs.

func _copy(st: Dictionary) -> Dictionary:
	var out := st.duplicate()
	for key in ["blocks", "bridges", "mirrors", "hammers", "statues"]:
		out[key] = (st[key] as Array).duplicate()
	return out

func _sorted_add(list: Array, code: int) -> void:
	if not list.has(code):
		list.append(code)
		list.sort()

func successors(st: Dictionary) -> Array:
	"""All states reachable with one hero action. Each entry: {state, label}."""
	_apply(st)
	var out: Array = []
	for d in range(4):
		var dir := DIRS[d]
		var ahead: Vector2i = st["hero"] + dir
		if gm.has_push_block(ahead):
			var pushed := _push_block(st, ahead, dir)
			if not pushed.is_empty():
				out.append({"state": pushed, "label": "push " + DIR_NAMES[d]})
		elif gm.has_hammer(ahead):
			var turned := _push_hammer(st, ahead, dir)
			if not turned.is_empty():
				out.append({"state": turned, "label": "hammer " + DIR_NAMES[d]})
		elif _statue_at(st, ahead):
			var shoved := _push_statue(st, ahead, dir)
			if not shoved.is_empty():
				out.append({"state": shoved, "label": "shove " + DIR_NAMES[d]})
		else:
			var walked := _walk(st, st["hero"], dir, st["urns"])
			if not walked.is_empty() and walked["cell"] != st["hero"]:
				var moved := _copy(st)
				moved["hero"] = walked["cell"]
				moved["urns"] = walked["urns"]
				out.append({"state": moved, "label": "walk " + DIR_NAMES[d]})
		var rotated := _turn_mirror(st, ahead)
		if not rotated.is_empty() and gm.has_mirror(ahead):
			out.append({"state": rotated, "label": "mirror " + DIR_NAMES[d]})
	return out

func _slide(st: Dictionary, from: Vector2i, dir: Vector2i) -> Dictionary:
	"""Run the real slide code. Returns {final, hammers: [...]} with the hammers it struck; {} if nothing moved."""
	var before: Dictionary = gm.hammer_dirs.duplicate()
	var final: Vector2i = player.calculate_slide_path_on_ground(from, dir)
	var hammers: Array = []
	for i in range(hammer_pivots.size()):
		hammers.append(DIRS.find(gm.hammer_dirs[hammer_pivots[i]]))
	gm.hammer_dirs = before
	gm.hammer_swing_cells.clear()
	if final == from:
		return {}
	return {"final": final, "hammers": hammers}

func _land(st: Dictionary, out: Dictionary, final: Vector2i, from: Vector2i, code_list: String, hammers: Array) -> Dictionary:
	"""Put a slid object on its final cell: a bridge if that is water, otherwise a resting object."""
	var codes: Array = out[code_list]
	codes.erase(_c(from))
	if gm.get_tile(final) == Constants.TileType.WATER:
		_sorted_add(out["bridges"], _c(final))
	else:
		_sorted_add(codes, _c(final))
	out["hammers"] = hammers
	return out

func _push_block(st: Dictionary, block: Vector2i, dir: Vector2i) -> Dictionary:
	if not gm.can_enter_one_way(block + dir, dir):
		return {}
	var slid := _slide(st, block, dir)
	if slid.is_empty():
		return {}
	var out := _copy(st)
	out["hero"] = block
	out["urns"] = _collect(block, st["urns"])
	return _land(st, out, slid["final"], block, "blocks", slid["hammers"])

func _push_statue(st: Dictionary, statue: Vector2i, dir: Vector2i) -> Dictionary:
	if not gm.can_enter_one_way(statue + dir, dir):
		return {}
	var slid := _slide(st, statue, dir)
	if slid.is_empty():
		return {}
	var out := _copy(st)
	out["hero"] = statue
	out["urns"] = _collect(statue, st["urns"])
	return _land(st, out, slid["final"], statue, "statues", slid["hammers"])

func _push_hammer(st: Dictionary, head: Vector2i, dir: Vector2i) -> Dictionary:
	var pivot := gm.hammer_pivot_for_head(head)
	if pivot == Vector2i(-1, -1):
		return {}
	var head_dir := gm.get_hammer_dir(pivot)
	if head_dir.x * dir.x + head_dir.y * dir.y != 0:
		return {}
	var turns := 1 if GridManager.rotate_cw(head_dir) == dir else -1
	if not gm.can_hammer_turn(pivot, turns):
		return {}
	for swept in gm.hammer_sweep_cells(pivot, head_dir, turns):
		if swept == st["hero"] or _statue_at(st, swept):
			return {}
	var out := _copy(st)
	out["hammers"][hammer_pivots.find(pivot)] = DIRS.find(dir)
	return out

func _turn_mirror(st: Dictionary, cell: Vector2i) -> Dictionary:
	var index := mirror_pos.find(cell)
	if index < 0 or gm.edge_blocked(st["hero"], cell):
		return {}
	var out := _copy(st)
	out["mirrors"][index] = 1 - st["mirrors"][index]
	return out

# --- the gaze and the statues it makes ---------------------------------------------------------

func gaze_cells(st: Dictionary, from: Vector2i, dir: Vector2i) -> Array[Vector2i]:
	"""Cells the petrifying beam crosses from the hero, bent by mirrors, stopped by walls, doors and holes. Needs _apply(st)."""
	var cells: Array[Vector2i] = []
	var cell := from
	var heading := dir
	var bounces := 0
	for i in range(MAX_RAY):
		var next := cell + heading
		if not gm.is_valid_grid_pos(next) or gm.edge_blocked(cell, next):
			break
		var tile := gm.get_tile(next)
		if tile == Constants.TileType.WALL or tile == Constants.TileType.STONE_BLOCK or gm.has_spawner(next) or gm.has_hammer(next):
			break
		if gm.has_mirror(next):
			bounces += 1
			if bounces > 8:
				break
			heading = GridManager.reflect(heading, gm.get_mirror(next))
			cell = next
			continue
		cells.append(next)
		cell = next
	return cells

var _zone_cache: Dictionary = {}

func _walkers_can_reach(st: Dictionary, target: Vector2i) -> bool:
	"""Could a walking enemy come to stand on target? The set of such cells depends only on the world (not on where the
	hero is), so it is computed once per configuration."""
	var key := "%s|%s|%s|%s|%s" % [st["blocks"], st["bridges"], st["mirrors"], st["hammers"], st["statues"]]
	if not _zone_cache.has(key):
		_zone_cache[key] = _walker_zone(st)
	return _zone_cache[key].has(target)

func _walker_zone(st: Dictionary) -> Dictionary:
	"""Flood fill from the holes walking enemies come out of, over ground they can walk on."""
	if origin_cells.is_empty():
		return {}
	var seen: Dictionary = {}
	var queue: Array[Vector2i] = []
	for origin in origin_cells:
		seen[origin] = true
		queue.append(origin)
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for dir in DIRS:
			var next := cell + dir
			if seen.has(next) or not gm.is_valid_grid_pos(next) or gm.edge_blocked(cell, next):
				continue
			if gm.is_enemy_walkable(next) and not _statue_at(st, next):
				seen[next] = true
				queue.append(next)
	return seen

func _conjure(st: Dictionary) -> Array:
	"""States where the hero gazes at an enemy standing in his line of fire. Limited by max_summons: an enemy has to be
	lured there, so each statue is paid for. The hero keeps his position; the statue stands on the gazed cell."""
	if st["summons"] >= max_summons or origin_cells.is_empty():
		return []
	var out: Array = []
	for d in range(4):
		for cell in gaze_cells(st, st["hero"], DIRS[d]):
			if _statue_at(st, cell) or gm.has_push_block(cell) or gm.get_tile(cell) == Constants.TileType.WATER or gm.get_tile(cell) == Constants.TileType.HOLE:
				continue
			if not _walkers_can_reach(st, cell):
				continue
			var made := _copy(st)
			_sorted_add(made["statues"], _c(cell))
			made["summons"] += 1
			out.append({"state": made, "label": "gaze %s at %d,%d" % [DIR_NAMES[d], cell.x, cell.y]})
	return out

# --- exact search -----------------------------------------------------------------------------

func _all_urns(st: Dictionary) -> bool:
	return st["urns"] == (1 << urn_cells.size()) - 1

func _solve_exact() -> Dictionary:
	"""Breadth-first search over 'world changes'. Walking never changes the world, so the hero's reach is flooded at once
	and only actions that change something (push, hammer, mirror, gaze) become search edges. That keeps the state count
	proportional to the number of distinct puzzle configurations, not to every cell the hero could stand on."""
	var start := _initial_state()
	var frontier: Array = [start]
	var parent: Dictionary = {_world_key(start): ["", "", start]}
	var head := 0
	nodes_used = 0
	while head < frontier.size():
		var st: Dictionary = frontier[head]
		head += 1
		nodes_used += 1
		if nodes_used > max_nodes:
			return {"status": "unsolved", "mode": "exact", "reason": "node limit (%d) reached" % max_nodes, "nodes": nodes_used}
		var reach := _reach(st)
		if _urns_reached(reach):
			var steps := _path(parent, _world_key(st))
			return {"status": "solvable", "mode": "exact", "actions": steps.size(), "solution": steps, "nodes": nodes_used}
		_apply(st)   # the same world serves every hero position in this configuration
		for hero_cell in reach:
			if not _worth_checking(st, hero_cell):
				continue
			var here := _copy(st)
			here["hero"] = hero_cell
			here["urns"] = reach[hero_cell]
			player.current_grid_pos = hero_cell
			for option in _changes(here):
				var key := _world_key(option["state"])
				if not parent.has(key):
					parent[key] = [_world_key(st), option["label"], option["state"]]
					frontier.append(option["state"])
	return {"status": "unsolved", "mode": "exact", "reason": "all %d reachable configurations explored" % nodes_used, "nodes": nodes_used}

func _worth_checking(st: Dictionary, cell: Vector2i) -> bool:
	"""A hero cell can only start a world-changing action if something pushable sits next to it, or if a gaze is possible
	(an enemy can be made into a statue from anywhere in a straight line, so with walkers around every cell counts)."""
	if st["summons"] < max_summons and not origin_cells.is_empty():
		return true
	for dir in DIRS:
		var ahead := cell + dir
		if gm.has_push_block(ahead) or gm.has_hammer(ahead) or _statue_at(st, ahead) or gm.has_mirror(ahead):
			return true
	return false

func _changes(st: Dictionary) -> Array:
	"""Actions that change the world, from the hero's current cell (walking is excluded: it is folded into _reach).
	Only cells next to something pushable or turnable are worth looking at."""
	var out: Array = []
	for d in range(4):
		var dir := DIRS[d]
		var ahead: Vector2i = st["hero"] + dir
		var pushed := {}
		var label := ""
		if gm.has_push_block(ahead):
			pushed = _push_block(st, ahead, dir)
			label = "push " + DIR_NAMES[d]
		elif gm.has_hammer(ahead):
			pushed = _push_hammer(st, ahead, dir)
			label = "hammer " + DIR_NAMES[d]
		elif _statue_at(st, ahead):
			pushed = _push_statue(st, ahead, dir)
			label = "shove " + DIR_NAMES[d]
		elif gm.has_mirror(ahead):
			pushed = _turn_mirror(st, ahead)
			label = "mirror " + DIR_NAMES[d]
		if not pushed.is_empty():
			out.append({"state": pushed, "label": label})
	return out + _conjure(st)

func _world_key(st: Dictionary) -> String:
	"""A configuration is the world without the hero's position (the hero can walk anywhere in his reach)."""
	return "%s|%s|%s|%s|%s|%d|%d" % [st["blocks"], st["bridges"], st["mirrors"], st["hammers"], st["statues"], st["summons"], st["urns"]]

func _path(parent: Dictionary, key: String) -> Array:
	var labels: Array = []
	while parent[key][0] != "":
		labels.push_front(parent[key][1])
		key = parent[key][0]
	return labels

func _depth(parent: Dictionary, key: String) -> int:
	return _path(parent, key).size()

# --- closure (no push blocks / mirrors / hammers / doors) -------------------------------------

func _solve_closure() -> Dictionary:
	"""Statues only ever turn water into bridges, so reachability only grows. Repeat: flood the hero's reach, find every
	statue the hero could make and push into water, add those bridges, until nothing new appears."""
	var st := _initial_state()
	var bridges: Array = []
	var rounds := 0
	var reach: Dictionary = {}
	while rounds < 60:
		rounds += 1
		st["bridges"] = bridges.duplicate()
		reach = _reach(st)
		if _urns_reached(reach):
			return {"status": "solvable", "mode": "closure", "bridges": bridges.size(), "rounds": rounds}
		var added := _new_bridges(st, reach)
		if added.is_empty():
			break
		for code in added:
			_sorted_add(bridges, code)
	return {"status": "unsolved", "mode": "closure", "reason": "no further bridge can be made", "bridges": bridges.size(), "unreached": _unreached(reach)}

func _reach(st: Dictionary) -> Dictionary:
	"""Every (cell, urn mask) the hero can reach without making statues."""
	_apply(st)
	var seen: Dictionary = {}
	var start: Vector2i = st["hero"]
	seen[start] = _collect(start, 0)
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for dir in DIRS:
			var walked := _walk(st, cell, dir, seen[cell])
			if walked.is_empty():
				continue
			var landed: Vector2i = walked["cell"]
			if not seen.has(landed):
				seen[landed] = walked["urns"]
				queue.append(landed)
			else:
				seen[landed] |= walked["urns"]
	return seen

func _urns_reached(reach: Dictionary) -> bool:
	var mask := 0
	for cell in reach:
		mask |= reach[cell]
	return mask == (1 << urn_cells.size()) - 1

func _unreached(reach: Dictionary) -> Array:
	var mask := 0
	for cell in reach:
		mask |= reach[cell]
	var missing: Array = []
	for i in range(urn_cells.size()):
		if mask & (1 << i) == 0:
			missing.append("%d,%d" % [urn_cells[i].x, urn_cells[i].y])
	return missing

func _new_bridges(st: Dictionary, reach: Dictionary) -> Array:
	"""Water cells a statue could be slid into. The hero reaches a cell, gazes along a line at a place a walker can stand,
	then walks to the statue's far side and shoves it. We try every cell the hero reaches, every statue cell on his gaze
	lines, and every push direction the hero can stand behind."""
	var found: Array = []
	for hero_cell in reach:
		var probe := _copy(st)
		probe["hero"] = hero_cell
		_apply(probe)
		for d in range(4):
			for cell in gaze_cells(probe, hero_cell, DIRS[d]):
				if gm.get_tile(cell) == Constants.TileType.WATER or gm.get_tile(cell) == Constants.TileType.HOLE:
					continue
				if not _walkers_can_reach(probe, cell) or gm.has_spawner(cell):
					continue
				for push_dir in DIRS:
					var behind := cell - push_dir
					if not reach.has(behind):
						continue
					var with_statue := _copy(st)
					_sorted_add(with_statue["statues"], _c(cell))
					with_statue["hero"] = behind
					_apply(with_statue)
					if not gm.can_enter_one_way(cell + push_dir, push_dir):
						continue
					var slid := _slide(with_statue, cell, push_dir)
					if slid.is_empty():
						continue
					if gm.get_tile(slid["final"]) == Constants.TileType.WATER:
						_sorted_add(found, _c(slid["final"]))
	return found

