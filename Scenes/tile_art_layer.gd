extends Node2D

## Pixel-art tile details drawn over the flat tile fills. Overlay only; grid/collision data unchanged.
## One art pixel is 6 screen px, so a tile is 12x12 art pixels. No antialiasing, no gradients.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const TILE := 72.0
const OFFSET_X := 384.0
const PX := 6.0
const WATER_STEPS_PER_SECOND := 3.0
const WorldTheme = preload("res://Scripts/world_theme.gd")

const INK := Color("1A1418")

const HOLE := [
	"............",
	"...IIIIII...",
	"..IWWWWWWI..",
	".IWWWWWWWWI.",
	".IWWWLLWWWI.",
	".IWWWWWWWWI.",
	".IWWWWWWWWI.",
	".IWWWWWWWWI.",
	".IWWWWWWWWI.",
	"..IWWWWWWI..",
	"...IIIIII...",
	"............",
]
const GEM := [
	"..WW..",
	".WWWW.",
	"WWWWWW",
	"WWWWWW",
	".WWWW.",
	"..WW..",
]

var theme: Dictionary = WorldTheme.for_world(1)   # colours and motifs of the current world (world_theme.gd)
var _layout: Array = []
var _phase := 0.0
var _step := 0
var _view_origin := Vector2.ZERO
var _has_water := false

func set_world(world: int) -> void:
	theme = WorldTheme.for_world(world)
	queue_redraw()

func set_layout(layout: Array) -> void:
	_layout = layout.duplicate(true)
	_has_water = false
	for row in _layout:
		if row.has(Constants.TileType.WATER) or row.has(Constants.TileType.HOLE):
			_has_water = true
			break
	queue_redraw()

func _process(delta: float) -> void:
	# Only the visible cells are drawn: redraw when the camera moves, and once per water animation step.
	var origin := get_viewport().get_canvas_transform().origin if is_inside_tree() else Vector2.ZERO
	var changed := origin != _view_origin
	_view_origin = origin
	if _has_water:
		_phase += delta
		var step := int(_phase * WATER_STEPS_PER_SECOND)
		changed = changed or step != _step
		_step = step
	if changed:
		queue_redraw()

func _visible_cells() -> Rect2i:
	"""Cells on screen (plus one around). A big level has thousands of cells; only the visible ones are drawn."""
	var view := get_viewport()
	if view == null or not is_inside_tree():
		return Rect2i(0, 0, 100000, 100000)
	var world: Rect2 = view.get_canvas_transform().affine_inverse() * view.get_visible_rect()
	var first := Vector2i(floori((world.position.x - OFFSET_X) / TILE) - 1, floori(world.position.y / TILE) - 1)
	var last := Vector2i(floori((world.end.x - OFFSET_X) / TILE) + 1, floori(world.end.y / TILE) + 1)
	return Rect2i(first, last - first + Vector2i.ONE)

func _draw() -> void:
	var shown := _visible_cells()
	for y in range(maxi(shown.position.y, 0), mini(_layout.size(), shown.end.y)):
		var row: Array = _layout[y]
		for x in range(maxi(shown.position.x, 0), mini(row.size(), shown.end.x)):
			var origin := Vector2(OFFSET_X + x * TILE, y * TILE)
			match row[x]:
				Constants.TileType.WATER:
					_draw_water(origin, x, y)
				Constants.TileType.SLIPPERY:
					_draw_ice(origin, x, y)
				Constants.TileType.WALL:
					_draw_brick(origin)
				Constants.TileType.STONE_BLOCK:
					_draw_block(origin, x, y)
				Constants.TileType.HOLE:
					_draw_hole(origin)
				Constants.TileType.PLAYER_ONLY:
					_draw_player_only(origin)
				_:
					_draw_ground(origin, x, y)
			_draw_grid(origin)

func _draw_grid(origin: Vector2) -> void:
	"""Light grid: each cell draws its top and left edge (2 px), so lines never overlap."""
	draw_rect(Rect2(origin, Vector2(TILE, 2.0)), theme["grid"])
	draw_rect(Rect2(origin + Vector2(0.0, 2.0), Vector2(2.0, TILE - 2.0)), theme["grid"])

func _rect(origin: Vector2, cx: int, cy: int, w: int, h: int, color: Color) -> void:
	"""Rect on the 12x12 art-pixel grid of the tile at origin."""
	draw_rect(Rect2(origin + Vector2(cx, cy) * PX, Vector2(w, h) * PX), color)

func _draw_ground(origin: Vector2, x: int, y: int) -> void:
	var dark: Color = theme["ground_dark"]
	var light: Color = theme["ground_light"]
	var h := posmod(x * 73 + y * 151, 997)
	match theme["ground_motif"]:
		"cracks":   # Hades: dark flagstones with a glowing crack
			_rect(origin, h % 12, (h * 5 + 3) % 12, 1, 1, dark)
			if h % 3 == 0:
				var cx := 2 + h % 7
				var cy := 2 + (h * 3) % 6
				_rect(origin, cx, cy, 1, 2, theme["accent"])
				_rect(origin, cx + 1, cy + 2, 2, 1, theme["accent"])
				_rect(origin, cx + 3, cy + 3, 1, 2, theme["accent"])
		"marble":   # Olympus: pale marble with a gold inlay line and a vein
			_rect(origin, 0, 11, 12, 1, dark)
			_rect(origin, 11, 0, 1, 12, dark)
			_rect(origin, 1, 1, 3, 1, light)
			if h % 4 == 0:
				_rect(origin, 5, 5, 2, 2, theme["accent"])
			else:
				_rect(origin, (h * 7) % 9, 3 + (h * 3) % 6, 3, 1, dark)
		"flags":    # Labyrinth: worn flagstones, a joint pattern that shifts every row
			var shift := 0 if y % 2 == 0 else 6
			_rect(origin, 0, 5, 12, 1, dark)
			_rect(origin, 0, 11, 12, 1, dark)
			_rect(origin, (shift + 3) % 12, 0, 1, 5, dark)
			_rect(origin, shift % 12, 6, 1, 5, dark)
			if h % 5 == 0:
				_rect(origin, 2 + h % 7, 2 + h % 3, 2, 1, light)
		_:          # Aegean sand: a few specks
			_rect(origin, h % 12, (h * 5 + 3) % 12, 1, 1, dark)
			_rect(origin, (h * 7 + 4) % 11, (h * 3 + 1) % 12, 2, 1, dark)

func _draw_ice(origin: Vector2, x: int, y: int) -> void:
	for i in range(3):
		_rect(origin, 2 + i, 4 - i, 1, 1, theme["ice_light"])
		_rect(origin, 7 + i, 10 - i, 1, 1, theme["ice_light"])
	var h := posmod(x * 31 + y * 17, 53)
	_rect(origin, h % 12, (h * 3) % 12, 1, 1, theme["ice_dark"])

func _draw_water(origin: Vector2, x: int, y: int) -> void:
	var light: Color = theme["water_light"]
	var dark: Color = theme["water_dark"]
	var col := posmod(x * 5 + y * 3, 6) + 1
	match theme["water_motif"]:
		"styx":   # Hades: dark green water, pale souls drifting up
			var rise := posmod(_step + x * 3 + y, 6) * 2
			_rect(origin, col, 11 - rise, 1, 1, light)
			if posmod(x + y, 3) == 0:
				_rect(origin, col + 3, posmod(14 - rise, 12), 1, 2, light)
			_rect(origin, posmod(col + 4, 9), posmod(rise + 3, 12), 2, 1, dark)
		"sky":    # Olympus: open sky, a cloud slowly crossing
			var drift := posmod(_step + x * 2 + y, 12)
			_rect(origin, drift, 2 + posmod(x * 5 + y, 5), 4, 1, light)
			_rect(origin, drift + 1, 1 + posmod(x * 5 + y, 5), 2, 1, light)
			_rect(origin, posmod(col + 5, 10), 9, 2, 1, dark)
		"pit":    # Labyrinth: a bottomless dark pit with a faint rim
			_rect(origin, 0, 0, 12, 1, dark)
			_rect(origin, 0, 0, 1, 12, dark)
			if posmod(_step + x + y, 5) == 0:
				_rect(origin, col + 2, 6, 1, 1, light)
		_:        # Aegean waves
			var row := posmod(_step + x + y * 2, 4) * 3 + 1
			_rect(origin, col, row, 3, 1, light)
			_rect(origin, posmod(col + 4, 9), posmod(row + 6, 12), 2, 1, dark)

func _draw_brick(origin: Vector2) -> void:
	var light: Color = theme["wall_light"]
	var dark: Color = theme["wall_dark"]
	match theme["wall_motif"]:
		"columns":   # Olympus: fluted columns with gold capitals
			for column in range(3):
				var cx := column * 4
				_rect(origin, cx, 0, 4, 1, theme["wall_accent"])
				_rect(origin, cx, 11, 4, 1, theme["wall_accent"])
				_rect(origin, cx + 1, 1, 2, 10, light)
				_rect(origin, cx + 1, 1, 1, 10, dark)
		"hedge":     # Labyrinth: a tall dark hedge, leaves in two greens and a few berries
			var leaf := Color("3F6B3A")
			var leaf_light := Color("5E8F4F")
			_rect(origin, 0, 0, 12, 12, Color("2F4F2E"))
			for i in range(6):
				_rect(origin, (i * 5) % 11, (i * 3) % 11, 2, 1, leaf)
				_rect(origin, (i * 7 + 2) % 11, (i * 5 + 4) % 11, 1, 2, leaf_light)
			_rect(origin, 0, 0, 12, 1, dark)
			_rect(origin, 5, 6, 1, 1, theme["wall_accent"])
		_:            # bricks: a lighter top edge, a darker bottom edge, staggered joints
			for course in range(3):
				var top := course * 4
				_rect(origin, 0, top, 12, 1, light)
				_rect(origin, 0, top + 3, 12, 1, dark)
				var joint := 5 if course % 2 == 0 else 2
				_rect(origin, joint, top, 1, 3, dark)
				_rect(origin, joint + 6, top, 1, 3, dark)
			if theme["wall_motif"] == "brick" and theme["fx"] == "embers":   # Hades: glowing seams
				_rect(origin, 5, 3, 1, 1, theme["wall_accent"])
				_rect(origin, 8, 7, 1, 1, theme["wall_accent"])

func _draw_block(origin: Vector2, x: int, y: int) -> void:
	_rect(origin, 1, 1, 10, 10, INK)
	_rect(origin, 2, 2, 8, 8, theme["block"])
	_rect(origin, 2, 2, 8, 1, theme["block_light"])
	_rect(origin, 2, 2, 1, 8, theme["block_light"])
	_rect(origin, 2, 9, 8, 1, theme["block_dark"])
	_rect(origin, 9, 2, 1, 8, theme["block_dark"])
	var shift := posmod(x + y, 3)
	for i in range(4):
		_rect(origin, 4 + shift + (i % 2), 3 + i, 1, 1, theme["block_dark"])

func _draw_hole(origin: Vector2) -> void:
	# Round water pit set into the floor.
	_rect(origin, 0, 0, 12, 12, theme["ground"])
	PixelArt.draw(self, HOLE, {"I": INK, "W": theme["water_dark"], "L": theme["water_light"]}, origin + Vector2(36, 36), PX)

func _draw_player_only(origin: Vector2) -> void:
	# Violet pad reserved for the hero, with a small gem in the middle.
	var dark: Color = theme["violet_dark"]
	_rect(origin, 1, 1, 10, 1, dark)
	_rect(origin, 1, 10, 10, 1, dark)
	_rect(origin, 1, 2, 1, 8, dark)
	_rect(origin, 10, 2, 1, 8, dark)
	PixelArt.draw(self, GEM, {"W": theme["violet_light"]}, origin + Vector2(36, 36), PX)

static func get_overlay_bounds() -> Rect2:
	return Rect2(OFFSET_X, 0, Constants.PLAYFIELD_WIDTH, Constants.PLAYFIELD_HEIGHT)

static func supports_tile(tile_type: int) -> bool:
	return tile_type in [Constants.TileType.WATER, Constants.TileType.GROUND, Constants.TileType.ICE, Constants.TileType.SLIPPERY, Constants.TileType.WALL, Constants.TileType.STONE_BLOCK, Constants.TileType.SPRING, Constants.TileType.ROTATOR, Constants.TileType.ONE_WAY, Constants.TileType.CONVEYOR, Constants.TileType.WARP, Constants.TileType.HOLE, Constants.TileType.PLAYER_ONLY]

