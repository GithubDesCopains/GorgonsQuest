extends SceneTree

## Plays a level for real (real grid, hero, laser, mirror, enemy AI, door) with a script of key presses, and says what
## happened. The solver proves a level with ITS OWN model of the rules; this runs the game's.
##   godot --headless --path . --script res://Tests/level_play_runner.gd -- <world> <level>
## Add a function play_<world>_<level>() below to script a level; without one it only watches the enemies.

var gm
var player

func _init():
	call_deferred("run")

func say(text: String) -> void:
	print(text)

func cell(c: Vector2i) -> String:
	return "(%d,%d)" % [c.x, c.y]

func run():
	var args := OS.get_cmdline_user_args()
	var world := int(args[0]) if args.size() > 0 else 2
	var level := int(args[1]) if args.size() > 1 else 12
	var session = root.get_node("GameSession")
	session.selected_world = world
	session.selected_level = level
	var main = load("res://Scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	gm = main.get_node("GameManager")
	player = main.get_node("Player")
	say("== World %d level %d: %s (%dx%d), %d urns, %d enemies" % [world, level, gm.level_manager.current_level_data.level_name, gm.grid_manager.cols, gm.grid_manager.rows, gm.souls_required, gm.enemies.size()])
	var script_name := "play_%d_%d" % [world, level]
	if has_method(script_name):
		await call(script_name)
	else:
		await watch_enemies(8.0)
	say("RESULT: souls=%d/%d level_complete=%s hero_alive=%s" % [gm.souls_collected, gm.souls_required, str(gm.level_completion_started), str(player.is_alive)])
	quit(0)

# --- ways to act like the player ----------------------------------------------------------------

func wait_still(limit := 3.0) -> void:
	var waited := 0.0
	while player.is_moving and waited < limit:
		await create_timer(0.05).timeout
		waited += 0.05

func step(direction: Vector2i) -> bool:
	"""One key press: turn to face, try to move (what handle_input does), wait for the step to end."""
	player.current_direction = player.direction_vector_to_enum(direction)
	var moved: bool = player.try_move(direction)
	await wait_still()
	return moved

func walk(path: String) -> void:
	"""'RRDD' = right, right, down, down. Stops and says so if a step is refused."""
	var vectors := {"R": Vector2i.RIGHT, "L": Vector2i.LEFT, "U": Vector2i.UP, "D": Vector2i.DOWN}
	for letter in path:
		var before: Vector2i = player.current_grid_pos
		var moved: bool = await step(vectors[letter])
		if not moved or player.current_grid_pos == before:
			say("  hero cannot step %s from %s" % [letter, cell(before)])
			return
	say("  hero at %s" % cell(player.current_grid_pos))

func face(direction: Vector2i) -> void:
	player.current_direction = player.direction_vector_to_enum(direction)

func fire_and_wait(seconds := 1.2) -> void:
	player.fire_petrify_shot()
	await create_timer(seconds).timeout

func door_state(id: String) -> String:
	return "open" if gm.grid_manager.is_door_open(id) else "closed"

func enemies_text() -> String:
	var parts: Array = []
	for enemy in gm.enemies:
		if is_instance_valid(enemy):
			parts.append("%s@%s%s" % [enemy.get_script().resource_path.get_file().get_basename(), cell(enemy.current_grid_pos), "(stone)" if enemy.petrified else ""])
	return " ".join(parts)

func watch_enemies(seconds: float) -> void:
	"""Where do the enemies actually go? Prints every cell each one visits."""
	var seen: Dictionary = {}
	var elapsed := 0.0
	while elapsed < seconds:
		for enemy in gm.enemies:
			if is_instance_valid(enemy):
				var key: int = enemy.get_instance_id()
				if not seen.has(key):
					seen[key] = []
				if seen[key].is_empty() or seen[key][-1] != enemy.current_grid_pos:
					seen[key].append(enemy.current_grid_pos)
		await create_timer(0.1).timeout
		elapsed += 0.1
	for key in seen:
		say("enemy path: " + " ".join(seen[key].map(func(c): return cell(c))))

# --- scripted levels -----------------------------------------------------------------------------

func tap(action: String, hold := 0.12) -> void:
	"""A real key press through the input system: down for 'hold' seconds, then up."""
	Input.action_press(action)
	await create_timer(hold).timeout
	Input.action_release(action)
	await create_timer(0.08).timeout

func hold_walk(action: String, steps: int) -> void:
	"""Hold a direction key long enough for 'steps' cells (a cell takes about 0.24 s at the hero's speed)."""
	Input.action_press(action)
	await create_timer(0.24 * steps + 0.05).timeout
	Input.action_release(action)
	await wait_still()
	await create_timer(0.1).timeout

func play_2_12_keys() -> void:
	"""The same level with real key events: arrows, E (rotate mirror), Space (gaze)."""
	say("actions: rotate_mirror=%s petrify_shot=%s move_right=%s" % [str(InputMap.has_action("rotate_mirror")), str(InputMap.has_action("petrify_shot")), str(InputMap.has_action("move_right"))])
	await hold_walk("move_down", 3)
	await hold_walk("move_right", 1)
	say("hero at %s facing %d" % [cell(player.current_grid_pos), player.current_direction])
	await tap("move_right", 0.03)          # a short tap only turns the hero toward the mirror
	say("after the tap: hero at %s facing %d (3 = right?)" % [cell(player.current_grid_pos), player.current_direction])
	await tap("rotate_mirror")
	say("mirror is now: %s" % gm.grid_manager.get_mirror(Vector2i(4, 9)))
	await tap("petrify_shot")
	await create_timer(1.2).timeout
	say("after the shot: " + enemies_text() + "   door A is " + door_state("A"))

func play_2_7() -> void:
	"""World 2 level 7, the first mirror: face it, E, gaze, the statue holds the plate and the door opens."""
	say("hero at %s, mirror %s, noggle: %s" % [cell(player.current_grid_pos), gm.grid_manager.get_mirror(Vector2i(8, 9)), enemies_text()])
	await walk("DD")                       # (11,7) -> (11,9)
	await walk("LL")                       # (9,9), next to the mirror at (8,9)
	face(Vector2i.LEFT)
	say("hint on screen: %s" % str(get_root().get_node("Main/HUD/Hints") != null if get_root().has_node("Main/HUD/Hints") else "no hint box"))
	await tap("rotate_mirror")
	say("mirror now: %s" % gm.grid_manager.get_mirror(Vector2i(8, 9)))
	# From (9,9) the gaze goes west into the mirror at (8,9); the beam must bend toward the pit at (8,10).
	await tap("petrify_shot")
	await create_timer(1.3).timeout
	say("after the shot: " + enemies_text() + "   door A is " + door_state("A"))
	await walk("UUULLLL")                  # up to row 6, then west through the door at x=7|6
	say("hero at %s" % cell(player.current_grid_pos))
	await walk("DD")                       # urn (5,7)
	await walk("UUU")                      # back to row 5: urn (5,5)
	await walk("LLL")                      # (2,5)
	await walk("UU")                       # urn (2,3)
	await create_timer(0.5).timeout
	say("souls %d/%d, level complete: %s" % [gm.souls_collected, gm.souls_required, str(gm.level_completion_started)])

func make_statue(at: Vector2i):
	"""A noggle petrified where it stands, as the gaze would leave it."""
	var statue = await gm.spawn_enemy(at, [], "noggle")
	for i in range(8):
		await process_frame
	statue.petrify()
	return statue

func play_1_1() -> void:
	"""World 1 level 1: two straits of one cell with an islet between them, on column 7. The first statue sinks in (7,5);
	the second slides over that bridge and the islet and sinks in (7,3); then the hero walks up to the urn at (7,2). The
	statues are made on the spot (the gaze is tested elsewhere)."""
	for spawner in gm.spawners:   # the level's own noggles would chase the hero while he works (and come back: the hole refills)
		if is_instance_valid(spawner):
			spawner.set_process(false)
	for enemy in gm.enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	await walk("LU")                       # (8,10) -> (7,9), under column 7
	await make_statue(Vector2i(7, 8))
	await walk("U")                        # push: the statue slides up column 7 and sinks in (7,5)
	await create_timer(1.5).timeout
	say("after the first statue: (7,5)=%s (7,3)=%s   (tile 1 = water, 3 = ice bridge)" % [str(gm.grid_manager.get_tile(Vector2i(7, 5))), str(gm.grid_manager.get_tile(Vector2i(7, 3)))])
	await make_statue(Vector2i(7, 7))      # the hero stands at (7,8), right behind it
	await walk("U")                        # push: it slides over the bridge and the islet and sinks in (7,3)
	await create_timer(1.5).timeout
	say("after the second statue: (7,5)=%s (7,3)=%s" % [str(gm.grid_manager.get_tile(Vector2i(7, 5))), str(gm.grid_manager.get_tile(Vector2i(7, 3)))])
	await walk("UUUUU")                    # (7,7) up column 7 to the urn at (7,2)
	await create_timer(0.6).timeout

func play_2_12_wrong_first() -> void:
	"""The usual first attempt: the hero shoots at once, WITHOUT turning the mirror (it starts facing the wrong way)."""
	await walk("DDDR")
	face(Vector2i.RIGHT)
	say("mirror: %s (hero at %s facing right, noggle %s)" % [gm.grid_manager.get_mirror(Vector2i(4, 9)), cell(player.current_grid_pos), enemies_text()])
	var beam_cells: Array = []
	var shot_count := 0
	player.fire_petrify_shot()
	for i in range(30):
		await create_timer(0.05).timeout
		for node in root.get_node("Main").get_children():
			if node is PetrifyProjectile and is_instance_valid(node):
				var at: Vector2i = gm.grid_manager.world_to_grid(node.position)
				if beam_cells.is_empty() or beam_cells[-1] != at:
					beam_cells.append(at)
	say("beam crossed: " + " ".join(beam_cells.map(func(c): return cell(c))))
	say("after the wrong shot: " + enemies_text() + "   door A is " + door_state("A"))
	say("hero alive: %s, lives: %d" % [str(player.is_alive), gm.current_lives])

func play_2_12_player_mistakes() -> void:
	"""What a real player does: shoots the noggle where it is, walks away, comes back; the noggle is free to wander."""
	say("--- the noggle is free for 6 s, the hero stands at the mirror, shoots straight down the corridor")
	await walk("DDDR")
	face(Vector2i.DOWN)
	for i in range(6):
		say("t=%ds noggle: %s" % [i, enemies_text()])
		await create_timer(1.0).timeout
	say("--- the hero fires down from (3,9): wall below, nothing hit")
	await fire_and_wait()
	say("noggle: " + enemies_text() + "   door A is " + door_state("A"))
	say("--- the noggle sits in the pit for the whole level? does it ever leave column 4?")
	await create_timer(8.0).timeout
	say("noggle after 8 s more: " + enemies_text())

func play_2_12() -> void:
	if OS.get_cmdline_user_args().has("keys"):
		await play_2_12_keys()
		return
	if OS.get_cmdline_user_args().has("wrong"):
		await play_2_12_wrong_first()
		return
	if OS.get_cmdline_user_args().has("mistakes"):
		await play_2_12_player_mistakes()
		return
	say("enemies at start: " + enemies_text())
	await watch_enemies(1.0)
	await walk("DDDR")     # (2,6) -> (3,9), west of the mirror at (4,9)
	face(Vector2i.RIGHT)
	say("mirror before: %s" % gm.grid_manager.get_mirror(Vector2i(4, 9)))
	say("rotate mirror: %s -> %s" % [str(player.rotate_facing_mirror()), gm.grid_manager.get_mirror(Vector2i(4, 9))])
	say("enemies now: " + enemies_text())
	await fire_and_wait()
	say("after the shot: " + enemies_text() + "   door A is " + door_state("A"))
	await walk("UUURRRRR")  # back to row 6 and east to the door
	say("hero at %s, door A is %s" % [cell(player.current_grid_pos), door_state("A")])
	await walk("RRRR")
	say("after the door: hero at %s" % cell(player.current_grid_pos))
	await walk("DD")            # urn (12,8)
	await walk("DDDDDL")        # down to row 13, then west: urn (11,13)
	await walk("UUUUUUUUUUU")   # up column 11 to row 2
	await walk("R")             # urn (12,2)
	await create_timer(1.0).timeout
	say("souls %d/%d, level complete: %s" % [gm.souls_collected, gm.souls_required, str(gm.level_completion_started)])
