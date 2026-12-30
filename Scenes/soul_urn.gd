extends Node2D
class_name SoulUrn

## The collectible that ends a level (still called a soul urn in the level files and the code). Each world gives it a
## face of its own: an offering to the gods, a captive soul, a thunderbolt shard, Ariadne's thread.

var grid_pos: Vector2i
var collected: bool = false
var initial_y: float = 0.0
var world: int = 1

signal collected_signal(urn)

const PixelArt = preload("res://Scripts/pixel_art.gd")

# One entry per world. sprite: 12 columns of art pixels ('.' is empty); palette: one colour per letter used in it.
# name / plural: shown in the HUD and on the victory screen; done: the victory line.
const RELICS := {
	1: {   # Aegean isles: a terracotta amphora, the offering poured for the gods
		"name": "offrande", "plural": "Offrandes", "done": "Toutes les offrandes sont déposées !",
		"sprite": [
			"...IIIIII...", "...IRRRRI...", "....IDDI....", "..IIRRRRII..", ".IIRWRRRDII.", "I.IRWRRRDI.I",
			"I.IRRRRRDI.I", ".IIRRRRRDII.", "..IRRRRDDI..", "...IRRRDI...", "...IDDDDI...", "....IIII....",
		],
		"palette": {"I": Color("4A2410"), "R": Color("C8602A"), "D": Color("8A3A18"), "W": Color("F0A060")},
	},
	2: {   # Hades: a captive soul, a pale flame over the coin for Charon
		"name": "âme", "plural": "Âmes", "done": "Toutes les âmes sont libérées !",
		"sprite": [
			".....BB.....", "....BCCB....", "...BCWWCB...", "...BCWWCB...", "..BCCWWCCB..", "..BCCCCCCB..",
			"...BBCCBB...", "....BBBB....", "...IGGGGI...", "..IGYYYYGI..", "..IGGGGGGI..", "...IIIIII...",
		],
		"palette": {"B": Color("2A8A9A"), "C": Color("7FE0F0"), "W": Color("FFFFFF"), "I": Color("3A2A10"), "G": Color("B8860B"), "Y": Color("F0D060")},
	},
	3: {   # Olympus: a shard of Zeus's thunderbolt
		"name": "éclat de foudre", "plural": "Éclats de foudre", "done": "Tous les éclats de foudre sont réunis !",
		"sprite": [
			"......IIII..", ".....IYYYI..", "....IYYYI...", "...IYYYI....", "..IYWWYIII..", ".IYYWWYYYYI.",
			".IIIIYYYYYI.", ".....IYYYI..", "....IYYYI...", "....IYYI....", "...IYYI.....", "...III......",
		],
		"palette": {"I": Color("6A5410"), "Y": Color("F5D040"), "W": Color("FFFFFF")},
	},
	4: {   # the labyrinth: a ball of Ariadne's red thread
		"name": "pelote", "plural": "Pelotes", "done": "Tout le fil d'Ariane est retrouvé !",
		"sprite": [
			"....IIII....", "...IRRRRI...", "..IRWRRRRI..", ".IRWRDRRRRI.", ".IRRDRRRDRI.", ".IRDRRDRRRI.",
			".IRRRRRDRRI.", "..IRDRRRRI..", "...IDDDDI...", "....IIII....", ".RRRR.......",
		],
		"palette": {"I": Color("4A1010"), "R": Color("D03A3A"), "D": Color("8A2020"), "W": Color("FFB0A0")},
	},
}

static func relic(for_world: int) -> Dictionary:
	"""The relic of a world; a number outside 1..4 (custom levels, tests) gets the world 1 offering."""
	return RELICS.get(for_world, RELICS[1])

func _ready():
	z_index = Constants.LAYER_OBJECTS

func _draw() -> void:
	var look := relic(world)
	PixelArt.draw(self, look["sprite"], look["palette"], Vector2.ZERO, 4.0)

func initialize(pos: Vector2i):
	"""Initialize urn at grid position"""
	grid_pos = pos
	var main = get_node("/root/Main")
	world = int(main.world) if "world" in main else 1
	queue_redraw()
	var grid_manager = get_node("/root/Main/GameManager/GridManager")
	position = grid_manager.grid_to_world(grid_pos)
	initial_y = position.y
	
	# Start bobbing animation after position is set
	await get_tree().process_frame
	start_bobbing_animation()

func start_bobbing_animation():
	"""Gentle bobbing animation"""
	# Pixel bob: jumps between two rows instead of gliding.
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "position:y", initial_y - 4, 0.0)
	tween.tween_interval(0.5)
	tween.tween_property(self, "position:y", initial_y + 4, 0.0)
	tween.tween_interval(0.5)

func collect():
	"""Collect this urn"""
	if collected:
		return
	
	collected = true
	collected_signal.emit(self)
	
	# Stop any tweens
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)
	
	print("✨ Soul Urn collected!")

