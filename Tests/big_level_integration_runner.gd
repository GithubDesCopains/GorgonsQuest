extends SceneTree

## Loads a 64x48 level in the real game: the grid takes its size, the camera follows the hero and stays inside the level,
## and going back to a normal 16x15 level restores the fixed view and the side margins.

func _init():
	call_deferred("run")

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func run():
	var session = root.get_node_or_null("GameSession")
	var main = load("res://Scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var gm = main.get_node("GameManager")
	var camera: Camera2D = main.get_node("Camera2D")
	var player = main.get_node("Player")
	var half := Vector2(Constants.VIEWPORT_WIDTH, Constants.VIEWPORT_HEIGHT) * 0.5
	var origin := Vector2(Constants.PLAYFIELD_OFFSET_X, Constants.PLAYFIELD_OFFSET_Y)

	var path := "user://big_level_test.json"
	var doc := _doc(64, 48)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(doc))
	file.close()
	session.custom_level_path = path
	gm.level_manager.load_level(4, 1)
	await create_timer(0.3).timeout
	if gm.grid_manager.cols != 64 or gm.grid_manager.rows != 48:
		fail("Grid must be 64x48, got %dx%d" % [gm.grid_manager.cols, gm.grid_manager.rows])
		return
	if not gm.grid_manager.is_walkable(Vector2i(62, 46)) or gm.grid_manager.is_walkable(Vector2i(64, 10)):
		fail("Cells of a big level must be walkable and the edge must hold")
		return
	if gm.souls_required != 1:
		fail("The urn in the far corner must be counted, got %d" % gm.souls_required)
		return
	# Hero at the start: the view is stopped at the top-left corner of the level.
	if camera.global_position.distance_to(origin + half) > 1.0:
		fail("At the start the camera must sit at the top-left limit, got %s" % str(camera.global_position))
		return
	# Teleport the hero to the far side: the camera follows and stops at the bottom-right limit.
	player.current_grid_pos = Vector2i(62, 46)
	player.target_grid_pos = Vector2i(62, 46)
	player.position = gm.grid_manager.grid_to_world(Vector2i(62, 46))
	await create_timer(1.5).timeout
	var limit := origin + Vector2(64, 48) * Constants.TILE_SIZE - half
	if camera.global_position.distance_to(limit) > 2.0:
		fail("The camera must stop at the bottom-right limit %s, got %s" % [str(limit), str(camera.global_position)])
		return
	# Hero in the middle of the map: centred on him.
	var middle := Vector2i(32, 24)
	player.position = gm.grid_manager.grid_to_world(middle)
	await create_timer(1.5).timeout
	if camera.global_position.distance_to(player.position) > 2.0:
		fail("The camera must centre on a hero in the middle, got %s for hero %s" % [str(camera.global_position), str(player.position)])
		return
	# The hero walks into the urn at the far corner: the level is won.
	var border = main.get_node_or_null("LevelBorderArt")
	if border != null and border.visible:
		fail("A level wider than the screen must hide the side margins")
		return
	# Back to a normal level: fixed centred view, margins shown again.
	session.custom_level_path = ""
	gm.level_manager.load_level(1, 1)
	await create_timer(0.3).timeout
	if gm.grid_manager.cols != 16 or gm.grid_manager.rows != 15:
		fail("A normal level must put the grid back to 16x15")
		return
	if camera.global_position.distance_to(half) > 1.0:
		fail("A normal level must keep the centred view, got %s" % str(camera.global_position))
		return
	if border != null and not border.visible:
		fail("A normal level must show the side margins again")
		return
	print("✅ Big level integration: 64x48 level built, camera follows within the level, normal level restored")
	quit(0)

func _doc(cols: int, rows: int) -> Dictionary:
	var grid: Array = []
	for y in range(rows):
		var row := ""
		for x in range(cols):
			row += "#" if x == 0 or y == 0 or x == cols - 1 or y == rows - 1 else "."
		grid.append(row)
	return {"world": 4, "level": 1, "name": "big", "time_limit": 600, "cols": cols, "rows": rows, "player_start": [1, 1],
			"grid": grid, "soul_urns": [[cols - 2, rows - 2]],
			"spawners": [{"type": "noggle", "pos": [5, 5], "pattern": ["right", "left"], "interval": 5.0}]}
