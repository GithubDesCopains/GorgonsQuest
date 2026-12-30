extends RefCounted

## Tiny pixel-art helper. A sprite is an Array of ASCII rows: one char = one art pixel, '.' is transparent,
## any other char is looked up in the palette. Runs of one colour are merged into a single rect.

const PX := 3.0  # screen pixels per art pixel for creatures and objects

static func draw(item: CanvasItem, rows: Array, palette: Dictionary, center: Vector2, px: float = PX) -> void:
	var origin := center - Vector2((rows[0] as String).length(), rows.size()) * px * 0.5
	for y in rows.size():
		var row: String = rows[y]
		var x := 0
		while x < row.length():
			var run := 1
			while x + run < row.length() and row[x + run] == row[x]:
				run += 1
			if palette.has(row[x]):
				item.draw_rect(Rect2(origin + Vector2(x, y) * px, Vector2(run, 1) * px), palette[row[x]])
			x += run

static func rect(item: CanvasItem, origin: Vector2, x: int, y: int, w: int, h: int, color: Color, px: float = PX) -> void:
	"""Rect on an art-pixel grid whose top-left corner is at origin."""
	item.draw_rect(Rect2(origin + Vector2(x, y) * px, Vector2(w, h) * px), color)

static func ellipse(item: CanvasItem, origin: Vector2, cx: float, cy: float, rx: float, ry: float, color: Color, px: float = PX) -> void:
	"""Filled ellipse on an art-pixel grid, one run of pixels per row, so its edge is stepped like hand-drawn pixel art."""
	for y in range(floori(cy - ry), ceili(cy + ry)):
		var dy := (y + 0.5 - cy) / ry
		if absf(dy) >= 1.0:
			continue
		var half := rx * sqrt(1.0 - dy * dy)
		var x0 := roundi(cx - half)
		var x1 := roundi(cx + half)
		if x1 > x0:
			item.draw_rect(Rect2(origin + Vector2(x0, y) * px, Vector2(x1 - x0, 1) * px), color)

static func outlined_ellipse(item: CanvasItem, origin: Vector2, cx: float, cy: float, rx: float, ry: float, color: Color, outline: Color, px: float = PX) -> void:
	ellipse(item, origin, cx, cy, rx + 1.0, ry + 1.0, outline, px)
	ellipse(item, origin, cx, cy, rx, ry, color, px)

static func shift_rows(rows: Array, from_row: int, to_row: int, dx: int) -> Array:
	"""Copy of rows with rows [from_row, to_row) moved dx art pixels sideways (clipped, '.' fills the gap)."""
	if dx == 0:
		return rows
	var out := []
	for y in rows.size():
		var row: String = rows[y]
		if y >= from_row and y < to_row:
			var pad := ".".repeat(absi(dx))
			row = pad + row.substr(0, row.length() - dx) if dx > 0 else row.substr(-dx) + pad
		out.append(row)
	return out

static func shadow(item: CanvasItem, center: Vector2, radii: Vector2, color: Color = Color(0.0, 0.0, 0.0, 0.25)) -> void:
	"""Stepped (blocky) oval shadow; three rects that do not overlap, so the alpha stays even."""
	var narrow := Vector2(radii.x * 1.2, radii.y * 0.5)
	item.draw_rect(Rect2(center + Vector2(-radii.x * 0.6, -radii.y), narrow), color)
	item.draw_rect(Rect2(center + Vector2(-radii.x, -radii.y * 0.5), Vector2(radii.x * 2.0, radii.y)), color)
	item.draw_rect(Rect2(center + Vector2(-radii.x * 0.6, radii.y * 0.5), narrow), color)
