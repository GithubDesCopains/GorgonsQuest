extends Node2D

## Pixel-art border for the two 384px side margins: flat blocks, 12 px per art pixel, no gradients.
## Palette and emblem come from the world theme (world_theme.gd): temple, Hades, Olympus or labyrinth.

const PixelArt = preload("res://Scripts/pixel_art.gd")
const WorldTheme = preload("res://Scripts/world_theme.gd")

const SCREEN_W := 1920.0
const SCREEN_H := 1080.0
const FIELD_X := 384.0
const FIELD_W := 1152.0
const BAND_W := 384.0
const PX := 12.0

# Emblems, one per world. Legend: G trim colour, W light colour, I deep colour.
const EMBLEMS := {
	"eye": [   # Gorgon eye in a gold diamond
		"....G....",
		"..GGGGG..",
		".GGWWWGG.",
		".GWWIWWG.",
		"GGWIIIWGG",
		".GWWIWWG.",
		".GGWWWGG.",
		"..GGGGG..",
		"....G....",
	],
	"skull": [   # Hades: a skull with two glowing sockets
		"..GGGGG..",
		".GWWWWWG.",
		"GWWWWWWWG",
		"GWGGWGGWG",
		"GWGGWGGWG",
		"GWWWIWWWG",
		".GWWWWWG.",
		".GWIWIWG.",
		"..GGGGG..",
	],
	"sun": [   # Olympus: a sun with rays
		"G...G...G",
		".G.GGG.G.",
		"..GWWWG..",
		"GGWWWWWGG",
		".GWWWWWG.",
		"GGWWWWWGG",
		"..GWWWG..",
		".G.GGG.G.",
		"G...G...G",
	],
	"labyrinth": [   # the labyrinth: a square spiral
		"GGGGGGGGG",
		"G.......G",
		"G.GGGGG.G",
		"G.G...G.G",
		"G.G.G.G.G",
		"G.G.G...G",
		"G.GGGGGGG",
		"G........",
		"GGGGGGGGG",
	],
}

var theme: Dictionary = WorldTheme.for_world(1)

func _ready() -> void:
	z_index = 5
	queue_redraw()

func set_world(world: int) -> void:
	theme = WorldTheme.for_world(world)
	queue_redraw()

func _draw() -> void:
	_draw_side(0.0)
	_draw_side(FIELD_X + FIELD_W)

func _draw_side(x: float) -> void:
	# Deep field inside a stone frame.
	draw_rect(Rect2(Vector2(x, 0), Vector2(BAND_W, SCREEN_H)), theme["b_deep"])
	draw_rect(Rect2(Vector2(x + PX, PX), Vector2(BAND_W - PX * 2.0, SCREEN_H - PX * 2.0)), theme["b_frame"])
	draw_rect(Rect2(Vector2(x + PX * 2.0, PX * 2.0), Vector2(BAND_W - PX * 4.0, SCREEN_H - PX * 4.0)), theme["b_sea"])

	# Stripes near the top and bottom.
	for stripe_y in [PX * 4.0, SCREEN_H - PX * 5.0]:
		draw_rect(Rect2(Vector2(x + PX * 4.0, stripe_y), Vector2(BAND_W - PX * 8.0, PX)), theme["b_trim"])

	# Two columns frame the empty margin.
	_draw_column(Vector2(x + PX * 6.0, PX * 8.0), PX * 62.0)
	_draw_column(Vector2(x + BAND_W - PX * 6.0, PX * 8.0), PX * 62.0)

	# Central panel with the emblem.
	var panel := Rect2(Vector2(x + PX * 10.0, PX * 15.0), Vector2(BAND_W - PX * 20.0, PX * 60.0))
	draw_rect(panel, theme["b_panel"])
	draw_rect(panel, theme["b_trim"], false, PX * 0.5)
	PixelArt.draw(self, EMBLEMS[theme["emblem"]], {"G": theme["b_trim"], "W": theme["b_light"], "I": theme["b_deep"]}, panel.get_center(), PX)

func _draw_column(top: Vector2, height: float) -> void:
	var shaft := Rect2(top.x - PX * 1.5, top.y, PX * 3.0, height)
	draw_rect(shaft, theme["b_column"])
	draw_rect(Rect2(shaft.position, Vector2(PX * 0.5, height)), theme["b_light"])
	draw_rect(Rect2(shaft.position + Vector2(PX * 2.5, 0), Vector2(PX * 0.5, height)), theme["b_frame"])
	draw_rect(Rect2(top + Vector2(-PX * 2.0, -PX * 2.0), Vector2(PX * 4.0, PX * 2.0)), theme["b_trim"])
	draw_rect(Rect2(top + Vector2(-PX * 2.0, height), Vector2(PX * 4.0, PX * 2.0)), theme["b_trim"])

static func get_side_rects() -> Array[Rect2]:
	return [Rect2(0, 0, FIELD_X, SCREEN_H), Rect2(FIELD_X + FIELD_W, 0, SCREEN_W - FIELD_X - FIELD_W, SCREEN_H)]
