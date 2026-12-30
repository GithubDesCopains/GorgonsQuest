extends RefCounted

## A 5x7 bitmap font drawn with draw_rect, so text is made of the same square pixels as the sprites (the engine font is
## smooth). Capitals only: lower case is shown as capitals, É and È are an E with a two-pixel accent above it.
## A glyph is 7 rows of '#' and '.'; a space is SPACE_W pixels wide and letters are one pixel apart.

const GLYPH_H := 7
const SPACE_W := 3

const GLYPHS := {
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"C": [".####", "#....", "#....", "#....", "#....", "#....", ".####"],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
	"G": [".####", "#....", "#....", "#..##", "#...#", "#...#", ".###."],
	"H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"I": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
	"J": ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
	"K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
	"L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
	"M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
	"N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
	"Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
	"T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"V": ["#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
	"W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
	"X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
	"Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
	"Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
	":": [".", "#", ".", ".", ".", "#", "."],
	"'": ["#", "#", ".", ".", ".", ".", "."],
	"-": ["...", "...", "...", "###", "...", "...", "..."],
	".": [".", ".", ".", ".", ".", ".", "#"],
}
# Accented capitals: base letter, then the accent pixels (x, y) relative to the glyph; y < 0 is above the first row.
const COMPOSED := {
	"É": ["E", [Vector2i(3, -2), Vector2i(2, -1)]],
	"È": ["E", [Vector2i(1, -2), Vector2i(2, -1)]],
}
const SHADOW := [Vector2i(1, 1)]
const OUTLINE := [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]

static func _glyph(ch: String) -> Array:
	if COMPOSED.has(ch):
		return GLYPHS[COMPOSED[ch][0]]
	return GLYPHS.get(ch, [])

static func _advance(ch: String) -> int:
	"""Width in art pixels of one character, without the gap after it."""
	if ch == " ":
		return SPACE_W
	var glyph := _glyph(ch)
	return 0 if glyph.is_empty() else (glyph[0] as String).length()

static func supports(text: String) -> bool:
	for ch in text.to_upper():
		if ch != " " and _glyph(ch).is_empty():
			return false
	return true

static func width(text: String, px: float) -> float:
	var upper := text.to_upper()
	var art := maxi(upper.length() - 1, 0)   # one pixel between two letters
	for i in upper.length():
		art += _advance(upper[i])
	return float(art) * px

static func draw(item: CanvasItem, text: String, origin: Vector2, px: float, color: Color, edge: Color = Color(0, 0, 0, 0), outline: bool = false, light: Color = Color(0, 0, 0, 0)) -> void:
	"""Draw text with its top-left corner at origin, one art pixel = px screen pixels. edge: a one-pixel shadow (down and to
	the right) or, with outline, a ring around every letter. light: colour of the two top rows, for a lit edge."""
	if edge.a > 0.0:
		var offsets: Array = OUTLINE if outline else SHADOW
		for offset: Vector2i in offsets:
			_paint(item, text, origin + Vector2(offset) * px, px, edge, Color(0, 0, 0, 0))
	_paint(item, text, origin, px, color, light)

static func draw_centered(item: CanvasItem, text: String, center_x: float, top_y: float, px: float, color: Color, edge: Color = Color(0, 0, 0, 0), outline: bool = false, light: Color = Color(0, 0, 0, 0)) -> void:
	"""Same, centred on center_x and snapped to the pixel grid so the letters stay crisp."""
	var left := roundf((center_x - width(text, px) * 0.5) / px) * px
	draw(item, text, Vector2(left, top_y), px, color, edge, outline, light)

static func _paint(item: CanvasItem, text: String, origin: Vector2, px: float, color: Color, light: Color) -> void:
	var upper := text.to_upper()
	var x := 0
	for i in upper.length():
		var ch := upper[i]
		var glyph := _glyph(ch)
		if ch == " " or glyph.is_empty():
			x += SPACE_W + 1 if ch == " " else 0
			continue
		for row in glyph.size():
			var line: String = glyph[row]
			var tint := light if light.a > 0.0 and row < 2 else color
			var col := 0
			while col < line.length():
				if line[col] != "#":
					col += 1
					continue
				var run := 1
				while col + run < line.length() and line[col + run] == "#":
					run += 1
				item.draw_rect(Rect2(origin + Vector2(x + col, row) * px, Vector2(run, 1) * px), tint)
				col += run
		if COMPOSED.has(ch):
			for dot: Vector2i in COMPOSED[ch][1]:
				item.draw_rect(Rect2(origin + Vector2(x + dot.x, dot.y) * px, Vector2(px, px)), color)
		x += (glyph[0] as String).length() + 1
