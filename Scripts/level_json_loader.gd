extends RefCounted
class_name LevelJsonLoader

## Loads and validates level JSON into LevelData.

const TILE_CODES = {".": Constants.TileType.GROUND, "#": Constants.TileType.WALL, "~": Constants.TileType.WATER, "i": Constants.TileType.ICE, "b": Constants.TileType.STONE_BLOCK, "o": Constants.TileType.HOLE, "v": Constants.TileType.PLAYER_ONLY}
const BONUS_KINDS = ["ambrosia", "gorgon_orb"]
const MIRROR_ORIENTATIONS = ["slash", "backslash"]
const DIRECTIONS = {"right": Vector2i.RIGHT, "down": Vector2i.DOWN, "left": Vector2i.LEFT, "up": Vector2i.UP}
const MAX_FILE_BYTES := 262144   # real levels are ~3 KB; level files can come from outside the game
const MAX_NAME_LENGTH := 100
const MAX_TIME_LIMIT := 3600
const MIN_SPAWN_INTERVAL := 0.5  # a spawner at 0 s would create an enemy every frame
const MAX_BOSS_HEALTH := 99

func load_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "Level JSON not found: %s" % path}
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Could not open level JSON: %s" % path}
	if file.get_length() > MAX_FILE_BYTES:
		return {"ok": false, "error": "Level JSON is too large (max %d bytes): %s" % [MAX_FILE_BYTES, path]}
	return parse_text(file.get_as_text())

func parse_text(text: String) -> Dictionary:
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Root JSON value must be an object"}
	var validation_error = validate_document(parsed)
	if not validation_error.is_empty():
		return {"ok": false, "error": validation_error}
	return {"ok": true, "data": document_to_level(parsed), "error": ""}

func validate_document(doc: Dictionary) -> String:
	for key in ["world", "level", "name", "grid", "player_start"]:
		if not doc.has(key):
			return "Missing required property: %s" % key
	if not is_integer_number(doc["world"]) or int(doc["world"]) < 1:
		return "world must be a positive integer"
	if not is_integer_number(doc["level"]) or int(doc["level"]) < 1:
		return "level must be a positive integer"
	if typeof(doc["name"]) != TYPE_STRING:
		return "name must be a string"
	var size_error := validate_size(doc)
	if not size_error.is_empty():
		return size_error
	var cols := level_cols(doc)
	var rows := level_rows(doc)
	if typeof(doc["grid"]) != TYPE_ARRAY or doc["grid"].size() != rows:
		return "grid must contain exactly %d rows" % rows
	for y in range(rows):
		var row = doc["grid"][y]
		if typeof(row) != TYPE_STRING or row.length() != cols:
			return "grid row %d must be a %d-character string" % [y, cols]
		for x in range(row.length()):
			if not TILE_CODES.has(row.substr(x, 1)):
				return "Unknown tile code '%s' at (%d,%d)" % [row.substr(x, 1), x, y]
	var position_error = validate_position(doc["player_start"], "player_start", doc)
	if not position_error.is_empty():
		return position_error
	for key in ["soul_urns", "enemies", "spawners", "springs", "rotators", "warps", "slippery_tiles", "one_way_gates", "conveyors", "bonus_items", "push_blocks", "mirrors", "switches", "doors", "hammers"]:
		if doc.has(key) and typeof(doc[key]) != TYPE_ARRAY:
			return "%s must be an array" % key
	var type_error := validate_value_types(doc)
	if not type_error.is_empty():
		return type_error
	var mechanics_error := validate_mechanics(doc)
	if not mechanics_error.is_empty():
		return mechanics_error
	return validate_entity_positions(doc)

func validate_size(doc: Dictionary) -> String:
	"""'cols' and 'rows' are optional (default 16x15, the size of one screen). A bigger level scrolls."""
	for key in ["cols", "rows"]:
		if not doc.has(key):
			continue
		var limit: int = Constants.MAX_LEVEL_COLS if key == "cols" else Constants.MAX_LEVEL_ROWS
		if not is_integer_number(doc[key]) or int(doc[key]) < 3 or int(doc[key]) > limit:
			return "%s must be an integer between 3 and %d" % [key, limit]
	return ""

static func level_cols(doc: Dictionary) -> int:
	return int(doc.get("cols", Constants.GRID_COLS))

static func level_rows(doc: Dictionary) -> int:
	return int(doc.get("rows", Constants.GRID_ROWS))

func validate_value_types(doc: Dictionary) -> String:
	"""Scalar fields must have the right type and range: a wrong type used to crash the loader at runtime."""
	if str(doc["name"]).length() > MAX_NAME_LENGTH:
		return "name must be at most %d characters" % MAX_NAME_LENGTH
	if doc.has("time_limit") and not _is_finite_number(doc["time_limit"]):
		return "time_limit must be a number"
	for key in ["enemies", "spawners"]:
		for entry in doc.get(key, []):
			if typeof(entry) != TYPE_DICTIONARY:
				continue  # reported with its position by validate_entity_positions
			if entry.has("type") and typeof(entry["type"]) != TYPE_STRING:
				return "%s type must be a string" % key
			if entry.has("pattern"):
				if typeof(entry["pattern"]) != TYPE_ARRAY:
					return "%s pattern must be an array of directions" % key
				for step in entry["pattern"]:
					if typeof(step) != TYPE_STRING:
						return "%s pattern entries must be direction names" % key
			if entry.has("interval") and (not _is_finite_number(entry["interval"]) or float(entry["interval"]) <= 0.0):
				return "%s interval must be a positive number" % key
	for rotator in doc.get("rotators", []):
		if typeof(rotator) == TYPE_DICTIONARY and rotator.has("quarter_turns") and not is_integer_number(rotator["quarter_turns"]):
			return "rotators quarter_turns must be an integer"
	for key in ["switches", "doors"]:
		for entry in doc.get(key, []):
			if typeof(entry) == TYPE_DICTIONARY and typeof(entry.get("id", "")) != TYPE_STRING:
				return "%s id must be a string" % key
	for warp in doc.get("warps", []):
		if typeof(warp) == TYPE_DICTIONARY and typeof(warp.get("pair_id", "")) != TYPE_STRING:
			return "warp pair_id must be a string"
	var boss = doc.get("boss", null)
	if typeof(boss) == TYPE_DICTIONARY:
		for key in ["type", "name", "minion_type"]:
			if boss.has(key) and typeof(boss[key]) != TYPE_STRING:
				return "boss.%s must be a string" % key
		if boss.has("spawn_interval") and (not _is_finite_number(boss["spawn_interval"]) or float(boss["spawn_interval"]) <= 0.0):
			return "boss.spawn_interval must be a positive number"
		if is_integer_number(boss.get("health", 0)) and int(boss.get("health", 0)) > MAX_BOSS_HEALTH:
			return "boss.health must be at most %d" % MAX_BOSS_HEALTH
	return ""

func _is_finite_number(value) -> bool:
	return (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT) and is_finite(float(value))

func validate_mechanics(doc: Dictionary) -> String:
	"""Mirrors, switches and doors: positions, orientation/direction. Pairing switches with doors is only
	reported as a warning by LevelChecker, so a level can be saved while it is still being built."""
	for mirror in doc.get("mirrors", []):
		if typeof(mirror) != TYPE_DICTIONARY:
			return "mirrors entries must be objects"
		var err = validate_position(mirror.get("pos"), "mirrors.pos", doc)
		if not err.is_empty():
			return err
		if not MIRROR_ORIENTATIONS.has(str(mirror.get("orientation", ""))):
			return "mirror orientation must be slash or backslash"
	for entry in doc.get("switches", []):
		if typeof(entry) != TYPE_DICTIONARY:
			return "switches entries must be objects"
		var err = validate_position(entry.get("pos"), "switches.pos", doc)
		if not err.is_empty():
			return err
		if str(entry.get("id", "")).is_empty():
			return "switch id cannot be empty"
	for entry in doc.get("doors", []):
		if typeof(entry) != TYPE_DICTIONARY:
			return "doors entries must be objects"
		var err = validate_position(entry.get("pos"), "doors.pos", doc)
		if not err.is_empty():
			return err
		if not DIRECTIONS.has(str(entry.get("direction", "")).to_lower()):
			return "doors direction must be up, down, left, or right"
		var other = vector_from_array(entry["pos"]) + DIRECTIONS[str(entry["direction"]).to_lower()]
		if other.x < 0 or other.x >= level_cols(doc) or other.y < 0 or other.y >= level_rows(doc):
			return "a door must sit between two cells of the grid"
		if str(entry.get("id", "")).is_empty():
			return "door id cannot be empty"
	for entry in doc.get("hammers", []):
		if typeof(entry) != TYPE_DICTIONARY:
			return "hammers entries must be objects"
		var err = validate_position(entry.get("pos"), "hammers.pos", doc)
		if not err.is_empty():
			return err
		if not DIRECTIONS.has(str(entry.get("direction", "")).to_lower()):
			return "hammers direction must be up, down, left, or right"
		# The head sweeps the 3x3 area around the pivot, so the pivot cannot sit on the outer ring of the grid.
		var pivot = vector_from_array(entry["pos"])
		if pivot.x < 1 or pivot.x > level_cols(doc) - 2 or pivot.y < 1 or pivot.y > level_rows(doc) - 2:
			return "a hammer pivot must be at least one cell away from the grid border"
	return ""

func validate_entity_positions(doc: Dictionary) -> String:
	for key in ["soul_urns", "slippery_tiles", "push_blocks"]:
		for entry in doc.get(key, []):
			var pos = entry.get("pos") if typeof(entry) == TYPE_DICTIONARY else entry
			var err = validate_position(pos, "%s entry" % key, doc)
			if not err.is_empty():
				return err
	for key in ["enemies", "spawners", "springs", "rotators", "warps", "one_way_gates", "conveyors", "bonus_items"]:
		for entry in doc.get(key, []):
			if typeof(entry) != TYPE_DICTIONARY:
				return "%s entries must be objects" % key
			var err = validate_position(entry.get("pos"), "%s.pos" % key, doc)
			if not err.is_empty():
				return err
			if key in ["springs", "one_way_gates", "conveyors"] and not DIRECTIONS.has(str(entry.get("direction", "")).to_lower()):
				return "%s direction must be up, down, left, or right" % key
			if key == "bonus_items" and not BONUS_KINDS.has(str(entry.get("kind", "ambrosia"))):
				return "bonus_items kind must be one of: %s" % ", ".join(PackedStringArray(BONUS_KINDS))
	if doc.has("warps"):
		var pair_counts: Dictionary = {}
		for warp in doc["warps"]:
			var pair_id = str(warp.get("pair_id", ""))
			if pair_id.is_empty():
				return "warp pair_id cannot be empty"
			pair_counts[pair_id] = int(pair_counts.get(pair_id, 0)) + 1
		for pair_id in pair_counts:
			if pair_counts[pair_id] != 2:
				return "warp pair '%s' must contain exactly two endpoints" % pair_id
	if doc.has("boss"):
		if typeof(doc["boss"]) != TYPE_DICTIONARY:
			return "boss must be an object"
		var boss: Dictionary = doc["boss"]
		if not is_integer_number(boss.get("health", 0)) or int(boss.get("health", 0)) <= 0:
			return "boss.health must be a positive integer"
		if boss.has("pos"):
			var boss_pos_error = validate_position(boss["pos"], "boss.pos", doc)
			if not boss_pos_error.is_empty():
				return boss_pos_error
		if boss.has("arena_pos") or boss.has("arena_size"):
			if not boss.has("arena_pos") or not boss.has("arena_size"):
				return "boss arena_pos and arena_size must both be provided"
			var arena_pos_error = validate_position(boss["arena_pos"], "boss.arena_pos", doc)
			if not arena_pos_error.is_empty():
				return arena_pos_error
			if typeof(boss["arena_size"]) != TYPE_ARRAY or boss["arena_size"].size() != 2:
				return "boss.arena_size must be [width,height]"
			var arena_size: Array = boss["arena_size"]
			if not is_integer_number(arena_size[0]) or not is_integer_number(arena_size[1]) or arena_size[0] < 3 or arena_size[1] < 3:
				return "boss.arena_size dimensions must be integers >= 3"
			if boss["arena_pos"][0] + arena_size[0] > level_cols(doc) or boss["arena_pos"][1] + arena_size[1] > level_rows(doc):
				return "boss arena extends outside grid"
	return ""

func is_integer_number(value) -> bool:
	return typeof(value) == TYPE_INT or (typeof(value) == TYPE_FLOAT and is_equal_approx(float(value), roundf(float(value))))

func validate_position(value, label: String, doc: Dictionary = {}) -> String:
	if typeof(value) != TYPE_ARRAY or value.size() != 2:
		return "%s must be [x,y]" % label
	if not is_integer_number(value[0]) or not is_integer_number(value[1]):
		return "%s coordinates must be integers" % label
	if value[0] < 0 or value[0] >= level_cols(doc) or value[1] < 0 or value[1] >= level_rows(doc):
		return "%s position is outside grid" % label
	return ""

func document_to_level(doc: Dictionary) -> LevelData:
	var data = LevelData.new(int(doc["world"]), int(doc["level"]))
	data.level_name = str(doc["name"])
	data.player_start = vector_from_array(doc["player_start"])
	data.time_limit = clampi(int(doc.get("time_limit", 90)), 0, MAX_TIME_LIMIT)
	data.cols = level_cols(doc)
	data.rows = level_rows(doc)
	data.grid_layout = []
	for row_text in doc["grid"]:
		var row: Array = []
		for x in range(row_text.length()):
			row.append(TILE_CODES[row_text.substr(x, 1)])
		data.grid_layout.append(row)
	for pos in doc.get("soul_urns", []):
		data.soul_urns.append(vector_from_array(pos.get("pos") if typeof(pos) == TYPE_DICTIONARY else pos))
	for enemy in doc.get("enemies", []):
		data.enemies.append({"type": str(enemy.get("type", "noggle")), "pos": vector_from_array(enemy["pos"]), "pattern": directions_from_names(enemy.get("pattern", []))})
	for spawner in doc.get("spawners", []):
		data.spawners.append({"type": str(spawner.get("type", "noggle")), "pos": vector_from_array(spawner["pos"]), "pattern": directions_from_names(spawner.get("pattern", [])), "interval": maxf(float(spawner.get("interval", 5.0)), MIN_SPAWN_INTERVAL)})
	for spring in doc.get("springs", []):
		data.springs.append({"pos": vector_from_array(spring["pos"]), "direction": direction_from_name(str(spring.get("direction", "up")))})
	for rotator in doc.get("rotators", []):
		data.rotators.append({"pos": vector_from_array(rotator["pos"]), "quarter_turns": 1 if int(rotator.get("quarter_turns", 1)) >= 0 else -1})  # engine only reads the sign
	for warp in doc.get("warps", []):
		data.warps.append({"pos": vector_from_array(warp["pos"]), "pair_id": str(warp.get("pair_id", ""))})
	for pos in doc.get("slippery_tiles", []):
		data.slippery_tiles.append(vector_from_array(pos.get("pos") if typeof(pos) == TYPE_DICTIONARY else pos))
	for gate in doc.get("one_way_gates", []):
		data.one_way_gates.append({"pos": vector_from_array(gate["pos"]), "direction": direction_from_name(str(gate.get("direction", "right")))})
	for conveyor in doc.get("conveyors", []):
		data.conveyors.append({"pos": vector_from_array(conveyor["pos"]), "direction": direction_from_name(str(conveyor.get("direction", "right")))})
	for bonus in doc.get("bonus_items", []):
		data.bonus_items.append({"pos": vector_from_array(bonus["pos"]), "kind": str(bonus.get("kind", "ambrosia"))})
	for block in doc.get("push_blocks", []):
		data.push_blocks.append(vector_from_array(block.get("pos") if typeof(block) == TYPE_DICTIONARY else block))
	for mirror in doc.get("mirrors", []):
		data.mirrors.append({"pos": vector_from_array(mirror["pos"]), "orientation": str(mirror.get("orientation", "slash"))})
	for entry in doc.get("switches", []):
		data.switches.append({"pos": vector_from_array(entry["pos"]), "id": str(entry["id"])})
	for entry in doc.get("doors", []):
		data.doors.append({"pos": vector_from_array(entry["pos"]), "direction": direction_from_name(str(entry["direction"])), "id": str(entry["id"])})
	for entry in doc.get("hammers", []):
		data.hammers.append({"pos": vector_from_array(entry["pos"]), "direction": direction_from_name(str(entry["direction"]))})
	if typeof(doc.get("boss", null)) == TYPE_DICTIONARY:
		var boss_data: Dictionary = doc["boss"]
		data.is_boss_level = true
		data.boss_type = str(boss_data.get("type", "generic"))
		data.boss_name = str(boss_data.get("name", "Guardian"))
		data.boss_health = int(boss_data.get("health", 1))
		data.boss_position = vector_from_array(boss_data.get("pos", [8, 7]))
		data.boss_arena = Rect2i(vector_from_array(boss_data.get("arena_pos", [4, 3])), vector_from_array(boss_data.get("arena_size", [9, 9])))
		data.boss_minion_type = str(boss_data.get("minion_type", "noggle"))
		data.boss_spawn_interval = maxf(float(boss_data.get("spawn_interval", 4.0)), MIN_SPAWN_INTERVAL)
	return data

func vector_from_array(value: Array) -> Vector2i:
	return Vector2i(int(value[0]), int(value[1]))

func direction_from_name(name: String) -> Vector2i:
	return DIRECTIONS.get(name.to_lower(), Vector2i.ZERO)

func directions_from_names(values: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for value in values:
		result.append(direction_from_name(str(value)))
	return result

