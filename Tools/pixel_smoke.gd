extends SceneTree

## Draws every pixel-art visual for a few frames, then saves a screenshot to Tools/pixel_smoke.png.
## Run with a window (not --headless): godot --path . --script Tools/pixel_smoke.gd

func _init() -> void:
	var root_node := Node2D.new()
	root.add_child(root_node)
	var bg := ColorRect.new()
	bg.color = Color("F3E6C0")
	bg.size = Vector2(1920, 1080)
	root_node.add_child(bg)

	var layout: Array = []
	for y in range(15):
		var row: Array = []
		for x in range(16):
			var t := Constants.TileType.GROUND
			if x == 0 or y == 0 or x == 15 or y == 14:
				t = Constants.TileType.WALL
			elif y == 3: t = Constants.TileType.WATER
			elif y == 5 and x < 8: t = Constants.TileType.SLIPPERY
			elif y == 5: t = Constants.TileType.STONE_BLOCK
			elif y == 7 and x == 3: t = Constants.TileType.HOLE
			elif y == 7 and x == 5: t = Constants.TileType.PLAYER_ONLY
			row.append(t)
		layout.append(row)
	var tiles = load("res://Scenes/tile_art_layer.gd").new()
	root_node.add_child(tiles)
	tiles.set_layout(layout)
	root_node.add_child(load("res://Scenes/level_border_art.gd").new())

	var types := ["noggle", "pusher", "wall_hugger", "jumper_enemy", "hades_shadow", "flame_beast"]
	for i in types.size():
		var e := Node2D.new()
		e.set_script(load("res://Scenes/enemy_visual.gd"))
		e.enemy_type = types[i]
		e.position = Vector2(500 + i * 100, 700)
		root_node.add_child(e)
	# One full 8-frame cycle of every creature, one row each (y 100..~800 is free of the hero row).
	for k in types.size():
		for i in 8:
			var f := Node2D.new()
			f.set_script(load("res://Scenes/enemy_visual.gd"))
			f.enemy_type = types[k]
			f.phase = float(i) + 0.01
			f.scale = Vector2(0.6, 0.6)
			f.position = Vector2(440 + i * 48, 100 + k * 44)
			root_node.add_child(f)
	var dirs := [Constants.Direction.DOWN, Constants.Direction.UP, Constants.Direction.LEFT, Constants.Direction.RIGHT]
	for i in dirs.size():
		var h = load("res://Scenes/hero_visual.gd").new()
		h.set_pose(dirs[i], false, false)
		h.position = Vector2(500 + i * 100, 800)
		root_node.add_child(h)
	var stone = load("res://Scenes/petrification_visual.gd").new()
	stone.transition_progress = 1.0
	stone.position = Vector2(950, 800)
	root_node.add_child(stone)
	for scr in ["bonus_item", "push_block", "stone_pillar", "soul_urn", "hammer_tile"]:
		var n := Node2D.new()
		n.set_script(load("res://Scenes/%s.gd" % scr))
		n.position = Vector2(1050 + ["bonus_item", "push_block", "stone_pillar", "soul_urn", "hammer_tile"].find(scr) * 90, 800)
		root_node.add_child(n)
	var shot = load("res://Scenes/game_vfx.gd")
	for i in 5:
		shot.spawn(root_node, Vector2(500 + i * 100, 900), ["gaze", "impact", "petrify", "shatter", "splash"][i])

	for i in 6:
		await process_frame
	var image := root.get_texture().get_image()
	image.save_png("res://Tools/pixel_smoke.png")
	print("SMOKE OK ", image.get_size())
	quit()
