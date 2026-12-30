extends Node2D

const CONTROLLER_INPUT = preload("res://Scripts/controller_input.gd")
const PixelArt = preload("res://Scripts/pixel_art.gd")
const WorldTheme = preload("res://Scripts/world_theme.gd")

## Overworld Map - Carte du Monde de Gorgon's Quest
## Une seule carte pour les quatre mondes, qui défile. Chaque monde est une bande de 14 x 4 cases posée à son altitude,
## les mondes se suivent de gauche à droite et sont reliés par des échelles. L'altitude suit l'histoire : on descend
## aux Enfers (monde 2), on remonte tout en haut vers l'Olympe (monde 3), puis on redescend dans le Labyrinthe (monde 4).
## Les couleurs d'un monde se fondent dans celles du suivant, le ciel s'éclaircit en haut et le sol s'assombrit en bas.

const TILE_SIZE := 80          # Taille d'une case sur la carte
const PX := 5.0                # un pixel d'art = 5 px écran, comme les sprites du jeu
const SCREEN := Vector2(1920, 1080)
const LOCKED_COLOR := Color("5A5870")
const BOSS_COLOR := Color("C04040")
const HERO_COLOR := Color("4A90E2")
const DONE_COLOR := Color("7EC8A4")
const INK := Color("1A1418")
const WOOD := Color("A8743C")
const WOOD_LIGHT := Color("C9985C")

# Chemin d'un monde, le même pour les quatre : 19 niveaux de puzzle + 1 boss (Constants.LEVELS_PER_WORLD).
# Il serpente de gauche à droite sur 4 rangées (la rangée 0 reste libre pour le nom du monde). Entrée = [col, row].
const LEVEL_PATH := [
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),     # Niveaux 1 à 4
	Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1),                     # Niveaux 5 à 7
	Vector2i(5, 2), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3),     # Niveaux 8 à 11
	Vector2i(7, 2), Vector2i(7, 1), Vector2i(8, 1), Vector2i(9, 1),     # Niveaux 12 à 15
	Vector2i(9, 2), Vector2i(10, 2), Vector2i(11, 2), Vector2i(12, 2),  # Niveaux 16 à 19
	Vector2i(13, 2),                                                    # Niveau 20 (Boss)
]

# Où chaque monde est posé : x avance de monde en monde, y est l'altitude (plus petit = plus haut).
const WORLD_ORIGINS := {
	1: Vector2(200, 1000),    # les îles de l'Égée : le niveau de la mer
	2: Vector2(1500, 1900),   # les Enfers : tout en bas
	3: Vector2(2800, 140),    # l'Olympe : tout en haut
	4: Vector2(4100, 1300),   # le Labyrinthe : sous terre, mais moins profond que les Enfers
}
const BAND_WIDTH := 14.0 * TILE_SIZE
const SURFACE_Y := 1080.0     # la surface : au-dessus le ciel s'éclaircit, en dessous le sol s'assombrit
const TRANSITION := "AAABAABABBABBB"   # tramage d'un monde vers le suivant : A = couleur du premier, B = du second
const STRIPE := 20.0
const HALF_TRANSITION := 140.0         # la moitié de TRANSITION.length() * STRIPE
const SHORT_NAMES := {1: "Égée", 2: "Enfers", 3: "Olympe", 4: "Labyrinthe"}
const CONNECTOR_LABELS := {1: "Descente aux Enfers", 2: "Ascension vers l'Olympe", 3: "Descente au Labyrinthe"}
const GAUGE_X := 90.0          # jauge d'altitude, à gauche de l'écran
const GAUGE_TOP := 260.0
const GAUGE_BOTTOM := 800.0
const ALT_MIN := 200.0         # un peu au-dessus de l'Olympe
const ALT_MAX := 2200.0        # un peu sous les Enfers

# Médaillon d'un niveau terminé : une couronne de laurier. Légende : G or, L clair.
const DONE_MARK := [
	"..GGGG..", ".G.LL.G.", "G.L..L.G", "GL....LG", "G.L..L.G", ".G.LL.G.", "..GGGG..",
]
# Crâne du boss. Légende : I contour, W os.
const SKULL := [
	"..IIIIII..", ".IWWWWWWI.", "IWWWWWWWWI", "IWIIWWIIWI", "IWIIWWIIWI", "IWWWIIWWWI", ".IWWWWWWI.", ".IWIWIWWI.", "..IIIIII..",
]
# Cadenas d'un niveau verrouillé.
const LOCK := [
	"..IIII..", ".I....I.", ".I....I.", "IIIIIIII", "IWWWWWWI", "IWWIIWWI", "IWWIIWWI", "IIIIIIII",
]

var save_manager: Node = null
var current_world: int = 1
var selected_index: int = 0   # Case actuellement mise en surbrillance
var max_unlocked: int = 1     # Dernier niveau accessible du monde affiché (1-based)
var theme: Dictionary = WorldTheme.for_world(1)
var _cam := Vector2.ZERO          # coin haut-gauche de ce que la carte montre, dans le plan des mondes
var _cam_target := Vector2.ZERO   # là où la caméra glisse (le monde affiché)
var _draw_cam := Vector2.ZERO     # la caméra arrondie au pixel, pour le dessin en cours
var _time := 0.0
var _step := 0

signal level_chosen(world: int, level: int)

func _ready() -> void:
	CONTROLLER_INPUT.configure()
	var session = get_node("/root/GameSession")
	current_world = clampi(session.selected_world, 1, Constants.WORLDS)
	theme = WorldTheme.for_world(current_world)
	save_manager = load("res://Scripts/save_manager.gd").new()
	add_child(save_manager)
	max_unlocked = save_manager.get_max_level(current_world)
	selected_index = clampi(max_unlocked - 1, 0, LEVEL_PATH.size() - 1)
	_cam = cam_for(current_world)
	_cam_target = _cam
	queue_redraw()

# ── Géographie ───────────────────────────────────────────────

static func world_origin(world: int) -> Vector2:
	return WORLD_ORIGINS[clampi(world, 1, Constants.WORLDS)]

static func level_pos(world: int, index: int) -> Vector2:
	"""Centre d'un niveau dans le plan des mondes (pas à l'écran : voir _to_screen)."""
	var cell: Vector2i = LEVEL_PATH[index]
	return world_origin(world) + Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE, TILE_SIZE) * 0.5

static func cam_for(world: int) -> Vector2:
	"""Coin haut-gauche de la vue qui centre le chemin du monde à l'écran (le chemin occupe la rangée 2 : y + 240)."""
	return world_origin(world) + Vector2(BAND_WIDTH * 0.5 - SCREEN.x * 0.5, 2.0 * TILE_SIZE - SCREEN.y * 0.5)

static func altitude_t(y: float) -> float:
	"""0 tout en haut (Olympe), 1 tout en bas (Enfers)."""
	return clampf((y - ALT_MIN) / (ALT_MAX - ALT_MIN), 0.0, 1.0)

static func world_at_x(x: float) -> int:
	"""Le monde dont la bande est la plus proche de cette abscisse du plan."""
	var best := 1
	var best_gap := 1.0e12
	for world in range(1, Constants.WORLDS + 1):
		var gap := absf(x - (world_origin(world).x + BAND_WIDTH * 0.5))
		if gap < best_gap:
			best_gap = gap
			best = world
	return best

func _to_screen(p: Vector2) -> Vector2:
	return p - _draw_cam

func _process(delta: float) -> void:
	# La caméra glisse vers le monde affiché. Le curseur rebondit et les particules avancent par paliers.
	_time += delta
	var moved := false
	if _cam.distance_to(_cam_target) > 0.5:
		_cam = _cam.lerp(_cam_target, clampf(delta * 5.0, 0.0, 1.0))
		moved = true
	elif _cam != _cam_target:
		_cam = _cam_target
		moved = true
	var step := int(_time * 3.0)
	if step != _step or moved:
		_step = step
		queue_redraw()

func _draw() -> void:
	_draw_cam = (_cam / PX).round() * PX   # tout est dessiné au pixel près, la carte défile sans trembler (Vector2.round)
	_draw_backdrop()
	_draw_world_bands()
	_draw_connectors()
	for world in range(1, Constants.WORLDS + 1):
		_draw_world_path(world)
	_draw_hero_cursor()
	_draw_title()
	_draw_altitude_gauge()
	_draw_footer()

# ── Fond : le ciel monte, le sol descend, les mondes se fondent ─

func _world_color(world: int, key: String) -> Color:
	return WorldTheme.for_world(world)[key]

func _backdrop_color(x: float, y: float) -> Color:
	"""Couleur du fond au point (x, y) du plan. Horizontalement : la couleur du monde le plus proche, avec une
	transition tramée vers le suivant autour de la jonction. Verticalement : plus clair vers le ciel, plus sombre sous terre."""
	var world := world_at_x(x)
	var base: Color = _world_color(world, "bg")
	var next_world := world
	var blend_x := 0.0
	for w in range(1, Constants.WORLDS):
		var join := world_origin(w).x + BAND_WIDTH + (world_origin(w + 1).x - world_origin(w).x - BAND_WIDTH) * 0.5
		if absf(x - join) < HALF_TRANSITION:
			world = w
			next_world = w + 1
			blend_x = (x - join + HALF_TRANSITION) / (HALF_TRANSITION * 2.0)
	if next_world != world:
		var index := clampi(int(blend_x * TRANSITION.length()), 0, TRANSITION.length() - 1)
		base = _world_color(world, "bg") if TRANSITION[index] == "A" else _world_color(next_world, "bg")
	var t := altitude_t(y)
	if y < SURFACE_Y:
		return base.lerp(Color("BFE2F5"), (1.0 - t) * 0.35)   # vers le ciel
	return base.lerp(Color(0.0, 0.0, 0.0), t * 0.45)          # sous terre

func _draw_backdrop() -> void:
	"""Le fond est une grille de grosses dalles de 40 px, chacune de la couleur du plan à cet endroit."""
	var cell := 40.0
	var first_x := floorf(_draw_cam.x / cell)
	var first_y := floorf(_draw_cam.y / cell)
	for gy in range(int(SCREEN.y / cell) + 2):
		for gx in range(int(SCREEN.x / cell) + 2):
			var wx := (first_x + gx) * cell
			var wy := (first_y + gy) * cell
			var color := _backdrop_color(wx + cell * 0.5, wy + cell * 0.5)
			if (int(first_x) + gx + int(first_y) + gy) % 2 == 0:
				color = color.lightened(0.04)
			draw_rect(Rect2(_to_screen(Vector2(wx, wy)), Vector2(cell, cell)), color)
	_draw_ambient()

func _draw_ambient() -> void:
	"""Les particules du monde le plus proche du centre de l'écran : scintillements, braises, nuages, poussière."""
	var kind: String = WorldTheme.for_world(world_at_x(_draw_cam.x + SCREEN.x * 0.5))["fx"]
	for i in range(28):
		var ux := fposmod(float(i) * 0.6180339, 1.0)
		var uy := fposmod(float(i) * 0.7548776 + 0.3, 1.0)
		var x := ux * SCREEN.x
		var y := uy * SCREEN.y
		var color := Color(1, 1, 1, 0.3)
		match kind:
			"embers":
				y = fposmod(y - float(_step) * 14.0, SCREEN.y)
				color = Color(1.0, 0.55 + 0.25 * uy, 0.2, 0.55)
			"clouds":
				x = fposmod(x + float(_step) * 10.0, SCREEN.x)
				color = Color(1, 1, 1, 0.3)
			"dust":
				y = fposmod(y + float(_step) * 6.0, SCREEN.y)
				x = fposmod(x + float(_step) * 8.0, SCREEN.x)
				color = Color(0.85, 0.75, 0.55, 0.22)
			_:
				color.a = 0.5 if (_step + i) % 4 == 0 else 0.0
		var at := (Vector2(x, y) / PX).round() * PX
		draw_rect(Rect2(at, Vector2(PX, PX) if kind != "clouds" else Vector2(PX * 4.0, PX)), color)

func _draw_world_bands() -> void:
	"""Chaque monde est posé sur une bande de sol : un bandeau dans la couleur de son sol, avec un liseré doré."""
	for world in range(1, Constants.WORLDS + 1):
		var origin := world_origin(world)
		var rect := Rect2(_to_screen(origin + Vector2(-30, TILE_SIZE - 20)), Vector2(BAND_WIDTH + 60, TILE_SIZE * 3.0 + 40))
		if rect.end.x < 0 or rect.position.x > SCREEN.x or rect.end.y < 0 or rect.position.y > SCREEN.y:
			continue
		var theme_w := WorldTheme.for_world(world)
		draw_rect(rect.grow(PX), INK)
		draw_rect(rect, (theme_w["b_sea"] as Color).darkened(0.1))
		draw_rect(rect, theme_w["b_trim"], false, 4.0)


# ── Liaisons entre mondes : un chemin et une échelle ─────────

static func connector_ends(from_world: int) -> Array:
	"""Les deux extrémités (dans le plan) de la liaison du monde `from_world` vers le suivant : la case du boss, puis la
	case de départ du monde suivant."""
	return [level_pos(from_world, LEVEL_PATH.size() - 1), level_pos(from_world + 1, 0)]

func _connector_open(from_world: int) -> bool:
	"""La liaison est praticable quand le boss du monde de départ est battu (le monde suivant est alors ouvert)."""
	return furthest_world() > from_world

func _draw_connectors() -> void:
	for from_world in range(1, Constants.WORLDS):
		var ends := connector_ends(from_world)
		var a: Vector2 = _to_screen(ends[0])
		var b: Vector2 = _to_screen(ends[1])
		var open := _connector_open(from_world)
		var ladder_x := a.x + TILE_SIZE * 1.4   # on sort du boss par la droite, puis on monte ou on descend, puis on entre
		var knee_a := Vector2(ladder_x, a.y)
		var knee_b := Vector2(ladder_x, b.y)
		var path_color: Color = _world_color(from_world, "b_column") if open else LOCKED_COLOR.darkened(0.3)
		_draw_pixel_line(a, knee_a, path_color)
		_draw_ladder(knee_a, knee_b, open)
		_draw_pixel_line(knee_b, b - Vector2(TILE_SIZE * 0.5, 0), path_color)
		_draw_connector_label(from_world, (knee_a + knee_b) * 0.5, open)

func _draw_pixel_line(a: Vector2, b: Vector2, color: Color) -> void:
	var steps := maxi(int(a.distance_to(b) / 12.0), 1)
	for s in range(steps + 1):
		var p := (a.lerp(b, float(s) / float(steps)) / PX).round() * PX
		draw_rect(Rect2(p - Vector2(PX, PX), Vector2(PX, PX) * 2.0), INK)
	for s in range(steps + 1):
		var p := (a.lerp(b, float(s) / float(steps)) / PX).round() * PX
		draw_rect(Rect2(p - Vector2(PX, PX) * 0.5, Vector2(PX, PX)), color)

func _draw_ladder(top: Vector2, bottom: Vector2, open: bool) -> void:
	"""Une échelle de bois verticale entre deux altitudes : deux montants et un barreau tous les 30 px. Sombre si fermée."""
	var upper := top if top.y < bottom.y else bottom
	var lower := bottom if top.y < bottom.y else top
	var wood := WOOD if open else WOOD.darkened(0.55)
	var light := WOOD_LIGHT if open else WOOD.darkened(0.35)
	var width := 22.0
	var left_x := upper.x - width * 0.5
	var height := lower.y - upper.y
	if height <= 0.0 or upper.x < -60 or upper.x > SCREEN.x + 60:
		return
	for rail_x in [left_x, left_x + width - PX]:
		draw_rect(Rect2(Vector2(rail_x - PX * 0.5, upper.y), Vector2(PX * 2.0, height)), INK)
		draw_rect(Rect2(Vector2(rail_x, upper.y), Vector2(PX, height)), wood)
	var y := upper.y + 15.0
	while y < lower.y:
		var rung_y: float = roundf(y / PX) * PX
		draw_rect(Rect2(Vector2(left_x, rung_y - PX), Vector2(width, PX * 2.0)), INK)
		draw_rect(Rect2(Vector2(left_x, rung_y - PX * 0.5), Vector2(width, PX)), light)
		y += 30.0

func _draw_connector_label(from_world: int, at: Vector2, open: bool) -> void:
	var font := ThemeDB.fallback_font
	var label: String = CONNECTOR_LABELS[from_world]
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var origin := at + Vector2(PX * 7.0, 0.0)
	if origin.x + w < 0 or origin.x > SCREEN.x or origin.y < -40 or origin.y > SCREEN.y + 40:
		return
	var color := Color("F0E8D8") if open else Color(1, 1, 1, 0.4)
	draw_string(font, origin + Vector2(2, 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)
	draw_string(font, origin, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, color)


# ── Chemin et niveaux d'un monde ─────────────────────────────

func world_unlocked_levels(world: int) -> int:
	"""Combien de niveaux de ce monde sont ouverts : 0 pour un monde fermé, sinon la progression sauvegardée."""
	if save_manager == null:
		return 1 if world == 1 else 0
	if world > furthest_world():
		return 0
	return clampi(save_manager.get_max_level(world), 1, LEVEL_PATH.size())

func _on_screen(p: Vector2) -> bool:
	return p.x > -80.0 and p.x < SCREEN.x + 80.0 and p.y > -80.0 and p.y < SCREEN.y + 80.0

func _draw_world_path(world: int) -> void:
	var unlocked := world_unlocked_levels(world)
	var path_open: Color = _world_color(world, "b_column")
	for i in range(LEVEL_PATH.size() - 1):
		var a: Vector2 = _to_screen(level_pos(world, i))
		var b: Vector2 = _to_screen(level_pos(world, i + 1))
		if not _on_screen(a) and not _on_screen(b):
			continue
		_draw_pixel_line(a, b, path_open if (i + 1) < unlocked else LOCKED_COLOR.darkened(0.3))
	for i in range(LEVEL_PATH.size()):
		var center: Vector2 = _to_screen(level_pos(world, i))
		if _on_screen(center):
			_draw_level_tile(world, i, center, unlocked)

func _draw_level_tile(world: int, i: int, center: Vector2, unlocked: int) -> void:
	var level_num: int = i + 1
	var is_boss: bool = level_num == Constants.BOSS_LEVEL
	var is_done: bool = level_num < unlocked
	var is_locked: bool = level_num > unlocked
	var half := 34.0 if is_boss else 28.0
	var fill: Color = _world_color(world, "ground")
	if is_done:
		fill = DONE_COLOR
	elif is_locked:
		fill = LOCKED_COLOR
	if is_boss:
		fill = LOCKED_COLOR if is_locked else BOSS_COLOR
	var rect := Rect2(center - Vector2(half, half), Vector2(half, half) * 2.0)
	draw_rect(rect.grow(PX), INK)
	draw_rect(rect, fill)
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, PX)), fill.lightened(0.3))
	draw_rect(Rect2(rect.position + Vector2(0, rect.size.y - PX), Vector2(rect.size.x, PX)), fill.darkened(0.3))
	if world == current_world and i == selected_index:
		var pulse := PX if _step % 2 == 0 else PX * 2.0
		draw_rect(rect.grow(PX + pulse), Color.WHITE, false, PX * 0.6)
	if is_locked:
		PixelArt.draw(self, LOCK, {"I": INK, "W": Color("8A88A0")}, center, 5.0 if is_boss else 4.0)
	elif is_boss:
		PixelArt.draw(self, SKULL, {"I": INK, "W": Color("F0E8D8")}, center, 4.0)
	elif is_done:
		PixelArt.draw(self, DONE_MARK, {"G": Color("E5B85C"), "L": Color("FFF3C0")}, center, 5.0)
	else:
		_draw_number(center, str(level_num), INK if fill.get_luminance() > 0.6 else Color.WHITE)

func _draw_number(center: Vector2, label: String, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	var origin := center + Vector2(-w * 0.5, 11.0)
	var shadow := INK if color.get_luminance() > 0.5 else Color(1, 1, 1, 0.45)
	draw_string(font, origin + Vector2(2, 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, shadow)
	draw_string(font, origin, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, color)

func cursor_side(index: int) -> Vector2i:
	"""Le côté de la case choisie où poser la flèche : le premier côté (haut, bas, droite, gauche) qui ne touche pas une
	autre case du chemin, pour qu'elle ne cache jamais une case voisine."""
	var cell: Vector2i = LEVEL_PATH[index]
	for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT]:
		if not LEVEL_PATH.has(cell + side):
			return side
	return Vector2i.UP

func _draw_hero_cursor() -> void:
	# Une flèche en pixels qui pointe vers la case choisie, et recule d'un cran sur deux.
	var side := cursor_side(selected_index)
	var away := PX if _step % 2 == 0 else 0.0
	var at := _to_screen(level_pos(current_world, selected_index)) + Vector2(side) * (56.0 + away)
	var turn := {Vector2i.UP: 0.0, Vector2i.DOWN: PI, Vector2i.RIGHT: PI * 0.5, Vector2i.LEFT: -PI * 0.5}
	draw_set_transform(at, turn[side], Vector2.ONE)
	for row in range(4):
		var half_width := float(3 - row)
		draw_rect(Rect2(Vector2(-half_width * PX - PX * 0.5, row * PX - 3.0 * PX), Vector2(half_width * PX * 2.0 + PX, PX)), INK)
	for row in range(3):
		var half_width := float(2 - row)
		draw_rect(Rect2(Vector2(-half_width * PX - PX * 0.5, row * PX - 2.5 * PX), Vector2(half_width * PX * 2.0 + PX, PX)), HERO_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ── Titre, altitude, aide ────────────────────────────────────

func _draw_title() -> void:
	var font := ThemeDB.fallback_font
	var title: String = theme["name"]
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	var origin := Vector2(960.0 - width * 0.5, 100.0)
	# Un bandeau sombre derrière le titre : lisible aussi sur le ciel clair de l'Olympe.
	draw_rect(Rect2(Vector2(960.0 - width * 0.5 - 90.0, 50.0), Vector2(width + 180.0, 110.0)), Color(0, 0, 0, 0.45))
	draw_string(font, origin + Vector2(3, 3), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, INK)
	draw_string(font, origin, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, theme["b_trim"])
	var progress := "Niveau %d / %d" % [mini(max_unlocked, LEVEL_PATH.size()), LEVEL_PATH.size()]
	var pw := font.get_string_size(progress, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(font, Vector2(960.0 - pw * 0.5, 140.0), progress, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, theme["b_light"])
	var reach := width * 0.5 + 56.0
	_draw_world_arrow("◄", Vector2(960.0 - reach, 100.0), current_world > 1)
	_draw_world_arrow("►", Vector2(960.0 + reach - 30.0, 100.0), current_world < furthest_world())

func _draw_world_arrow(glyph: String, origin: Vector2, available: bool) -> void:
	var font := ThemeDB.fallback_font
	var color: Color = theme["b_trim"] if available else Color(1, 1, 1, 0.18)
	draw_string(font, origin + Vector2(2, 2), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, INK)
	draw_string(font, origin, glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, color)

func _draw_altitude_gauge() -> void:
	"""Une jauge à gauche : les quatre mondes à leur altitude, avec un repère plus gros sur celui où l'on se trouve. Elle
	montre d'un coup d'œil qu'on descend aux Enfers, qu'on remonte à l'Olympe, puis qu'on redescend dans le Labyrinthe."""
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2(GAUGE_X - 14.0, GAUGE_TOP - 30.0), Vector2(190.0, GAUGE_BOTTOM - GAUGE_TOP + 60.0)), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(Vector2(GAUGE_X, GAUGE_TOP), Vector2(PX, GAUGE_BOTTOM - GAUGE_TOP)), Color(1, 1, 1, 0.5))
	var sea_y: float = lerpf(GAUGE_TOP, GAUGE_BOTTOM, altitude_t(SURFACE_Y))
	draw_rect(Rect2(Vector2(GAUGE_X - PX, sea_y), Vector2(PX * 3.0, PX)), Color("F0E8D8"))
	for world in range(1, Constants.WORLDS + 1):
		var y: float = lerpf(GAUGE_TOP, GAUGE_BOTTOM, altitude_t(world_origin(world).y + TILE_SIZE * 2.5))
		var here: bool = world == current_world
		var reached: bool = world <= furthest_world()
		var tint: Color = WorldTheme.for_world(world)["b_trim"] if reached else LOCKED_COLOR
		var size: float = PX * 3.0 if here else PX * 2.0
		var marker := Rect2(Vector2(GAUGE_X + PX * 0.5 - size * 0.5, y - size * 0.5), Vector2(size, size))
		draw_rect(marker.grow(PX), INK)
		draw_rect(marker, tint)
		var alpha := 1.0 if here else (0.6 if reached else 0.3)
		draw_string(font, Vector2(GAUGE_X + 28.0, y + 8.0), "%d  %s" % [world, SHORT_NAMES[world]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, alpha))

func _draw_footer() -> void:
	var font := ThemeDB.fallback_font
	var hint := "Flèches : niveau     Entrée : jouer     Page ↑ / Page ↓ (ou L1 / R1) : changer de monde     Échap : titre"
	var w := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var origin := Vector2(960.0 - w * 0.5, 1040.0)
	draw_rect(Rect2(Vector2(960.0 - w * 0.5 - 20.0, 1012.0), Vector2(w + 40.0, 40.0)), Color(0, 0, 0, 0.45))
	draw_string(font, origin + Vector2(2, 2), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	draw_string(font, origin, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("F0E8D8"))


# ── Navigation ───────────────────────────────────────────────

func furthest_world() -> int:
	"""Le dernier monde que le héros peut visiter : le plus avancé de la sauvegarde."""
	return clampi(save_manager.get_max_world(), 1, Constants.WORLDS) if save_manager else 1

func change_world(delta: int) -> bool:
	"""Passe au monde précédent (-1) ou suivant (+1) s'il est ouvert. La caméra glisse vers lui. Renvoie true si ça a changé."""
	var target := clampi(current_world + delta, 1, furthest_world())
	if target == current_world:
		return false
	current_world = target
	theme = WorldTheme.for_world(current_world)
	max_unlocked = save_manager.get_max_level(current_world) if save_manager else 1
	selected_index = clampi(max_unlocked - 1, 0, LEVEL_PATH.size() - 1)
	_cam_target = cam_for(current_world)
	var session = get_node_or_null("/root/GameSession") if is_inside_tree() else null
	if session:
		session.selected_world = current_world   # revenir d'un niveau (ou du titre) rouvre ce monde
	queue_redraw()
	return true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_page_up"):
		change_world(-1)
	elif event.is_action_pressed("ui_page_down"):
		change_world(1)
	elif event.is_action_pressed("ui_right"):
		_move_cursor(1)
	elif event.is_action_pressed("ui_left"):
		_move_cursor(-1)
	elif event.is_action_pressed("ui_up"):
		_move_cursor(-1)
	elif event.is_action_pressed("ui_down"):
		_move_cursor(1)
	elif event.is_action_pressed("ui_accept"):
		_select_level()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://Scenes/title_screen.tscn")

func _move_cursor(delta: int) -> void:
	var new_idx := clampi(selected_index + delta, 0, min(max_unlocked - 1, LEVEL_PATH.size() - 1))
	if new_idx != selected_index:
		selected_index = new_idx
		queue_redraw()

func _select_level() -> void:
	var level_num := selected_index + 1
	if level_num > max_unlocked:
		return
	print("Overworld: launching World %d Level %d" % [current_world, level_num])
	var session = get_node("/root/GameSession")
	session.selected_world = current_world
	session.selected_level = level_num
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

# ── API publique ─────────────────────────────────────────────

func unlock_next_level() -> void:
	"""Appelée après victoire pour débloquer le niveau suivant avec animation"""
	if max_unlocked < LEVEL_PATH.size():
		max_unlocked += 1
		selected_index = max_unlocked - 1
		if is_inside_tree():
			var tween := create_tween()
			tween.tween_method(_flash_new_node.bind(selected_index), 0.0, 1.0, 0.8)
			tween.tween_callback(queue_redraw)
	queue_redraw()

func _flash_new_node(_t: float, _idx: int) -> void:
	queue_redraw()

func refresh_from_save() -> void:
	"""Recharge la progression depuis SaveManager"""
	if save_manager:
		max_unlocked = save_manager.get_max_level(current_world)
	selected_index = clampi(max_unlocked - 1, 0, LEVEL_PATH.size() - 1)
	queue_redraw()

func _node_center(index: int) -> Vector2:
	"""Centre d'un niveau du monde affiché, dans le plan des mondes (utilisé par les tests)."""
	return level_pos(current_world, index)

