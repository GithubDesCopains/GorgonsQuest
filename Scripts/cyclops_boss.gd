extends PuzzleBoss
class_name CyclopsBoss

## Polyphemus, in three phases (one per third of his health):
##   phase 1: telegraphed stomp, then a boulder lobbed at the predicted player cell;
##   phase 2: adds a shockwave that sweeps a whole row or column of the arena;
##   phase 3: stomps hit a plus shape, adds a rockfall on several cells, attacks come faster.
## He roars when he enters a new phase. Every telegraph blinks on the cells it will hit.

const GameVFX = preload("res://Scenes/game_vfx.gd")
const CYCLOPS_ART = preload("res://Scripts/cyclops_art.gd")

@export var attack_interval: float = 2.4
@export var stomp_telegraph_time: float = 0.65
@export var boulder_telegraph_time: float = 0.8
@export var wave_telegraph_time: float = 1.0
@export var rockfall_telegraph_time: float = 1.0
@export var boulder_speed: float = 5.0

const PHASE_ATTACKS := {
	1: ["stomp", "boulder"],
	2: ["stomp", "boulder", "shockwave", "stride"],
	3: ["stomp", "shockwave", "boulder", "rockfall", "stride", "shockwave", "stride"],
}
# Who he calls in. Phase 1 keeps the minion the level asks for; later phases bring enemies that behave differently:
# the pusher shoves the statues the hero makes (so they cannot be kept as ammunition), the wall hugger runs round the
# arena rim and cannot be petrified, the jumper leaps at the hero.
const PHASE_MINIONS := {
	2: ["pusher", "noggle"],
	3: ["jumper", "wall_hugger", "pusher"],
}
const MAX_LIVING_MINIONS := {1: 3, 2: 4, 3: 5}   # stone statues do not count: they are the hero's ammunition
const STRIDE_MIN := 2
const STRIDE_MAX := 4
const STRIDE_SECONDS := 0.55
const NO_CELL := Vector2i(-9999, -9999)
const PHASE_INTERVAL_FACTOR := {1: 1.0, 2: 0.85, 3: 0.7}   # waiting time between two attacks
const PHASE_SPAWN_FACTOR := {1: 1.0, 2: 0.8, 3: 0.6}       # waiting time between two minions
const ROAR_SECONDS := 1.0
const ROCKFALL_EXTRA_CELLS := 3

var grid_manager: GridManager
var art                      # pixel-art node (cyclops_art.gd); untyped because it is a plain script
var attack_timer: float = 0.0
var attack_phase: String = "idle"
var attack_target: Vector2i = Vector2i(-1, -1)
var attack_cells: Array = []
var attack_timer_remaining: float = 0.0
var attack_count: int = 0
var attack_visuals: Array = []
var _base_spawn_interval: float = 3.0
var _base_minion_type: String = "noggle"
var _summon_count := 0

signal attack_telegraphed(kind: String, target: Vector2i)
signal attack_resolved(kind: String, target: Vector2i, hit_player: bool)
signal phase_changed(level: int)

func _ready():
	super._ready()
	var main_scene = SceneLookup.main_scene(self)
	var gm = main_scene.get_node_or_null("GameManager") if main_scene else null
	grid_manager = gm.get_node_or_null("GridManager") if gm else null
	_apply_phase()

func configure(name: String = "Polyphemus", hp: int = 3, summon_type: String = "noggle", interval: float = 3.0):
	super.configure(name, hp, summon_type, interval)
	_base_spawn_interval = minion_spawn_interval
	_base_minion_type = summon_type
	_apply_phase()

func phase_level() -> int:
	"""1 at full health, 2 after losing a third, 3 after losing two thirds."""
	return 1 + mini(2, int(3.0 * float(max_health - health) / float(maxi(1, max_health))))

func attack_kind_for(phase_index: int) -> String:
	var kinds: Array = PHASE_ATTACKS[phase_level()]
	return kinds[phase_index % kinds.size()]

func _apply_phase() -> void:
	var level := phase_level()
	minion_spawn_interval = maxf(1.0, _base_spawn_interval * PHASE_SPAWN_FACTOR[level])
	if art != null and is_instance_valid(art):
		art.set_phase_level(level)

func _set_art_pose(pose: String, hold: float = 0.0) -> void:
	if art != null and is_instance_valid(art):
		art.set_pose(pose, hold)

func _arena() -> Rect2i:
	return game_manager.boss_arena_rect if is_instance_valid(game_manager) else Rect2i()

func _process(delta: float):
	super._process(delta)
	if defeated or not is_instance_valid(game_manager) or not is_instance_valid(game_manager.player):
		return
	_face_player()
	if attack_phase == "idle":
		attack_timer += delta
		if attack_timer >= attack_interval * PHASE_INTERVAL_FACTOR[phase_level()]:
			attack_timer = 0.0
			begin_next_attack(game_manager.player.current_grid_pos, game_manager.player.current_direction, attack_count)
	else:
		attack_timer_remaining -= delta
		if attack_timer_remaining <= 0.0:
			resolve_attack(game_manager.player.current_grid_pos)

func _face_player() -> void:
	if art == null or not is_instance_valid(art):
		return
	var delta_cells: Vector2i = game_manager.player.current_grid_pos - boss_grid_position()
	art.set_look(Vector2i(signi(delta_cells.x), signi(delta_cells.y)))

func boss_grid_position() -> Vector2i:
	if is_instance_valid(game_manager) and is_instance_valid(game_manager.grid_manager):
		return game_manager.grid_manager.world_to_grid(position)
	return Vector2i(roundi(position.x / Constants.TILE_SIZE), roundi(position.y / Constants.TILE_SIZE))

func direction_enum_to_vector(facing: int) -> Vector2i:
	match facing:
		Constants.Direction.RIGHT:
			return Vector2i.RIGHT
		Constants.Direction.DOWN:
			return Vector2i.DOWN
		Constants.Direction.LEFT:
			return Vector2i.LEFT
		Constants.Direction.UP:
			return Vector2i.UP
	return Vector2i.ZERO

func begin_next_attack(player_pos: Vector2i, player_facing: int, phase_index: int = -1) -> void:
	var phase = attack_count if phase_index < 0 else phase_index
	var kind := attack_kind_for(phase)
	var arena := _arena()
	var tint := Color("#e35a45")
	var stride_to := NO_CELL
	if kind == "stride":
		stride_to = stride_cell(boss_grid_position(), player_pos, arena, _cell_is_free)
		if stride_to == NO_CELL:
			kind = "stomp"   # nowhere to walk to: he stamps instead of standing idle
	attack_phase = kind
	match kind:
		"stride":
			attack_target = stride_to
			attack_cells = stride_path(boss_grid_position(), stride_to)   # he tramples everything on the way
			attack_timer_remaining = stomp_telegraph_time
			tint = Color("#6fa8dc")
			_set_art_pose("stomp_windup")
		"stomp":
			attack_target = stomp_target_for_player(player_pos)
			attack_cells = stomp_cells(attack_target, phase_level(), arena)
			attack_timer_remaining = stomp_telegraph_time
			_set_art_pose("stomp_windup")
		"boulder":
			attack_target = get_boulder_impact_target(boss_grid_position(), player_pos, player_facing, arena, int(round(boulder_speed)))
			attack_cells = [attack_target]
			attack_timer_remaining = boulder_telegraph_time
			tint = Color("#d5b187")
			_set_art_pose("throw_windup")
		"shockwave":
			attack_cells = shockwave_cells(player_pos, phase % 2 == 0, arena)
			attack_target = closest_cell(attack_cells, player_pos)
			attack_timer_remaining = wave_telegraph_time
			tint = Color("#f0b83a")
			_set_art_pose("raise")
		_:
			attack_cells = rockfall_cells(player_pos, arena, phase * 7919 + 13, ROCKFALL_EXTRA_CELLS)
			attack_target = attack_cells[0]
			attack_timer_remaining = rockfall_telegraph_time
			tint = Color("#9a8068")
			_set_art_pose("roar")
	set_attack_telegraph(attack_cells, tint)
	attack_telegraphed.emit(kind, attack_target)
	attack_count = phase + 1

func stomp_target_for_player(player_pos: Vector2i) -> Vector2i:
	return player_pos

func stomp_cells(target: Vector2i, level: int, arena: Rect2i) -> Array:
	"""One cell, or a plus shape in phase 3 (cells outside the arena interior are left out)."""
	var cells: Array = [target]
	if level >= 3:
		for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var cell: Vector2i = target + step
			if arena.size == Vector2i.ZERO or arena.grow(-1).has_point(cell):
				cells.append(cell)
	return cells

func _inner(arena: Rect2i, around: Vector2i) -> Rect2i:
	return arena.grow(-1) if arena.size != Vector2i.ZERO else Rect2i(around - Vector2i(3, 3), Vector2i(7, 7))

func shockwave_cells(player_pos: Vector2i, horizontal: bool, arena: Rect2i) -> Array:
	"""The whole interior row (or column) the player stands on."""
	var inner := _inner(arena, player_pos)
	var cells: Array = []
	if horizontal:
		var row := clampi(player_pos.y, inner.position.y, inner.end.y - 1)
		for x in range(inner.position.x, inner.end.x):
			cells.append(Vector2i(x, row))
	else:
		var column := clampi(player_pos.x, inner.position.x, inner.end.x - 1)
		for y in range(inner.position.y, inner.end.y):
			cells.append(Vector2i(column, y))
	return cells

func rockfall_cells(player_pos: Vector2i, arena: Rect2i, rng_seed: int, extra: int) -> Array:
	"""The player's cell first, then `extra` other interior cells; the same seed always gives the same cells."""
	var inner := _inner(arena, player_pos)
	var first := Vector2i(clampi(player_pos.x, inner.position.x, inner.end.x - 1), clampi(player_pos.y, inner.position.y, inner.end.y - 1))
	var cells: Array = [first]
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var attempts := 0
	while cells.size() < extra + 1 and attempts < 60:
		attempts += 1
		var cell := Vector2i(rng.randi_range(inner.position.x, inner.end.x - 1), rng.randi_range(inner.position.y, inner.end.y - 1))
		if not cells.has(cell):
			cells.append(cell)
	return cells

func stride_cell(from: Vector2i, player_pos: Vector2i, arena: Rect2i, is_free: Callable) -> Vector2i:
	"""Where he walks: a straight line of STRIDE_MIN..STRIDE_MAX cells that stays inside the arena and crosses only free
	cells. Among the reachable landings he picks the one nearest the hero (first found wins a tie, so it is repeatable).
	NO_CELL when he is boxed in."""
	var inner := _inner(arena, from)
	var best := NO_CELL
	var best_distance := 1 << 30
	for step in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		for distance in range(1, STRIDE_MAX + 1):
			var cell: Vector2i = from + step * distance
			if not inner.has_point(cell) or not is_free.call(cell):
				break   # a wall, an enemy, a statue or the hero blocks the way: nothing further in this direction
			if distance < STRIDE_MIN:
				continue
			var gap := absi(cell.x - player_pos.x) + absi(cell.y - player_pos.y)
			if gap < best_distance:
				best_distance = gap
				best = cell
	return best

func stride_path(from: Vector2i, to: Vector2i) -> Array:
	"""Every cell he steps on, in order, ending on `to` (a straight line, so one axis does not change)."""
	var path: Array = []
	var step := Vector2i(signi(to.x - from.x), signi(to.y - from.y))
	if step == Vector2i.ZERO:
		return path
	var cells := maxi(absi(to.x - from.x), absi(to.y - from.y))
	for i in range(1, cells + 1):
		path.append(from + step * i)
	return path

func _cell_is_free(cell: Vector2i) -> bool:
	"""True when he may stand on this cell: open floor, no enemy or statue, no pillar, not where the hero is or is going."""
	if not is_instance_valid(game_manager) or not is_instance_valid(grid_manager_ref()):
		return false
	var grid: GridManager = grid_manager_ref()
	if not grid.is_enemy_walkable(cell) or game_manager.get_enemy_at(cell) != null:
		return false
	for pillar in game_manager.pillars:
		if is_instance_valid(pillar) and pillar.grid_pos == cell:
			return false
	var hero = game_manager.player
	if is_instance_valid(hero) and (hero.current_grid_pos == cell or hero.target_grid_pos == cell):
		return false
	return true

func grid_manager_ref() -> GridManager:
	return game_manager.grid_manager if is_instance_valid(game_manager) else null

func animate_stride(target: Vector2i) -> void:
	"""Walk to the target cell one cell at a time, then land with a stomp."""
	if not is_inside_tree() or not is_instance_valid(game_manager):
		return
	var grid: GridManager = grid_manager_ref()
	var path: Array = stride_path(boss_grid_position(), target)
	if path.is_empty():
		return
	var tween := create_tween()
	for cell in path:
		tween.tween_property(self, "position", grid.grid_to_world(cell), STRIDE_SECONDS / float(path.size()))
	await tween.finished
	if not is_instance_valid(self) or defeated:
		return
	position = grid.grid_to_world(target)   # exact, whatever the tween left behind
	await animate_slam([target])

func living_minions() -> int:
	"""Enemies still alive: a petrified statue is the hero's ammunition, not a threat, so it does not count."""
	var count := 0
	if is_instance_valid(game_manager):
		for enemy in game_manager.enemies:
			if is_instance_valid(enemy) and not enemy.is_squashed and not enemy.petrified:
				count += 1
	return count

func minion_type_for(level: int, summon_index: int) -> String:
	"""Phase 1 calls what the level asks for; later phases rotate through enemies that move differently."""
	if not PHASE_MINIONS.has(level):
		return _base_minion_type
	var kinds: Array = PHASE_MINIONS[level]
	return kinds[summon_index % kinds.size()]

func spawn_minion():
	if not is_instance_valid(game_manager) or defeated:
		return null
	if living_minions() >= MAX_LIVING_MINIONS[phase_level()]:
		return null
	minion_type = minion_type_for(phase_level(), _summon_count)
	_summon_count += 1
	return await super.spawn_minion()

func closest_cell(cells: Array, pos: Vector2i) -> Vector2i:
	var best: Vector2i = cells[0]
	for cell in cells:
		if absi(cell.x - pos.x) + absi(cell.y - pos.y) < absi(best.x - pos.x) + absi(best.y - pos.y):
			best = cell
	return best

func resolve_attack(player_pos: Vector2i) -> bool:
	if attack_phase == "idle":
		return false
	var kind = attack_phase
	var target = attack_target
	var cells: Array = attack_cells.duplicate()
	attack_phase = "idle"
	attack_timer_remaining = 0.0
	attack_cells = []
	clear_attack_telegraph()

	if kind == "boulder":
		await animate_boulder_to(target)
	elif kind == "stride":
		await animate_stride(target)
	else:
		await animate_slam(cells)

	if not is_instance_valid(self) or defeated:
		return false
	var player = game_manager.player if is_instance_valid(game_manager) else null
	var final_player_pos = player.current_grid_pos if is_instance_valid(player) else player_pos
	var hit = cells.has(final_player_pos)
	attack_resolved.emit(kind, target, hit)
	if hit and is_instance_valid(game_manager):
		game_manager.player_hit_by_enemy()
	return hit

func get_boulder_impact_target(boss_pos: Vector2i, player_pos: Vector2i, player_facing: int, arena: Rect2i, lead_distance: int = 2) -> Vector2i:
	var predicted = player_pos + direction_enum_to_vector(player_facing) * lead_distance
	var candidate: Vector2i
	if predicted.x == boss_pos.x or predicted.y == boss_pos.y:
		candidate = predicted
	elif absi(player_pos.x - boss_pos.x) >= absi(player_pos.y - boss_pos.y):
		candidate = Vector2i(player_pos.x, boss_pos.y)
	else:
		candidate = Vector2i(boss_pos.x, player_pos.y)
	if arena.size != Vector2i.ZERO:
		candidate.x = clampi(candidate.x, arena.position.x + 1, arena.end.x - 2)
		candidate.y = clampi(candidate.y, arena.position.y + 1, arena.end.y - 2)
	return candidate


func animate_slam(cells: Array) -> void:
	"""Stomp, shockwave and rockfall all end the same way: the cells flash and the ground is hit."""
	if not is_inside_tree():
		return
	_set_art_pose("stomp", 0.3)
	var main = SceneLookup.main_scene(self)
	if main and is_instance_valid(game_manager):
		for cell in cells:
			GameVFX.spawn(main, game_manager.grid_manager.grid_to_world(cell), "impact")
	await get_tree().create_timer(0.15).timeout

func animate_stomp() -> void:
	await animate_slam([])

func animate_boulder_to(target: Vector2i) -> void:
	if not is_inside_tree():
		return
	var main = SceneLookup.main_scene(self)
	if not main:
		return
	_set_art_pose("throw", 0.3)
	var rock := Node2D.new()
	rock.name = "CyclopsBoulder"
	rock.set_script(CYCLOPS_ART)
	rock.boulder_only = true
	rock.z_index = Constants.LAYER_EFFECTS + 1
	var start = global_position + Vector2(-24, -30)
	var finish = game_manager.grid_manager.grid_to_world(target) if is_instance_valid(game_manager) else start
	rock.position = start
	main.add_child(rock)
	var midpoint = (start + finish) * 0.5 + Vector2.UP * 72.0
	var tween = rock.create_tween()
	tween.tween_property(rock, "position", midpoint, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(rock, "position", finish, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	if is_instance_valid(rock):
		GameVFX.spawn(main, finish, "shatter")
		rock.queue_free()

func set_attack_telegraph(cells: Array, tint: Color) -> void:
	"""Tint every cell the attack will hit and blink it, so the danger zone is readable at a glance."""
	clear_attack_telegraph()
	var main = SceneLookup.main_scene(self)
	if not main:
		return
	for cell in cells:
		var marker := ColorRect.new()
		marker.size = Vector2(Constants.TILE_SIZE, Constants.TILE_SIZE)
		marker.position = Vector2(Constants.PLAYFIELD_OFFSET_X + cell.x * Constants.TILE_SIZE, Constants.PLAYFIELD_OFFSET_Y + cell.y * Constants.TILE_SIZE)
		marker.color = Color(tint.r, tint.g, tint.b, 0.45)
		marker.z_index = Constants.LAYER_EFFECTS
		main.add_child(marker)
		attack_visuals.append(marker)
		var blink := marker.create_tween().set_loops()
		blink.tween_interval(0.12)
		blink.tween_property(marker, "modulate:a", 0.45, 0.0)
		blink.tween_interval(0.12)
		blink.tween_property(marker, "modulate:a", 1.0, 0.0)

func clear_attack_telegraph() -> void:
	for marker in attack_visuals:
		if is_instance_valid(marker):
			marker.queue_free()
	attack_visuals.clear()

func build_visual():
	art = Node2D.new()
	art.name = "CyclopsArt"
	art.set_script(CYCLOPS_ART)
	add_child(art)
	build_health_bar()

func build_health_bar():
	var bar_back = ColorRect.new()
	bar_back.name = "HealthBack"
	bar_back.size = Vector2(186, 18)
	bar_back.position = Vector2(-93, -116)
	bar_back.color = Color("#321d35")
	add_child(bar_back)
	health_fill = ColorRect.new()
	health_fill.name = "HealthFill"
	health_fill.position = Vector2(-90, -113)
	health_fill.size = Vector2(180, 12)
	health_fill.color = Color("#e25355")
	add_child(health_fill)
	# Two notches mark where the next phase starts.
	for notch_x in [-30.0, 30.0]:
		var notch := ColorRect.new()
		notch.size = Vector2(3, 12)
		notch.position = Vector2(notch_x - 1.5, -113)
		notch.color = Color("#321d35")
		add_child(notch)

func take_damage(amount: int = 1) -> bool:
	var level_before := phase_level()
	var damaged = super.take_damage(amount)
	if not damaged or defeated:
		return damaged
	var level_after := phase_level()
	_apply_phase()
	if level_after > level_before:
		_set_art_pose("roar", ROAR_SECONDS)
		attack_timer = -ROAR_SECONDS   # he does not attack while he roars
		phase_changed.emit(level_after)
	else:
		_set_art_pose("hurt", 0.35)
	if is_instance_valid(art) and art.is_inside_tree():
		var tween = art.create_tween()
		tween.tween_property(art, "modulate", Color(1.8, 1.8, 1.8), 0.07)
		tween.tween_property(art, "modulate", Color.WHITE, 0.12)
	return damaged

func update_health_bar():
	if health_fill:
		health_fill.size.x = 180.0 * clampf(float(health) / float(max_health), 0.0, 1.0)

