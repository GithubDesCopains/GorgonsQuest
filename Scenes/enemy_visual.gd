extends Node2D

## Pixel-art living creatures for the Greek-mythology bestiary: 16x16 art pixels, 3 screen px each.
## Petrification is rendered separately by the shared statue scene.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const INK := Color("1A1418")
const CREAM := Color("F6E7C5")
const GOLD := Color("E5B85C")

var enemy_type: String = "noggle"
var moving := false
var phase := 0.0

# Shared legend: I ink, E eye white, P pupil, G gold, B body, D body shade, L body light, A accent, S/T wing and tail.
const NOGGLE := [
	"................",
	"..G..........G..",
	"..GG........GG..",
	"...IIIIIIIIII...",
	"..IBBBBBBBBBBI..",
	".IBBLLBBBBBBBBI.",
	".IBEEEBBBBEEEBI.",
	".IBEPEBBBBEPEBI.",
	".IBEEEBBBBEEEBI.",
	".IBBBBBBBBBBBBI.",
	".IBBBBIIIIBBBBI.",
	".IBBBBBBBBBBBBI.",
	".IDBBBBBBBBBBDI.",
	"..IDDDDDDDDDDI..",
	"...IIIIIIIIII...",
	"................",
]
const SCARAB := [
	"................",
	"...G........G...",
	"....G......G....",
	"...IIIIIIIIII...",
	"..IBBBBIIBBBBI..",
	".IBBBBBBIBBBBBI.",
	"IBEEBBBBIBBEEBBI",
	"IBEPBBBBIBBEPBBI",
	".IBBBBBBIBBBBBI.",
	"I.IBBBBBIBBBBI.I",
	"I.IBBBBBIBBBBI.I",
	".I.IDDDDIDDDI.I.",
	"..I.IIIIIIII.I..",
	"................",
	"................",
	"................",
]
const BULL := [
	"................",
	"G..............G",
	"GG............GG",
	".GG.IIIIIIII.GG.",
	"..GIBBBBBBBBIG..",
	"...IBBLLBBBBI...",
	"..IBEEBBBBEEBI..",
	"..IBEPBBBBEPBI..",
	"..IBBBBBBBBBBI..",
	"..IBBBIIIIBBBI..",
	"..IBBBIAAIBBBI..",
	"..IDBBBBBBBBDI..",
	"...IDDDDDDDDI...",
	"....IIIIIIII....",
	"................",
	"................",
]
const WRAITH := [
	"................",
	"....IIIIIIII....",
	"...IBBBBBBBBI...",
	"..IBBLLBBBBBBI..",
	"..IBBBBBBBBBBI..",
	"..IBEEBBBBEEBI..",
	"..IBEPBBBBEPBI..",
	"..IBBBBBBBBBBI..",
	"..IBBBBIIBBBBI..",
	".IBBBBBBBBBBBBI.",
	".IBBBBBBBBBBBBI.",
	".IDBBBBBBBBBBDI.",
	".IBDBIDBBIDBIBI.",
	"..I.I.IDDI.I.I..",
	"................",
	"................",
]
const FLAME_A := [
	"................",
	"......G..G......",
	"....G.GG.GG.G...",
	"....GGGGGGGGG...",
	"...IIIIIIIIII...",
	"..IBBBBBBBBBBI..",
	".IBBBBBBBBBBBBI.",
	".IBEEBBBBBBEEBI.",
	".IBEPBBBBBBEPBI.",
	".IBBBBBBBBBBBBI.",
	".IBBBAAAAAABBBI.",
	".IBBAAAAAAAABBI.",
	".IDBBAAAAAABBDI.",
	"..IDDDDDDDDDDI..",
	"...IIIIIIIIII...",
	"................",
]
const FLAME_B := [
	"................",
	"................",
	".....G...G......",
	"....GG.G.GG.G...",
	"....GGGGGGGGG...",
	"...IIIIIIIIII...",
	"..IBBBBBBBBBBI..",
	".IBBBBBBBBBBBBI.",
	".IBEEBBBBBBEEBI.",
	".IBEPBBBBBBEPBI.",
	".IBBBBBBBBBBBBI.",
	".IBBBAAAAAABBBI.",
	".IBBAAAAAAAABBI.",
	".IDBBAAAAAABBDI.",
	"..IDDDDDDDDDDI..",
	"...IIIIIIIIII...",
]
const PUSHER_A := [
	"................",
	"................",
	"....IIIIIIII....",
	"...IBBBBBBBBI...",
	"..IBBLLBBBBBBI..",
	"..IBEEBBBBEEBI..",
	"..IBEPBBBBEPBI..",
	"..IBBBBBBBBBBI..",
	".IBBBBIIIIBBBBI.",
	"IBBIBBBBBBBBIBBI",
	"IBBIDBBBBBBDIBBI",
	".IIIDBBBBBBDIII.",
	"....IDDDDDDI....",
	"....IBBI.IBBI...",
	"...IIIII.IIIII..",
	"................",
]
const PUSHER_B := [
	"................",
	"................",
	"....IIIIIIII....",
	"...IBBBBBBBBI...",
	"..IBBLLBBBBBBI..",
	"..IBEEBBBBEEBI..",
	"..IBEPBBBBEPBI..",
	"..IBBBBBBBBBBI..",
	".IBBBBIIIIBBBBI.",
	"IBBIBBBBBBBBIBBI",
	"IBBIDBBBBBBDIBBI",
	".III.DBBBBDI.III",
	"....IDDDDDDI....",
	"...IBBI..IBBI...",
	"..IIIII..IIIII..",
	"................",
]
# 8-frame cycles. Per frame: pose index into POSES, body bob (art pixels, negative = up), sideways shift of the
# rows above `split` (lean / sway) and of the rows from `split` down (feet, hem, legs).
const POSES := {
	"noggle": [NOGGLE],
	"wall_hugger": [SCARAB],
	"jumper_enemy": [BULL],
	"hades_shadow": [WRAITH],
	"flame_beast": [FLAME_A, FLAME_B],
	"pusher": [PUSHER_A, PUSHER_B],
}
const MOTION := {
	"noggle": {"seq": [0, 0, 0, 0, 0, 0, 0, 0], "bob": [0, -1, -1, 0, 0, -1, -1, 0], "top": [0, 1, 1, 0, 0, -1, -1, 0], "foot": [-1, 0, 1, 0, -1, 0, 1, 0], "split": 13},
	"wall_hugger": {"seq": [0, 0, 0, 0, 0, 0, 0, 0], "bob": [0, -1, 0, -1, 0, -1, 0, -1], "top": [0, 0, 0, 0, 0, 0, 0, 0], "foot": [-1, 0, 1, 0, -1, 0, 1, 0], "split": 9},
	"jumper_enemy": {"seq": [0, 0, 0, 0, 0, 0, 0, 0], "bob": [0, -1, -2, -1, 0, -1, -2, -1], "top": [0, 0, 1, 1, 0, 0, -1, -1], "foot": [0, 0, 0, 0, 0, 0, 0, 0], "split": 12},
	"hades_shadow": {"seq": [0, 0, 0, 0, 0, 0, 0, 0], "bob": [0, 0, -1, -1, -1, -1, 0, 0], "top": [0, 0, 0, 0, 0, 0, 0, 0], "foot": [-1, 0, 1, 1, 0, -1, -1, 0], "split": 12},
	"flame_beast": {"seq": [0, 0, 1, 1, 0, 1, 1, 0], "bob": [0, 0, -1, -1, 0, 0, -1, -1], "top": [0, 0, 0, 0, 0, 0, 0, 0], "foot": [0, 0, 0, 0, 0, 0, 0, 0], "split": 99},
	"pusher": {"seq": [0, 0, 1, 1, 0, 0, 1, 1], "bob": [0, -1, 0, -1, 0, -1, 0, -1], "top": [0, 0, 1, 1, 0, 0, -1, -1], "foot": [-1, 0, 1, 0, -1, 0, 1, 0], "split": 12},
}

func get_accent_color() -> Color:
	match enemy_type:
		"pusher": return Color("6FA3C7")
		"wall_hugger": return Color("D8A64E")
		"jumper", "jumper_enemy": return Color("B96D4D")
		"hades_shadow": return Color("9B7BC0")
		"flame_beast": return Color("F09B42")
		_: return Color("C66A5B")

func set_moving(value: bool) -> void:
	if moving == value:
		return
	moving = value
	queue_redraw()

func _process(delta: float) -> void:
	# 8 frames per cycle: 10 per second while moving, 4 while standing. Redraw only when the frame flips.
	var old_frame := int(phase)
	phase += delta * (10.0 if moving else 4.0)
	if int(phase) != old_frame:
		queue_redraw()

func _palette() -> Dictionary:
	var body := get_accent_color()
	var palette := {
		"I": INK, "E": CREAM, "P": INK, "G": GOLD,
		"B": body, "D": body.darkened(0.25), "L": body.lightened(0.35), "A": CREAM,
		"S": body.darkened(0.12), "T": body.darkened(0.25),
	}
	match enemy_type:
		"hades_shadow":
			palette["E"] = Color("E7D8FF")
			palette["P"] = Color("E7D8FF")
		"flame_beast":
			palette["A"] = Color("FFD878")
	# Last frame of the cycle: eyes closed (drawn in the shade colour).
	if _frame() == 7:
		palette["E"] = palette["D"]
		palette["P"] = palette["D"]
	return palette

func _key() -> String:
	match enemy_type:
		"jumper": return "jumper_enemy"
	return enemy_type if POSES.has(enemy_type) else "noggle"

func _frame() -> int:
	return int(phase) % 8

func _sprite() -> Array:
	var key := _key()
	var motion: Dictionary = MOTION[key]
	var frame := _frame()
	var rows: Array = POSES[key][motion["seq"][frame]]
	var split: int = motion["split"]
	rows = PixelArt.shift_rows(rows, 0, split, motion["top"][frame])
	return PixelArt.shift_rows(rows, split, rows.size(), motion["foot"][frame])

func _draw() -> void:
	var motion: Dictionary = MOTION[_key()]
	var hop: float = float(motion["bob"][_frame()]) * PixelArt.PX
	PixelArt.shadow(self, Vector2(0, 30), Vector2(21, 6))
	PixelArt.draw(self, _sprite(), _palette(), Vector2(0, hop))

