extends Node2D
class_name BonusItem

## Level bonus picked up by walking on it.
## ambrosia   : pale ice crystal worth points.
## gorgon_orb : violet "P" orb that turns every living enemy into stone.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const KINDS := ["ambrosia", "gorgon_orb"]
const AMBROSIA_POINTS := 500

const CRYSTAL := [
	"....II....",
	"...IWWI...",
	"..IWCWCI..",
	".IWCCWCCI.",
	"IWCCCWCCCI",
	"ICCCCWCCDI",
	".ICCCWCDI.",
	"..ICCWDI..",
	"...ICDI...",
	"....II....",
]
const ORB := [
	"...IIIIII...",
	"..IVVVVVVI..",
	".IVWWVVVVVI.",
	"IVWWVPPPPVVI",
	"IVVVVPVVPVVI",
	"IVVVVPPPPVVI",
	"IVVVVPVVVVVI",
	"IVVVVPVVVVVI",
	".IVVVVVVVVI.",
	"..IDVVVVDI..",
	"...IIIIII...",
]

var grid_pos: Vector2i
var kind: String = "ambrosia"
var collected: bool = false
var _time: float = 0.0

signal collected_signal(item)

func initialize(pos: Vector2i, item_kind: String, grid: GridManager) -> void:
	grid_pos = pos
	kind = item_kind if KINDS.has(item_kind) else "ambrosia"
	position = grid.grid_to_world(pos)
	z_index = Constants.LAYER_OBJECTS
	add_to_group("bonus_items")
	queue_redraw()

func _process(delta: float) -> void:
	# Pixel bob in two steps; redraw only when the step flips.
	var old_step := int(_time * 3.0)
	_time += delta
	if int(_time * 3.0) != old_step:
		queue_redraw()

func collect() -> void:
	if collected:
		return
	collected = true
	collected_signal.emit(self)
	if not is_inside_tree():
		return
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.6, 1.6), 0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)

func _draw() -> void:
	var bob := -PixelArt.PX if int(_time * 3.0) % 2 == 0 else 0.0
	var at := Vector2(0, bob)
	if kind == "gorgon_orb":
		PixelArt.draw(self, ORB, {"I": Color("2A1648"), "V": Color("8F5FD0"), "D": Color("4B2A7A"), "W": Color("D8C2F5"), "P": Color.WHITE}, at)
	else:
		PixelArt.draw(self, CRYSTAL, {"I": Color("5FA3BA"), "C": Color("BDE8F2"), "W": Color("F5FDFF"), "D": Color("8CC6D6")}, at)
