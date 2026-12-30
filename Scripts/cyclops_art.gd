extends Node2D

## Pixel-art Polyphemus: 28x28 art pixels at 6 px = 168 px, built from rectangles and stepped ellipses.
## Poses: idle (8-frame breathing loop, blink on frame 7), windup, lift, slam, throw, roar, hurt.
## phase_level (1..3) changes the iris colour, the brow and the sparks, so the boss looks angrier as it loses HP.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const PX := 6.0
const SIZE := 28
const FRAMES_PER_SECOND := 6.0
const BREATH := [0, 0, -1, -1, -1, -1, 0, 0]

const INK := Color("1A1418")
const HIDE := Color("8D563D")
const HIDE_D := Color("6B3F2C")
const ARMOR := Color("BD8151")
const ARMOR_L := Color("E0A56F")
const GOLD := Color("E5B85C")
const GOLD_L := Color("F7E08C")
const SKIN := Color("D9A577")
const SKIN_D := Color("B9825A")
const CREAM := Color("EAD0A0")
const EYE := Color("FFF6E0")
const TONGUE := Color("C4524B")
const WOOD := Color("A8743C")
const WOOD_L := Color("C9985C")
const DUST := Color("B9A27A")
const SPARK := Color("E25355")
const ROCK := Color("75604D")
const ROCK_L := Color("9A8068")
const ROCK_D := Color("4F4033")
const IRIS := {1: Color("F0B83A"), 2: Color("EE8A3A"), 3: Color("E25355")}

const BOULDER := [
	"..IIII..",
	".IRRRRI.",
	"IRLLRRRI",
	"IRLRRRDI",
	"IRRRRRDI",
	"IRRRRDDI",
	".IDDDDI.",
	"..IIII..",
]

const LEFT_HORN := [
	"I....",
	"ICI..",
	"ICCI.",
	".ICCI",
	"..III",
]
const RIGHT_HORN := [
	"....I",
	"..ICI",
	".ICCI",
	"ICCI.",
	"III..",
]

var boulder_only := false   # draw just the thrown boulder (used by the boss attack)
var pose := "idle"
var pose_time := 0.0
var pose_hold := 0.0   # seconds before the pose returns to idle; 0 = hold until another pose is set
var phase_level := 1
var look := Vector2i.ZERO
var _time := 0.0
var _frame := 0
var _o := Vector2.ZERO

static func draw_boulder(item: CanvasItem, center: Vector2) -> void:
	PixelArt.draw(item, BOULDER, {"I": INK, "R": ROCK, "L": ROCK_L, "D": ROCK_D}, center, 5.0)

func set_pose(new_pose: String, hold: float = 0.0) -> void:
	pose = new_pose
	pose_time = 0.0
	pose_hold = hold
	queue_redraw()

func set_look(direction: Vector2i) -> void:
	if direction != look:
		look = direction
		queue_redraw()

func set_phase_level(level: int) -> void:
	phase_level = clampi(level, 1, 3)
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	pose_time += delta
	if pose_hold > 0.0 and pose_time >= pose_hold:
		pose = "idle"
		pose_hold = 0.0
		queue_redraw()
	# 8 frames at 6 per second; redraw only when the frame flips.
	var frame := int(_time * FRAMES_PER_SECOND) % 8
	if frame != _frame:
		_frame = frame
		queue_redraw()

func _r(x: int, y: int, w: int, h: int, color: Color) -> void:
	PixelArt.rect(self, _o, x, y, w, h, color, PX)

func _sprite(rows: Array, x: int, y: int, palette: Dictionary) -> void:
	var size := Vector2((rows[0] as String).length(), rows.size())
	PixelArt.draw(self, rows, palette, _o + (Vector2(x, y) + size * 0.5) * PX, PX)

func _arm(x: int, y: int, w: int, h: int) -> void:
	_r(x - 1, y - 1, w + 2, h + 2, INK)
	_r(x, y, w, h, SKIN)
	_r(x + w - 1, y, 1, h, SKIN_D)

func _draw() -> void:
	if boulder_only:
		draw_boulder(self, Vector2.ZERO)
		return
	var y: int = BREATH[_frame] if pose == "idle" else 0   # whole-body vertical offset, in art pixels
	var lean := 0
	var club_dy := 0
	match pose:
		"stomp_windup":
			lean = _frame % 2
			club_dy = -2
			y = -1
		"throw_windup":
			lean = _frame % 2
		"raise":
			lean = _frame % 2
			club_dy = -3
			y = -1
		"roar":
			club_dy = -3
			y = -1 + (_frame % 2)
		"stomp":
			y = 2
			club_dy = 3
		"hurt":
			lean = 1 if _frame % 2 == 0 else -1
			club_dy = 1
	_o = Vector2(-SIZE, -SIZE) * PX * 0.5 + Vector2(lean, 0) * PX
	_draw_shadow()
	_draw_dust()
	_draw_legs()
	_draw_club(y + club_dy)
	_draw_torso(y)
	_draw_arms(y, club_dy)
	_draw_head(y)
	_draw_effects(y)

func _draw_shadow() -> void:
	var shade := Color(0.0, 0.0, 0.0, 0.22)
	_r(4, 27, 20, 1, shade)
	_r(7, 28, 14, 1, shade)

func _draw_legs() -> void:
	# Left leg and foot, then the right one (lifted before a stomp). Mirrored around x = 14.
	_r(7, 22, 5, 5, INK)
	_r(8, 22, 3, 4, HIDE)
	_r(6, 25, 7, 2, INK)
	_r(7, 25, 5, 1, HIDE_D)
	var lift := -2 if pose == "stomp_windup" else 0
	_r(16, 22 + lift, 5, 5, INK)
	_r(17, 22 + lift, 3, 4, HIDE)
	_r(15, 25 + lift, 7, 2, INK)
	_r(16, 25 + lift, 5, 1, HIDE_D)

func _draw_club(cy: int) -> void:
	_r(23, 9 + cy, 4, 12, INK)
	_r(24, 9 + cy, 2, 12, WOOD)
	_r(24, 9 + cy, 1, 12, WOOD_L)
	_r(22, 1 + cy, 6, 9, INK)
	_r(23, 2 + cy, 4, 7, WOOD)
	_r(23, 2 + cy, 1, 7, WOOD_L)
	_r(23, 8 + cy, 4, 1, HIDE_D)
	_r(25, 3 + cy, 1, 1, CREAM)
	_r(25, 6 + cy, 1, 1, CREAM)

func _draw_torso(y: int) -> void:
	PixelArt.outlined_ellipse(self, _o, 14, 17 + y, 10, 7, ARMOR, INK, PX)
	_r(10, 23 + y, 8, 1, HIDE)
	_r(8, 12 + y, 5, 1, ARMOR_L)
	_r(7, 13 + y, 2, 3, ARMOR_L)
	for i in range(6):
		_r(11 + i, 12 + i + y, 1, 1, HIDE_D)   # leather strap across the chest
	_r(6, 20 + y, 16, 2, GOLD)
	_r(13, 20 + y, 2, 2, GOLD_L)
	if phase_level >= 2:   # armour cracks as he gets hurt
		_r(17, 14 + y, 1, 1, INK)
		_r(18, 15 + y, 1, 1, INK)
		_r(18, 16 + y, 1, 1, INK)
	if phase_level >= 3:
		_r(9, 17 + y, 1, 1, INK)
		_r(8, 18 + y, 1, 1, INK)
		_r(8, 19 + y, 1, 1, INK)

func _draw_arms(y: int, club_dy: int) -> void:
	var sway := 1 if pose == "idle" and _frame >= 3 and _frame <= 5 else 0
	match pose:
		"throw_windup":
			_arm(1, 4 + y, 4, 9)
			draw_boulder(self, _o + Vector2(1.5, 0.5 + y) * PX)
		"throw":
			_arm(-3, 12 + y, 6, 4)
		"raise", "roar":
			_arm(1, 4 + y, 4, 9)
		"stomp":
			_arm(0, 15 + y, 4, 8)
		_:
			_arm(1, 13 + y + sway, 4, 8)
	_arm(22, 16 + y + club_dy, 5, 5)   # right hand on the club

func _draw_head(y: int) -> void:
	PixelArt.outlined_ellipse(self, _o, 14, 7 + y, 8, 6, SKIN, INK, PX)
	_sprite(LEFT_HORN, 4, y, {"I": INK, "C": CREAM})
	_sprite(RIGHT_HORN, 19, y, {"I": INK, "C": CREAM})
	var closed := pose == "hurt" or (pose == "idle" and _frame == 7)
	var wide := pose == "roar" or pose == "raise"
	if closed:
		_r(10, 7 + y, 8, 1, INK)
	else:
		var rx := 5.0 if wide else 4.0
		PixelArt.outlined_ellipse(self, _o, 14, 7 + y, rx, 3.0, EYE, INK, PX)
		var dx := clampi(look.x, -1, 1)
		var dy := clampi(look.y, -1, 1)
		PixelArt.ellipse(self, _o, 14 + dx, 7 + y + dy, 2, 2, IRIS[phase_level], PX)
		_r(13 + dx, 6 + y + dy, 2, 2, INK)
	# Brow: flat, then angry V, then a heavy V.
	var brow := INK if phase_level >= 3 else HIDE_D
	if phase_level == 1:
		_r(10, 2 + y, 8, 1, brow)
	else:
		_r(10, 2 + y, 4, 1, brow)
		_r(14, 2 + y, 4, 1, brow)
		_r(12, 3 + y, 2, 1, brow)
		_r(14, 3 + y, 2, 1, brow)
	if phase_level >= 3:
		_r(11, 3 + y, 1, 1, brow)
		_r(16, 3 + y, 1, 1, brow)
	# Mouth: shut line, open roar with teeth and tongue, wobbly when hurt.
	if pose == "roar" or pose == "raise":
		_r(10, 11 + y, 8, 2, INK)
		_r(11, 11 + y, 2, 1, EYE)
		_r(15, 11 + y, 2, 1, EYE)
		_r(12, 12 + y, 4, 1, TONGUE)
	elif pose == "hurt":
		_r(11, 11 + y, 6, 1, INK)
		_r(12, 12 + y, 4, 1, TONGUE)
	else:
		_r(12, 11 + y, 4, 1, INK)

func _draw_dust() -> void:
	"""Dust kicked up by the stomp, drawn under the body so it never covers an arm."""
	if pose != "stomp":
		return
	_r(1, 27, 4, 1, DUST)
	_r(0, 26, 2, 1, DUST)
	_r(23, 27, 4, 1, DUST)
	_r(26, 26, 2, 1, DUST)

func _draw_effects(y: int) -> void:
	if phase_level >= 3 and _frame % 2 == 0:
		_r(3, 2 + y, 1, 1, SPARK)
		_r(24, 3 + y, 1, 1, SPARK)
		_r(2, 6 + y, 1, 1, SPARK)
	if phase_level >= 2 and _frame % 4 == 1:
		_r(6, 0 + y, 1, 1, GOLD_L)   # glint on a horn

