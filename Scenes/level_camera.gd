extends Camera2D
class_name LevelCamera

## Follows the hero across a level bigger than the screen. A level that fits (16x15) keeps the old fixed, centred view.
## The world keeps its origin: cell (0,0) is at PLAYFIELD_OFFSET_X / PLAYFIELD_OFFSET_Y whatever the level size.

const FOLLOW_SPEED := 8.0      # higher = tighter follow
const LOOK_AHEAD := 0.0

var target: Node2D
var level_rect := Rect2()      # the level in world pixels
var scrolls_x := false
var scrolls_y := false

func configure(cols: int, rows: int, follow: Node2D) -> void:
	"""Call once per level. Snaps to the hero, so the first frame is already correct."""
	target = follow
	level_rect = Rect2(Constants.PLAYFIELD_OFFSET_X, Constants.PLAYFIELD_OFFSET_Y, cols * Constants.TILE_SIZE, rows * Constants.TILE_SIZE)
	scrolls_x = level_rect.size.x > Constants.VIEWPORT_WIDTH
	scrolls_y = level_rect.size.y > Constants.VIEWPORT_HEIGHT
	position_smoothing_enabled = false
	global_position = wanted_position()
	reset_smoothing()

func wanted_position() -> Vector2:
	"""Where the camera centre should be: on the hero, but never showing beyond the level. An axis that fits the screen
	is not scrolled: the camera sits on the level's centre. For a normal 16x15 level that is (960, 540), the old view, and
	a level a bit wider than 16 cells but narrower than the screen is centred instead of running off the right edge."""
	var half := Vector2(Constants.VIEWPORT_WIDTH, Constants.VIEWPORT_HEIGHT) * 0.5
	var focus := target.global_position if is_instance_valid(target) else half
	var centre := level_rect.get_center()
	var x := centre.x
	var y := centre.y
	if scrolls_x:
		x = clampf(focus.x, level_rect.position.x + half.x, level_rect.end.x - half.x)
	if scrolls_y:
		y = clampf(focus.y, level_rect.position.y + half.y, level_rect.end.y - half.y)
	return Vector2(x, y)

func scrolls() -> bool:
	return scrolls_x or scrolls_y

func _process(delta: float) -> void:
	if not scrolls() or not is_instance_valid(target):
		return
	var goal := wanted_position()
	global_position = global_position.lerp(goal, clampf(delta * FOLLOW_SPEED, 0.0, 1.0))
