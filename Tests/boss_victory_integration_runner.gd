extends SceneTree

## Beating a boss must finish the level: the victory screen opens, progress is saved, the next level or world unlocks,
## and Continue returns to the map. Reported: "I beat the boss, nothing happened and I did not reach the next level".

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
	# A scratch save file: the real campaign save must never change during a test.
	var scratch := "user://test_save_boss_victory.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))
	gm.save_manager.save_path = scratch
	gm.save_manager.save_data = gm.save_manager._default_data()

	for world in range(1, 5):
		await beat_the_boss(gm, main, session, world)
	await beat_the_boss_with_real_statues(gm, main)
	await beat_a_boss_after_a_game_over(gm, main)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))

	if failures.is_empty():
		print("✅ Boss victory: every boss ends the level, saves progress and unlocks what follows")
		quit(0)
	else:
		for message in failures:
			push_error("BOSS: " + message)
			print("BOSS: " + message)
		quit(1)

func beat_the_boss(gm, main, session, world: int) -> void:
	for node in main.get_children():
		if node is CanvasLayer and node.has_signal("continue_pressed"):
			node.queue_free()
	gm.level_manager.load_level(world, Constants.BOSS_LEVEL)
	await create_timer(0.5).timeout
	var tag := "world %d boss" % world
	check(is_instance_valid(gm.boss), "%s: the boss must be in the arena" % tag)
	if not is_instance_valid(gm.boss):
		return
	var score_before: int = gm.score
	var max_level_before: int = gm.save_manager.get_max_level(world)
	var max_world_before: int = gm.save_manager.get_max_world()
	# Hit it until it falls, the way sliding statues do.
	while is_instance_valid(gm.boss) and not gm.boss.defeated:
		gm.boss.take_damage(1)
	await create_timer(0.6).timeout
	var screens: Array = main.get_children().filter(func(n): return n is CanvasLayer and n.has_signal("continue_pressed"))
	check(screens.size() == 1, "%s: the victory screen must open (found %d)" % [tag, screens.size()])
	check(gm.level_completion_started, "%s: the level must be marked complete" % tag)
	check(gm.score > score_before, "%s: the bonus points must be added" % tag)
	check(gm.save_manager.get_best_score(world, Constants.BOSS_LEVEL) > 0, "%s: the score must be saved" % tag)
	if world < Constants.WORLDS:
		check(gm.save_manager.get_max_world() > max_world_before or gm.save_manager.get_max_world() > world, "%s: the next world must unlock (max world %d -> %d)" % [tag, max_world_before, gm.save_manager.get_max_world()])
	else:
		check(gm.save_manager.get_max_world() >= world, "%s: the last boss must be recorded" % tag)
	check(not gm.is_timer_active, "%s: the timer must stop" % tag)
	var arena_exit := Vector2i(gm.boss_arena_rect.position.x + gm.boss_arena_rect.size.x / 2, gm.boss_arena_rect.end.y - 1)
	check(gm.grid_manager.get_tile(arena_exit) == Constants.TileType.GROUND, "%s: the arena exit must open" % tag)
	# Continue: the map opens on the next world (level 1); after the last boss the game is won and the title screen returns.
	if screens.size() == 1:
		session.selected_world = 99
		session.selected_level = 99
		var destination: String = gm.next_scene_after_victory()
		var expected_world := world + 1 if world < Constants.WORLDS else 1
		check(session.selected_world == expected_world and session.selected_level == 1, "%s: Continue must select world %d level 1, got %d-%d" % [tag, expected_world, session.selected_world, session.selected_level])
		var expected_scene := "res://Scenes/overworld_map.tscn" if world < Constants.WORLDS else "res://Scenes/title_screen.tscn"
		check(destination == expected_scene, "%s: Continue must go to %s, went to %s" % [tag, expected_scene, destination])

func beat_the_boss_with_real_statues(gm, main) -> void:
	# The real way: a petrified noggle is pushed and slides into the boss, three times (world 1 boss has 3 HP).
	for node in main.get_children():
		if node is CanvasLayer and node.has_signal("continue_pressed"):
			node.queue_free()
	gm.level_manager.load_level(1, Constants.BOSS_LEVEL)
	await create_timer(0.5).timeout
	if not is_instance_valid(gm.boss):
		failures.append("real statues: no boss")
		return
	var boss_cell: Vector2i = gm.grid_manager.world_to_grid(gm.boss.position)
	var hits := 0
	while is_instance_valid(gm.boss) and not gm.boss.defeated and hits < 6:
		hits += 1
		var statue = await gm.spawn_enemy(boss_cell + Vector2i(0, 3), [], "noggle")
		for i in range(8):
			await process_frame
		statue.petrify()
		statue.slide_on_ground(boss_cell, Vector2i.UP)
		await create_timer(1.0).timeout
	check(not is_instance_valid(gm.boss) or gm.boss.defeated, "real statues: sliding statues must defeat the boss (hits %d)" % hits)
	await create_timer(0.5).timeout
	check(gm.level_completion_started, "real statues: the boss falling to a sliding statue must finish the level")

func beat_a_boss_after_a_game_over(gm, main) -> void:
	# The timer and the hero must still work after a retry, so the boss can be beaten and the level ends.
	for node in main.get_children():
		if node is CanvasLayer and node.has_signal("continue_pressed"):
			node.queue_free()
	gm.level_manager.load_level(1, Constants.BOSS_LEVEL)
	await create_timer(0.5).timeout
	gm.current_lives = 1
	gm.player.die()
	await create_timer(0.4).timeout
	var screen = main.get_node_or_null("GameOverScreen")
	if screen == null:
		failures.append("after game over: the screen must be shown")
		return
	screen.retry_button.pressed.emit()
	await create_timer(0.6).timeout
	while is_instance_valid(gm.boss) and not gm.boss.defeated:
		gm.boss.take_damage(1)
	await create_timer(0.6).timeout
	check(gm.level_completion_started, "after game over and retry: beating the boss must still end the level")
