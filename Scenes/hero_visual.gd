extends Node2D
class_name HeroVisual

## Pixel-art Greek hero. Uses the walk strips in Assets/Sprites when present (32 px cells, drawn 3x with nearest
## filtering); otherwise falls back to the 16x16 art below, drawn 5x. No antialiasing anywhere.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const OUTLINE := Color("1A1418")
const SKIN := Color("F2C29A")
const TUNIC := Color("7CC4C0")
const TUNIC_LIGHT := Color("B5E0D2")
const GOLD := Color("F2D07A")
const HAIR := Color("4B302E")
const STONE := Color("B8BFC0")
const RELIC := Color("8AA66B")
const GAZE := Color("A9E27D")
const STONE_TINT := Color(0.62, 0.66, 0.68)
const UP_TINT := Color(0.8, 0.8, 0.88)

# Fallback art: O outline, S skin, H hair, T tunic, L tunic light, G gold, R relic.
const FRONT := [
	"................",
	"....OOOOOOOO....",
	"...OHHHHHHHHO...",
	"..OHHSSSSSSHHO..",
	"..OHSSOSSOSSHO..",
	"..OHSSSSSSSSHO..",
	"...OSSSGGSSSO...",
	"..OOOGGGGGGOOO..",
	".OSOTTTLLTTTOSO.",
	".OSOTTTLLTTTOSO.",
	"..OOTTTLLTTTOO..",
	"...OGGGGGGGGO...",
	"...OTTTTTTTTO...",
	"....OSOOOOSO....",
	"....OGO..OGO....",
	"....OOO..OOO....",
]
const BACK := [
	"................",
	"....OOOOOOOO....",
	"...OHHHHHHHHO...",
	"..OHHHHHHHHHHO..",
	"..OHHHHHHHHHHO..",
	"..OHHHHHHHHHHO..",
	"...OHHHHHHHHO...",
	"..OOOGGGGGGOOO..",
	".OSOTTTTTTTTOSO.",
	".OSOTTTTTTTTOSO.",
	"..OOTTTTTTTTOO..",
	"...OGGGGGGGGO...",
	"...OTTTTTTTTO...",
	"....OSOOOOSO....",
	"....OGO..OGO....",
	"....OOO..OOO....",
]
const SIDE := [
	"................",
	"....OOOOOOO.....",
	"...OHHHHHHHO....",
	"..OHHHSSSSSO....",
	"..OHHHSSOSSO....",
	"..OHHHSSSSSO....",
	"...OHHOSSSO.....",
	"....OOGGGOO.....",
	"...OTTTLLTRRO...",
	"...OTTTLLTROO...",
	"...OTTTLLTSO....",
	"....OGGGGGO.....",
	"....OTTTTTO.....",
	".....OSOSO......",
	".....OGOGO......",
	".....OOOOO......",
]

# Walk cycles: one horizontal strip of square frames per direction (any frame count; the Craftpix swordsman has 6).
# A missing left (or right) strip reuses the other one mirrored; with no strip at all the fallback art is used.
const WALK_SHEET_PATHS := {
	Constants.Direction.DOWN: "res://Assets/Sprites/hero_walk_down.png",
	Constants.Direction.UP: "res://Assets/Sprites/hero_walk_up.png",
	Constants.Direction.LEFT: "res://Assets/Sprites/hero_walk_left.png",
	Constants.Direction.RIGHT: "res://Assets/Sprites/hero_walk_right.png",
}
const WALK_CYCLE_SECONDS := 0.5  # one full cycle whatever the frame count (about two tiles of walking)
const WALK_SPRITE_SIZE := 96.0   # 32 px cells at an integer 3x scale
const WALK_FEET_Y := 28.0        # feet position relative to the cell center
const WALK_FEET_FRAC := 0.969    # feet row inside the cell (31/32)
const WALK_CHEST := Vector2(0.0, WALK_FEET_Y - WALK_SPRITE_SIZE * 0.47)  # where the gaze beam starts
const ART_PX := 5.0
const ART_CENTER_Y := -12.0      # puts the fallback art's feet on the same line as the strips

var _walk_sheets: Dictionary = {}  # direction -> Texture2D
var _walk_sheets_loaded := false

var facing: int = Constants.Direction.DOWN
var moving: bool = false
var pushing: bool = false
var shooting: bool = false
var dead: bool = false
var celebrating: bool = false
var animation_time: float = 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func set_pose(direction: int, is_moving: bool, is_pushing: bool) -> void:
	facing = direction
	moving = is_moving
	pushing = is_pushing
	queue_redraw()

func set_action(is_shooting: bool, is_celebrating: bool = false) -> void:
	shooting = is_shooting
	celebrating = is_celebrating
	queue_redraw()

func set_dead(value: bool) -> void:
	dead = value
	queue_redraw()

func _process(delta: float) -> void:
	animation_time += delta
	if moving or shooting or celebrating:
		queue_redraw()

func _draw() -> void:
	var sheet := _walk_sheet_for(Constants.Direction.DOWN if celebrating else facing)
	if dead:
		_draw_figure(sheet, Constants.Direction.DOWN if sheet.is_empty() else facing, STONE_TINT, 0.0, 0)
		return
	if celebrating:
		# Victory: face the camera and hop in two steps.
		var hop := -PixelArt.PX * 2.0 if int(animation_time * 6.0) % 2 == 0 else 0.0
		_draw_figure(sheet, Constants.Direction.DOWN, Color.WHITE, hop, 0)
		return
	var bob := -PixelArt.PX * 0.5 if moving and int(animation_time / WALK_CYCLE_SECONDS * 4.0) % 2 == 0 else 0.0
	_draw_figure(sheet, facing, UP_TINT if facing == Constants.Direction.UP and sheet.is_empty() else Color.WHITE, bob, -1)
	if shooting:
		_draw_muzzle()

func _draw_figure(sheet: Array, direction: int, tint: Color, lift: float, frame: int) -> void:
	"""Draw the walk strip frame when a strip exists, else the 16x16 fallback art."""
	if not sheet.is_empty():
		_draw_walk_frame(sheet, frame, tint, lift)
		return
	PixelArt.shadow(self, Vector2(0, WALK_FEET_Y), Vector2(21, 6))
	var rows: Array = FRONT
	if direction == Constants.Direction.UP:
		rows = BACK
	elif direction == Constants.Direction.LEFT or direction == Constants.Direction.RIGHT:
		rows = SIDE
	var palette := {
		"O": OUTLINE, "S": SKIN, "H": HAIR, "T": TUNIC, "L": TUNIC_LIGHT, "G": GOLD, "R": RELIC,
	}
	for key in palette:
		palette[key] = (palette[key] as Color) * tint
	# The side art faces right; mirror it around the feet for left.
	var flip := direction == Constants.Direction.LEFT
	draw_set_transform(Vector2(0.0, lift), 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	PixelArt.draw(self, rows, palette, Vector2(0.0, ART_CENTER_Y), ART_PX)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_muzzle() -> void:
	"""Muzzle flash only: the laser itself is the projectile."""
	var beam: Vector2 = Constants.DIR_VECTORS.get(facing, Vector2.DOWN)
	var at := WALK_CHEST + beam * 16.0
	draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)), Color(0.4, 0.9, 0.3, 0.35))
	draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), Color("F2FFD8"))

func set_walk_sheet(direction: int, texture: Texture2D) -> void:
	_load_walk_sheets()
	_walk_sheets[direction] = texture
	queue_redraw()

func _load_walk_sheets() -> void:
	if _walk_sheets_loaded:
		return
	_walk_sheets_loaded = true
	for direction in WALK_SHEET_PATHS:
		var path: String = WALK_SHEET_PATHS[direction]
		if ResourceLoader.exists(path):
			_walk_sheets[direction] = load(path)

func _walk_sheet_for(direction: int) -> Array:
	"""[texture, mirrored] for this direction, or [] when no strip applies."""
	_load_walk_sheets()
	if _walk_sheets.has(direction):
		return [_walk_sheets[direction], false]
	var mirror := -1
	if direction == Constants.Direction.LEFT:
		mirror = Constants.Direction.RIGHT
	elif direction == Constants.Direction.RIGHT:
		mirror = Constants.Direction.LEFT
	if _walk_sheets.has(mirror):
		return [_walk_sheets[mirror], true]
	return []

func walk_frame(frame_count: int) -> int:
	"""Frame to show: the cycle advances while walking, frame 0 (standing) otherwise."""
	if not moving or frame_count < 1:
		return 0
	return int(animation_time / WALK_CYCLE_SECONDS * frame_count) % frame_count

func _draw_walk_frame(sheet: Array, frame: int = -1, tint: Color = Color.WHITE, lift: float = 0.0) -> void:
	var tex: Texture2D = sheet[0]
	var cell := tex.get_height()
	var frame_count := maxi(1, floori(float(tex.get_width()) / float(cell)))
	if frame < 0:
		frame = walk_frame(frame_count)
	PixelArt.shadow(self, Vector2(0, WALK_FEET_Y), Vector2(21, 6))
	# Origin at the feet, so mirroring pivots there.
	draw_set_transform(Vector2(0.0, WALK_FEET_Y + lift), 0.0, Vector2(-1.0 if sheet[1] else 1.0, 1.0))
	draw_texture_rect_region(tex, Rect2(Vector2(-WALK_SPRITE_SIZE * 0.5, -WALK_SPRITE_SIZE * WALK_FEET_FRAC), Vector2(WALK_SPRITE_SIZE, WALK_SPRITE_SIZE)), Rect2(frame * cell, 0, cell, cell), tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

