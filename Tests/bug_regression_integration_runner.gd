extends SceneTree

## Plays three reported bugs in the real game scene (no window needed) and lists every problem it sees:
##  A. a statue pushed into water made TWO bridges (a held key pushed the fading statue a second time);
##  B. aquatic enemies (and birds over water) could be petrified on water, and pushing such a statue let the hero walk
##     onto water that had no bridge;
##  C. after a game over, "Retry" left the screen up, kept the hero immortal and the timer frozen, and drew him as stone;
##  D. the pusher goes for a statue within 4 cells and shoves it, and its own statue cannot be pushed by the hero.

var failures: Array[String] = []

func _init():
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func run():
	var session = root.get_node_or_null("GameSession")
	var main = load("res://Scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var gm = main.get_node("GameManager")
	var player = main.get_node("Player")

	var path := "user://bug_regression_level.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(_doc()))
	file.close()
	session.custom_level_path = path

	await scenario_a_one_bridge_per_statue(gm, player)
	await scenario_b_nothing_is_petrified_on_water(gm, player)
	await scenario_d_the_pusher_pushes_a_statue(gm, player)
	await scenario_c_retry_after_game_over(gm, player, main)   # last: it ends on a dead hero and a spent life

	session.custom_level_path = ""
	if failures.is_empty():
		print("✅ Bug regression: one bridge per statue, no statue on water, retry restores play")
		quit(0)
	else:
		for message in failures:
			push_error("BUG: " + message)
			print("BUG: " + message)
		quit(1)

func _doc() -> Dictionary:
	var rows := ["################"]
	for y in range(1, 14):
		match y:
			5: rows.append("#.......~~.....#")   # a two-cell channel at x=8,9
			9: rows.append("#....~~~~~.....#")   # water at x=5..9
			_: rows.append("#..............#")
	rows.append("################")
	return {"world": 4, "level": 1, "name": "bugs", "time_limit": 600, "player_start": [6, 5], "grid": rows, "soul_urns": [[12, 12]]}

func reload(gm) -> void:
	gm.level_manager.load_level(4, 1)
	await create_timer(0.4).timeout

func place_hero(gm, player, cell: Vector2i) -> void:
	player.current_grid_pos = cell
	player.target_grid_pos = cell
	player.previous_grid_pos = cell
	player.position = gm.grid_manager.grid_to_world(cell)
	player.is_moving = false

func spawn(gm, cell: Vector2i, kind: String):
	var enemy = await gm.spawn_enemy(cell, [], kind)
	for i in range(8):
		await process_frame   # Enemy.initialize waits a few frames before it sets its cell
	return enemy

func bridges(gm) -> Array:
	var found: Array = []
	for y in range(gm.grid_manager.rows):
		for x in range(gm.grid_manager.cols):
			if gm.grid_manager.get_tile(Vector2i(x, y)) == Constants.TileType.ICE:
				found.append(Vector2i(x, y))
	return found

func wait_until_still(player, limit_seconds: float) -> float:
	var waited := 0.0
	while player.is_moving and waited < limit_seconds:
		await physics_frame
		waited += 1.0 / 60.0
	return waited

func scenario_a_one_bridge_per_statue(gm, player) -> void:
	# A1: the statue is next to the water and the key stays down: the hero pushes again as soon as his step ends,
	# while the first statue is still fading out on the bridge it made.
	await reload(gm)
	place_hero(gm, player, Vector2i(6, 5))
	var statue = await spawn(gm, Vector2i(7, 5), "noggle")
	statue.petrify()
	check(player.try_move(Vector2i.RIGHT), "A1: the hero must be able to push the statue into the water")
	var step := await wait_until_still(player, 1.5)
	player.try_move(Vector2i.RIGHT)   # the held key
	await create_timer(0.9).timeout
	var made: Array = bridges(gm)
	check(made == [Vector2i(8, 5)], "A1: one statue must make ONE bridge, got %s (the hero's step took %.2f s, the statue fades for 0.35 s)" % [str(made), step])

	# A2: a statue still sliding toward the water cannot be pushed a second time.
	await reload(gm)
	place_hero(gm, player, Vector2i(3, 5))
	var slider = await spawn(gm, Vector2i(4, 5), "noggle")
	slider.petrify()
	check(player.try_move(Vector2i.RIGHT), "A2: the hero must be able to push the statue along the row")
	await create_timer(0.2).timeout
	check(slider.is_sliding, "A2: the statue should still be sliding after 0.2 s")
	check(not player.try_push_statue(slider, Vector2i.RIGHT), "A2: a statue that is still sliding must not be pushed again")
	await create_timer(1.0).timeout
	check(bridges(gm) == [Vector2i(8, 5)], "A2: the slid statue must make exactly one bridge, got %s" % str(bridges(gm)))

func scenario_b_nothing_is_petrified_on_water(gm, player) -> void:
	await reload(gm)
	# Nothing walks on water any more, but anything that ends up on it (a spawn, a bug) must still resist the gaze.
	var swimmer = await spawn(gm, Vector2i(5, 9), "noggle")
	var bird = await spawn(gm, Vector2i(8, 9), "noggle")
	swimmer.petrify()
	bird.petrify()
	check(not swimmer.petrified, "B: an enemy standing in the water must not turn to stone")
	check(not bird.petrified, "B: a second enemy in the water must not turn to stone either")
	place_hero(gm, player, Vector2i(4, 9))
	var moved: bool = player.try_move(Vector2i.RIGHT)
	check(not (moved and gm.grid_manager.get_tile(player.target_grid_pos) == Constants.TileType.WATER), "B: the hero must never walk onto water without a bridge (he walked to %s)" % str(player.target_grid_pos))
	check(bridges(gm).is_empty(), "B: nothing was pushed into the water, so there must be no bridge, got %s" % str(bridges(gm)))
	var minion = await spawn(gm, Vector2i(3, 3), "noggle")
	minion.petrify()
	check(minion.petrified, "B: an enemy on dry ground must still turn to stone (Hydra minions)")
	var hugger = await spawn(gm, Vector2i(3, 6), "wall_hugger")
	hugger.petrify()
	check(not hugger.petrified, "B: the wall hugger must never turn to stone")

func scenario_d_the_pusher_pushes_a_statue(gm, player) -> void:
	"""The pusher walks like a noggle, but goes for a statue within 4 cells and slides it; its own statue stays put."""
	await reload(gm)
	place_hero(gm, player, Vector2i(2, 2))
	var statue = await spawn(gm, Vector2i(9, 11), "noggle")
	statue.petrify()
	check(statue.petrified, "D: the noggle must turn to stone first")
	var pusher = await spawn(gm, Vector2i(6, 11), "pusher")
	var start: Vector2i = statue.current_grid_pos
	# Real time: the pusher decides every 0.4 s and walks a cell in about 0.5 s; it reaches the statue in about 2 s, shoves it,
	# and the statue slides to the east wall. Wait for the slide to end before reading where it stopped.
	await create_timer(3.5).timeout
	var guard := 0
	while is_instance_valid(statue) and statue.is_sliding and guard < 30:
		await create_timer(0.2).timeout
		guard += 1
	check(is_instance_valid(statue) and statue.current_grid_pos != start, "D: the pusher must have shoved the statue (still at %s)" % str(start))
	check(is_instance_valid(statue) and statue.current_grid_pos == Vector2i(14, 11), "D: the shoved statue must have slid to the east wall (14,11), it rests at %s" % (str(statue.current_grid_pos) if is_instance_valid(statue) else "gone"))
	var own = await spawn(gm, Vector2i(12, 3), "pusher")
	own.petrify()
	check(own.petrified, "D: a pusher can be turned to stone")
	place_hero(gm, player, Vector2i(11, 3))
	check(not player.try_push_statue(own, Vector2i.RIGHT), "D: the hero must not be able to push a pusher's statue")
	check(is_instance_valid(pusher) or true, "D: pusher kept (silences an unused-variable warning)")

func scenario_c_retry_after_game_over(gm, player, main) -> void:
	await reload(gm)
	gm.current_lives = 1
	player.die()
	await create_timer(0.4).timeout
	var screen = main.get_node_or_null("GameOverScreen")
	check(gm.current_lives == 0 and screen != null, "C: the last death must show the game over screen")
	if screen == null:
		return
	screen.retry_button.pressed.emit()
	await create_timer(0.6).timeout
	check(main.get_node_or_null("GameOverScreen") == null, "C: the game over screen must disappear after Retry")
	check(gm.current_lives == gm.max_lives, "C: Retry must give all the lives back, got %d" % gm.current_lives)
	check(not gm.is_player_dead, "C: after Retry the hero must be able to play again (is_player_dead is still true)")
	var before: float = gm.time_remaining
	await create_timer(1.2).timeout
	check(gm.time_remaining < before - 0.5, "C: the level timer must run again after Retry (%.1f -> %.1f)" % [before, gm.time_remaining])
	check(player.is_alive and not player.hero_visual.dead, "C: the hero must look alive again after Retry (he is drawn as a stone statue)")
	gm.player_hit_by_enemy()
	check(not player.is_alive, "C: an enemy must be able to hit the hero again after Retry")
