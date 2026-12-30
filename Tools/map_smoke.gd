extends SceneTree

## Draws the overworld map in a mid-campaign state and saves Tools/map_smoke_N.png, one per world.
## Run with a window (not --headless): godot --path . --script Tools/map_smoke.gd

func _init() -> void:
	await process_frame
	var session = root.get_node("GameSession")
	session.selected_world = 1
	var map = load("res://Scenes/overworld_map.tscn").instantiate()
	root.add_child(map)
	await process_frame
	# A save that reached world 3: world 1 done, world 2 done, world 3 half way, world 4 closed.
	map.save_manager.save_data["max_world"] = 3
	map.save_manager.save_data["max_level_w1"] = 20
	map.save_manager.save_data["max_level_w2"] = 20
	map.save_manager.save_data["max_level_w3"] = 9
	for world in range(1, 5):
		map.current_world = world
		map.theme = load("res://Scripts/world_theme.gd").for_world(world)
		map.max_unlocked = map.world_unlocked_levels(world)
		map.selected_index = clampi(map.max_unlocked - 1, 0, 19)
		map._cam = map.cam_for(world)
		map._cam_target = map._cam
		map._step = 1
		map.queue_redraw()
		for i in 3:
			await process_frame
		root.get_texture().get_image().save_png("res://Tools/map_smoke_%d.png" % world)
		print("MAP ", world, " OK cam ", map._cam)
	quit()
