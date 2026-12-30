extends Node2D

const CONTROLLER_INPUT = preload("res://Scripts/controller_input.gd")
const PixelArt = preload("res://Scripts/pixel_art.gd")
const PixelFont = preload("res://Scripts/pixel_font.gd")
const WorldTheme = preload("res://Scripts/world_theme.gd")
const BorderArt = preload("res://Scenes/level_border_art.gd")

## Title Screen - Gorgon's Quest
## Drawn in pixel art like the rest of the game: flat blocks on an 8 px grid, text from the bitmap font (pixel_font.gd),
## colours from the Aegean world theme. A night sky over the sea, two temple columns, the Gorgon eye above the logo.
## Everything that moves does so in small jumps (three per second), as on the map.

const COLOR_GOLD    := Color("D4A96A")
const COLOR_MARBLE  := Color("E8DCC4")
const INK           := Color("1A1418")
const LOCKED        := Color("5A5870")
const SKY_TOP       := Color("0B1026")
const SKY_LOW       := Color("3C3A6E")
const PX := 8.0              # one scenery pixel
const HORIZON := 800.0       # the sea starts here
const SCREEN := Vector2(1920, 1080)

var save_manager_script = preload("res://Scripts/save_manager.gd")
var save_manager: Node = null

const MENU_ITEMS := ["Nouvelle Partie", "Continuer", "Options", "Quitter"]
var selected_item: int = 0
var has_save: bool = false

var theme: Dictionary = WorldTheme.for_world(1)
var _time: float = 0.0
var _step: int = 0
var _stars: Array = []   # [x, y, plus-shaped] snapped to the pixel grid

signal menu_new_game
signal menu_continue
signal menu_options
signal menu_quit

func _ready() -> void:
	CONTROLLER_INPUT.configure()
	save_manager = save_manager_script.new()
	save_manager.name = "TitleSaveManager"
	add_child(save_manager)
	has_save = save_manager.has_save()
	selected_item = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(70):
		_stars.append([roundf(rng.randf_range(0.0, SCREEN.x) / PX) * PX, roundf(rng.randf_range(0.0, HORIZON - 120.0) / PX) * PX, i % 7 == 0])

func _process(delta: float) -> void:
	_time += delta
	var step := int(_time * 3.0)
	if step != _step:   # a redraw per jump, not per frame
		_step = step
		queue_redraw()

func _draw() -> void:
	_draw_sky()
	_draw_sea()
	_draw_column(Vector2(210, 220), HORIZON - 220.0)
	_draw_column(Vector2(1710, 220), HORIZON - 220.0)
	_draw_logo()
	_draw_menu()
	_draw_footer()

# ── Scenery ──────────────────────────────────────────────────

func _draw_sky() -> void:
	var bands := 10
	for i in range(bands):   # stepped bands, no gradient
		var color := SKY_TOP.lerp(SKY_LOW, float(i) / float(bands - 1))
		draw_rect(Rect2(Vector2(0, float(i) * HORIZON / float(bands)), Vector2(SCREEN.x, HORIZON / float(bands) + 1.0)), color)
	for i in range(_stars.size()):
		var star: Array = _stars[i]
		if (_step + i) % 4 == 0:
			continue   # twinkles off for a moment
		var at := Vector2(star[0], star[1])
		draw_rect(Rect2(at, Vector2(PX, PX)), Color("F0E8D8"))
		if star[2]:   # a few stars are plus-shaped
			for arm in [Vector2(-PX, 0), Vector2(PX, 0), Vector2(0, -PX)]:
				draw_rect(Rect2(at + arm, Vector2(PX, PX)), Color(1, 1, 1, 0.45))
	# The moon, with two craters.
	PixelArt.ellipse(self, Vector2.ZERO, 1736.0 / PX, 104.0 / PX, 9.0, 9.0, Color("F0E8D8"), PX)   # above the right column, clear of the logo
	PixelArt.ellipse(self, Vector2.ZERO, 1712.0 / PX, 94.0 / PX, 2.0, 2.0, Color("D2C8B8"), PX)
	PixelArt.ellipse(self, Vector2.ZERO, 1756.0 / PX, 122.0 / PX, 3.0, 2.0, Color("D2C8B8"), PX)


func _draw_column(top: Vector2, height: float) -> void:
	"""A fluted marble column on a plinth: lit left edge, shaded right edge, gold capital."""
	var w := PX * 7.0
	var marble: Color = theme["b_column"]
	var trim: Color = theme["b_trim"]
	var shaft := Rect2(top + Vector2(-w * 0.5, PX * 2.0), Vector2(w, height - PX * 6.0))
	draw_rect(shaft.grow(PX * 0.5), INK)
	draw_rect(shaft, marble)
	draw_rect(Rect2(shaft.position, Vector2(PX, shaft.size.y)), theme["b_light"])
	draw_rect(Rect2(shaft.position + Vector2(w - PX * 2.0, 0), Vector2(PX * 2.0, shaft.size.y)), marble.darkened(0.25))
	for flute in [2.0, 4.0]:
		draw_rect(Rect2(shaft.position + Vector2(PX * flute, PX), Vector2(PX * 0.5, shaft.size.y - PX * 2.0)), marble.darkened(0.15))
	var capital := Rect2(top + Vector2(-w * 0.5 - PX * 2.0, -PX), Vector2(w + PX * 4.0, PX * 3.0))
	draw_rect(capital.grow(PX * 0.5), INK)
	draw_rect(capital, trim)
	draw_rect(Rect2(capital.position, Vector2(capital.size.x, PX)), trim.lightened(0.3))
	var base := Rect2(top + Vector2(-w * 0.5 - PX * 3.0, height - PX * 4.0), Vector2(w + PX * 6.0, PX * 4.0))
	draw_rect(base.grow(PX * 0.5), INK)
	draw_rect(base, marble.darkened(0.1))
	draw_rect(Rect2(base.position, Vector2(base.size.x, PX)), theme["b_light"])

# ── Logo ─────────────────────────────────────────────────────

func _draw_logo() -> void:
	var bob := PX if (_step / 2) % 2 == 0 else 0.0   # the logo rises one pixel now and then
	# The Gorgon eye above the title, the gold diamond of the level borders.
	PixelArt.draw(self, BorderArt.EMBLEMS["eye"], {"G": COLOR_GOLD, "W": Color("F0E8D8"), "I": Color("7A1E1E")}, Vector2(960.0, 100.0 - bob), 9.0)
	PixelFont.draw_centered(self, "Gorgon's Quest", 960.0, 190.0 - bob, 16.0, COLOR_GOLD, INK, false, COLOR_GOLD.lightened(0.45))
	PixelFont.draw_centered(self, "Mythologie grecque - Clone de Kickle Cubicle", 960.0, 332.0, 4.0, COLOR_MARBLE.darkened(0.15), INK)
	# Separator: a gold line with a diamond in the middle.
	draw_rect(Rect2(Vector2(560, 396), Vector2(800, PX * 0.5)), COLOR_GOLD.darkened(0.35))
	PixelArt.draw(self, ["..G..", ".GGG.", "GGGGG", ".GGG.", "..G.."], {"G": COLOR_GOLD}, Vector2(960.0, 398.0), PX * 0.75)

# ── Menu ─────────────────────────────────────────────────────

func _item_center(index: int) -> Vector2:
	return Vector2(960.0, 470.0 + float(index) * 90.0)

func _draw_menu() -> void:
	var text_px := 6.0
	for i in range(MENU_ITEMS.size()):
		var center := _item_center(i)
		var top := center.y - float(PixelFont.GLYPH_H) * text_px * 0.5
		if i == 1 and not has_save:
			PixelFont.draw_centered(self, MENU_ITEMS[i], center.x, top, text_px, LOCKED, INK)
		elif i != selected_item:
			PixelFont.draw_centered(self, MENU_ITEMS[i], center.x, top, text_px, COLOR_MARBLE, INK)
		else:
			var box := Rect2(center - Vector2(340, 36), Vector2(680, 72))
			draw_rect(box.grow(PX * 0.5), INK)
			draw_rect(box, COLOR_GOLD.darkened(0.65))
			draw_rect(box, COLOR_GOLD, false, PX * 0.5)
			draw_rect(Rect2(box.position + Vector2(PX * 0.5, PX * 0.5), Vector2(box.size.x - PX, PX * 0.5)), COLOR_GOLD.darkened(0.3))   # lit top edge
			PixelFont.draw_centered(self, MENU_ITEMS[i], center.x, top, text_px, COLOR_GOLD, INK, false, COLOR_GOLD.lightened(0.4))
			var nudge := PX if _step % 2 == 0 else 0.0   # the arrows tap toward the text
			_draw_arrow(Vector2(box.position.x + 40.0 + nudge, center.y), true)
			_draw_arrow(Vector2(box.end.x - 40.0 - nudge, center.y), false)

func _draw_arrow(at: Vector2, points_right: bool) -> void:
	"""A pixel triangle, 7 rows tall (1, 2, 3, 4, 3, 2, 1 pixels wide), with its tip at the right or at the left."""
	var size := 6.0
	var widths := [1, 2, 3, 4, 3, 2, 1]
	for pass_index in range(2):   # the outline first, then the gold
		for row in range(widths.size()):
			var w: float = float(widths[row]) * size
			var tip_side := at.x - w if points_right else at.x
			var rect := Rect2(Vector2(tip_side, at.y + (float(row) - 3.0) * size), Vector2(w, size))
			draw_rect(rect.grow(2.0) if pass_index == 0 else rect, INK if pass_index == 0 else COLOR_GOLD)

func _draw_footer() -> void:
	var hint := "Flèches : naviguer    Entrée : sélectionner    Échap : quitter"
	var width := PixelFont.width(hint, 3.0)
	draw_rect(Rect2(Vector2(960.0 - width * 0.5 - 24.0, 1022.0), Vector2(width + 48.0, 40.0)), Color(0, 0, 0, 0.5))
	PixelFont.draw_centered(self, hint, 960.0, 1031.0, 3.0, COLOR_MARBLE.darkened(0.1), INK)

# ── Input and actions (unchanged) ────────────────────────────

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_down"):
		_move_selection(1)
	elif event.is_action_pressed("ui_up"):
		_move_selection(-1)
	elif event.is_action_pressed("ui_accept"):
		_activate_selected()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _move_selection(delta: int) -> void:
	var prev: int = selected_item
	selected_item = (selected_item + delta + MENU_ITEMS.size()) % MENU_ITEMS.size()
	if selected_item == 1 and not has_save:
		selected_item = (selected_item + delta + MENU_ITEMS.size()) % MENU_ITEMS.size()
	if selected_item != prev:
		queue_redraw()

func prepare_session(session: Object, continuing: bool) -> void:
	"""Tell the map which world and level to open. Continuing opens the furthest world reached, on its furthest level.
	It used to open world 1 every time (the session starts on world 1), so a player who had finished world 1 had to beat
	its boss again just to see the world 2 map. A new game starts on world 1, level 1."""
	if session == null:
		return
	var world := 1
	var level := 1
	if continuing and save_manager:
		world = clampi(save_manager.get_max_world(), 1, Constants.WORLDS)
		level = clampi(save_manager.get_max_level(world), 1, Constants.LEVELS_PER_WORLD)
	session.selected_world = world
	session.selected_level = level

func _activate_selected() -> void:
	match selected_item:
		0:  # Nouvelle Partie
			if save_manager:
				save_manager.reset_save()
			prepare_session(get_node_or_null("/root/GameSession"), false)
			menu_new_game.emit()
			get_tree().change_scene_to_file("res://Scenes/overworld_map.tscn")
		1:  # Continuer
			if has_save:
				prepare_session(get_node_or_null("/root/GameSession"), true)
				menu_continue.emit()
				get_tree().change_scene_to_file("res://Scenes/overworld_map.tscn")
		2:  # Options
			menu_options.emit()
			get_tree().change_scene_to_file("res://Scenes/options_menu.tscn")
		3:  # Quitter
			get_tree().quit()

# Text metrics kept for the menu tests: the highlight used to be sized from the engine font.
func _menu_text_size(text: String, font_size: int) -> Vector2:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)

func _baseline_origin(top_left: Vector2, font_size: int) -> Vector2:
	"""draw_string() takes the BASELINE; the menu code works with the top-left corner of the text box."""
	return top_left + Vector2(0.0, ThemeDB.fallback_font.get_ascent(font_size))

func _draw_sea() -> void:
	"""Rows of sea that darken toward the bottom, with wave crests drifting sideways (lower rows faster)."""
	var row_h := PX * 5.0
	var rows := int((SCREEN.y - HORIZON) / row_h) + 1
	var water: Color = theme["water_dark"]
	for r in range(rows):
		var y := HORIZON + float(r) * row_h
		var shade := water.darkened(0.5 + 0.3 * float(r) / float(rows))
		draw_rect(Rect2(Vector2(0, y), Vector2(SCREEN.x, row_h)), shade if r % 2 == 0 else shade.darkened(0.1))
		for i in range(0, int(SCREEN.x), 160):
			var x := fposmod(float(i) + float(r) * 56.0 + float(_step) * PX * (1.0 + float(r % 3)), SCREEN.x + 64.0) - 64.0
			draw_rect(Rect2(Vector2(roundf(x / PX) * PX, y + PX * 2.0), Vector2(PX * 5.0, PX)), (theme["water_light"] as Color).darkened(0.4))
	draw_rect(Rect2(Vector2(0, HORIZON - PX), Vector2(SCREEN.x, PX)), (theme["water_light"] as Color).darkened(0.25))   # horizon line
