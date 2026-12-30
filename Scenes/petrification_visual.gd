extends Node2D
class_name PetrificationVisual

## One shared pixel-art marble statue for every petrifiable creature.

const PixelArt = preload("res://Scripts/pixel_art.gd")

const MARBLE_LIGHT := Color("E5E5D8")
const MARBLE := Color("AEB8B8")
const MARBLE_DARK := Color("626D70")
const GLOW := Color("E9FFF0")

const STATUE := [
	"................",
	"....DDDDDDDD....",
	"...DLLLLLLLLD...",
	"..DLLLLLLLLLLD..",
	"..DLLDDLLDDLLD..",
	"..DLLLLLLLLLLD..",
	"..DLLLLDDLLLLD..",
	"..DMMMMMMMMMMD..",
	"..DMMLMMMMLMMD..",
	"..DMMLMMMMLMMD..",
	"..DMMMMMMMMMMD..",
	"...DMMMMMMMMD...",
	"..DDDDDDDDDDDD..",
	".DLLLLLLLLLLLLD.",
	".DDDDDDDDDDDDDD.",
	"................",
]
const CRACKS := [
	"................",
	"................",
	"................",
	"................",
	"....C...........",
	"....CC.....C....",
	".....C....CC....",
	"................",
	"................",
	"......C.........",
	".....CC.........",
	"................",
	"................",
	"................",
	"................",
	"................",
]

var transition_progress: float = 0.0:
	set(value):
		transition_progress = clampf(value, 0.0, 1.0)
		queue_redraw()
var warning_visible := false
var warning_phase := 0.0

func set_warning_visible(value: bool) -> void:
	warning_visible = value
	queue_redraw()

func _process(delta: float) -> void:
	if warning_visible:
		warning_phase += delta
		queue_redraw()

func _draw() -> void:
	var t := transition_progress
	var stone := MARBLE_LIGHT.lerp(MARBLE, t)
	var palette := {"L": MARBLE_LIGHT, "M": stone, "D": MARBLE_DARK}
	PixelArt.draw(self, STATUE, palette, Vector2.ZERO)
	# Cracks appear as petrification finishes.
	if t > 0.35:
		PixelArt.draw(self, CRACKS, {"C": MARBLE_DARK}, Vector2.ZERO)
	# Square halo that shrinks away while the stone sets.
	if t < 1.0:
		var glow := GLOW
		glow.a = (1.0 - t) * 0.75
		draw_rect(Rect2(Vector2(-30, -30), Vector2(60, 60)), glow, false, 3.0)
	if warning_visible:
		# Countdown warning: blinking red pips above the statue, blocky on/off.
		var on := int(warning_phase * 6.0) % 2 == 0
		if on:
			for i in range(3):
				draw_rect(Rect2(Vector2(-12.0 + i * 9.0, -40.0), Vector2(6, 6)), Color("D94B46"))
