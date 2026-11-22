extends SceneTree

func _init():
	call_deferred("run_levels")

func run_levels():
	var main = load("res://Scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var gm = main.get_node_or_null("GameManager")
	if not gm:
		push_error("GameManager missing")
		quit(1)
		return
	for world in [1, 2, 3, 4]:
		for level_number in range(1, 20):
			gm.level_manager.load_level(world, level_number)
			await create_timer(0.15).timeout
			var level_data = gm.level_manager.current_level_data
			if level_data.world_idx != world or level_data.level_idx != level_number or gm.souls_required <= 0:
				push_error("World %d level %d failed to build objectives" % [world, level_number])
				quit(1)
				return
			if not gm.grid_manager.is_walkable(level_data.player_start):
				push_error("World %d level %d starts player on non-walkable terrain" % [world, level_number])
				quit(1)
				return
	print("✅ JSON integration: worlds 1-4, levels 1-19 loaded and built with valid player start/objectives")
	quit(0)
