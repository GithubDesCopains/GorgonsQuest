extends Node2D

## Lightweight pixel-art VFX drawn procedurally; nodes self-delete after lifetime.
## Everything is square 6 px "pixels" that vanish in steps, so it matches the sprites.

const GOLD := Color("F4D36C")
const GAZE := Color("B5EF9B")
const MARBLE := Color("D9E0DC")
const WATER := Color("9BE3E5")
const PX := 6.0

var effect_kind: String = "impact"
var lifetime := 0.42
var age := 0.0
var direction := Vector2.RIGHT
var seed_value := 1

static func spawn(parent: Node, world_position: Vector2, kind: String, facing: Vector2 = Vector2.RIGHT) -> Node2D:
	if not is_instance_valid(parent):
		return null
	var effect := Node2D.new()
	effect.set_script(load("res://Scenes/game_vfx.gd"))
	effect.effect_kind = kind
	effect.lifetime = lifetime_for(kind)
	effect.direction = facing.normalized() if facing != Vector2.ZERO else Vector2.RIGHT
	effect.position = world_position
	parent.add_child(effect)
	effect.z_index = Constants.LAYER_EFFECTS
	return effect

func _ready() -> void:
	lifetime = lifetime_for(effect_kind)
	seed_value = int(abs(position.x * 31.0 + position.y * 17.0))
	queue_redraw()

static func lifetime_for(kind: String) -> float:
	match kind:
		"gaze": return 0.24
		"petrify": return 0.48
		"shatter": return 0.5
		"splash", "bridge": return 0.58
		_: return 0.32

func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var progress := clampf(age / lifetime, 0.0, 1.0)
	match effect_kind:
		"gaze": _draw_gaze(progress)
		"petrify": _draw_petrify(progress)
		"shatter": _draw_shards(progress)
		"splash", "bridge": _draw_splash(progress)
		_: _draw_impact(progress)

func _dot(at: Vector2, color: Color, size: float = PX) -> void:
	"""One square art pixel, snapped to the 6 px grid."""
	var snapped_at := (at / PX).round() * PX
	draw_rect(Rect2(snapped_at - Vector2(size, size) * 0.5, Vector2(size, size)), color)

func _draw_gaze(progress: float) -> void:
	var alpha := 1.0 - progress
	var length := 12.0 + progress * 28.0
	for i in range(int(length / PX) + 1):
		_dot(-direction * (float(i) * PX - 12.0), Color(GAZE, alpha))
	_dot(direction * 12.0, Color(GOLD, alpha), PX * 1.5)

func _draw_impact(progress: float) -> void:
	var alpha := 1.0 - progress
	var radius := 6.0 + progress * 22.0
	for i in range(8):
		var angle := float(i) * PI * 0.25 + 0.4
		_dot(Vector2(cos(angle), sin(angle)) * radius, Color(GOLD, alpha))

func _draw_petrify(progress: float) -> void:
	var alpha := 1.0 - progress
	var radius := 17.0 + progress * 18.0
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var ray := Vector2(cos(angle), sin(angle))
		_dot(ray * radius, Color(GAZE, alpha * 0.8))
		_dot(ray * (radius - 12.0), Color(MARBLE, alpha))

func _draw_shards(progress: float) -> void:
	var alpha := 1.0 - progress
	for i in range(8):
		var angle := TAU * float(i) / 8.0 + float(seed_value % 17) * 0.03
		var travel := 8.0 + progress * (20.0 + float(i % 3) * 5.0)
		_dot(Vector2(cos(angle), sin(angle)) * travel, Color(MARBLE, alpha), PX if i % 2 == 0 else PX * 0.5)

func _draw_splash(progress: float) -> void:
	var alpha := 1.0 - progress
	var radius := 8.0 + progress * 32.0
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		_dot(Vector2(cos(angle), sin(angle) * 0.6) * radius, Color(WATER, alpha))
	for side in [-1.0, 1.0]:
		_dot(Vector2(side * (12.0 + progress * 18.0), -8.0 - progress * 7.0), Color(WATER, alpha))
