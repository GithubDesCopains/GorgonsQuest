extends SceneTree

## Renders a small board in each of the four worlds (tiles, border, ambient particles) and saves one picture per world
## to Tools/world_smoke_N.png. Run with a window (not --headless): godot --path . --script Tools/world_smoke.gd

const WorldTheme = preload("res://Scripts/world_theme.gd")

func _init() -> void:
	await process_frame
	for world in range(1, 5):
		var holder := Node2D.new()
		root.add_child(holder)
		var theme: Dictionary = WorldTheme.for_world(world)
		var bg := ColorRect.new()
		bg.color = theme["bg"]
		bg.size = Vector2(1920, 1080)
		holder.add_child(bg)

		# Flat fills first, like main_scene.gd does, then the pixel detail over them.
		var layout: Array = []
		for y in range(15):
			var row: Array = []
			for x in range(16):
				var t := Constants.TileType.GROUND
				if x == 0 or y == 0 or x == 15 or y == 14:
					t = Constants.TileType.WALL
				elif y == 3 and x > 2 and x < 9:
					t = Constants.TileType.WATER
				elif y == 5 and x < 8 and x > 1:
					t = Constants.TileType.SLIPPERY
				elif y == 5 and x == 10:
					t = Constants.TileType.STONE_BLOCK
				elif y == 7 and x == 3:
					t = Constants.TileType.HOLE
				elif y == 7 and x == 5:
					t = Constants.TileType.PLAYER_ONLY
				row.append(t)
			layout.append(row)
		for y in range(15):
			for x in range(16):
				var fill := ColorRect.new()
				fill.size = Vector2(72, 72)
				fill.position = Vector2(384 + x * 72, y * 72)
				var key := "ground"
				match layout[y][x]:
					Constants.TileType.WALL: key = "wall"
					Constants.TileType.WATER, Constants.TileType.HOLE: key = "water"
					Constants.TileType.SLIPPERY: key = "ice"
					Constants.TileType.STONE_BLOCK: key = "block"
					Constants.TileType.PLAYER_ONLY: key = "violet"
				fill.color = theme[key]
				holder.add_child(fill)
		var tiles = load("res://Scenes/tile_art_layer.gd").new()
		holder.add_child(tiles)
		tiles.set_world(world)
		tiles.set_layout(layout)
		var border = load("res://Scenes/level_border_art.gd").new()
		holder.add_child(border)
		border.set_world(world)
		var fx = load("res://Scenes/ambient_fx.gd").new()
		holder.add_child(fx)
		fx.set_world(world)
		fx._time = 3.0
		fx._step = 19

		# A few creatures and objects, to check they stay readable on every floor.
		var types := ["noggle", "pusher", "wall_hugger", "jumper_enemy", "hades_shadow", "flame_beast"]
		for i in types.size():
			var e := Node2D.new()
			e.set_script(load("res://Scenes/enemy_visual.gd"))
			e.enemy_type = types[i]
			e.position = Vector2(384 + 72 * (2 + i) + 36, 72 * 9 + 36)
			holder.add_child(e)
		for i in 3:
			var h = load("res://Scenes/hero_visual.gd").new()
			h.position = Vector2(384 + 72 * (3 + i * 2) + 36, 72 * 11 + 36)
			holder.add_child(h)
		var block := Node2D.new()
		block.set_script(load("res://Scenes/push_block.gd"))
		block.position = Vector2(384 + 72 * 11 + 36, 72 * 11 + 36)
		holder.add_child(block)

		for i in 4:
			await process_frame
		var image := root.get_texture().get_image()
		image.save_png("res://Tools/world_smoke_%d.png" % world)
		print("WORLD ", world, " OK ", theme["name"])
		holder.queue_free()
		await process_frame
	quit()
