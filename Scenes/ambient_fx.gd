extends Node2D

## Slow particles floating over the board, one kind per world: glints on the Aegean sea, embers in Hades, clouds on
## Olympus, dust in the labyrinth. Square pixels that move in small jumps, so it matches the sprites.
## It never touches the game rules, it is drawn only, above the floor and below the HUD.

const WorldTheme = preload("res://Scripts/world_theme.gd")

const AREA := Rect2(384.0, 0.0, 1152.0, 1080.0)   # the board; drawn in screen space (the node ignores the camera)
const COUNT := 28
const PX := 6.0
const STEP_SECONDS := 0.16

var kind := "glints"
var _time := 0.0
var _step := 0
var _seeds: Array = []   # per particle: [x 0..1, y 0..1, speed, size]

func _ready() -> void:
	z_index = Constants.LAYER_EFFECTS - 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260111
	for i in range(COUNT):
		_seeds.append([rng.randf(), rng.randf(), rng.randf_range(0.5, 1.5), rng.randi_range(1, 2)])
	queue_redraw()

func set_world(world: int) -> void:
	kind = WorldTheme.for_world(world)["fx"]
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	var step := int(_time / STEP_SECONDS)
	if step != _step:
		_step = step
		queue_redraw()

func _canvas_offset() -> Vector2:
	"""The board scrolls with the camera on big levels; keep the particles on the screen instead."""
	return -get_viewport().get_canvas_transform().origin if is_inside_tree() else Vector2.ZERO

func _draw() -> void:
	var offset := _canvas_offset()
	for seed_data: Array in _seeds:
		var speed: float = seed_data[2]
		var drift: float = float(_step) * STEP_SECONDS * speed
		var at: Vector2 = _position_for(seed_data, drift) + offset
		var color: Color = _color_for(seed_data)
		var size: float = PX * float(seed_data[3])
		if kind == "clouds":
			size = PX * 3.0
			draw_rect(Rect2(at, Vector2(size * 2.0, PX)), color)
			draw_rect(Rect2(at + Vector2(PX, -PX), Vector2(size, PX)), color)
		else:
			draw_rect(Rect2(at, Vector2(size, size) * 0.5 if kind == "dust" else Vector2(size, size)), color)

func _position_for(seed_data: Array, drift: float) -> Vector2:
	var span := AREA.size
	var unit_x: float = seed_data[0]
	var unit_y: float = seed_data[1]
	var x: float = unit_x * span.x
	var y: float = unit_y * span.y
	match kind:
		"embers":   # rise and sway
			y = fposmod(y - drift * 54.0, span.y)
			x += sin(drift * 1.4 + unit_x * 6.0) * 18.0
		"clouds":   # drift sideways, slowly
			x = fposmod(x + drift * 22.0, span.x + 200.0) - 100.0
		"dust":     # fall very slowly, sideways
			y = fposmod(y + drift * 12.0, span.y)
			x = fposmod(x + drift * 18.0, span.x)
		_:          # glints: stay put and twinkle (see _color_for)
			pass
	var snapped_pos := Vector2(x, y) / PX
	return AREA.position + snapped_pos.round() * PX

func _color_for(seed_data: Array) -> Color:
	var unit_x: float = seed_data[0]
	var unit_y: float = seed_data[1]
	match kind:
		"embers":
			var flicker: float = 0.55 + 0.35 * sin(_time * 6.0 + unit_x * 20.0)
			return Color(1.0, 0.55 + 0.25 * unit_y, 0.2, flicker)
		"clouds":
			return Color(1.0, 1.0, 1.0, 0.35)
		"dust":
			return Color(0.85, 0.75, 0.55, 0.28)
		_:
			var twinkle: float = maxf(0.0, sin(_time * 2.5 + unit_x * 30.0))
			return Color(1.0, 1.0, 0.95, 0.55 * twinkle)
