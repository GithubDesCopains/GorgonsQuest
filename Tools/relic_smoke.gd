extends SceneTree

## Plays one level of each world and saves Tools/relic_smoke_N.png (the relic on the board, the HUD counter), then the
## victory screen. Run with a window (not --headless): godot --path . --script Tools/relic_smoke.gd

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var session = root.get_node("GameSession")
	for world in range(1, 5):
		session.selected_world = world
		session.selected_level = 1
		change_scene_to_file("res://Scenes/main.tscn")
		for i in 30:
			await process_frame
		var main = current_scene
		var gm = main.get_node("GameManager")
		var hud = get_first_node_in_group("hud")
		print("WORLD ", world, " relics=", gm.soul_urns.size(), " hud='", hud.souls_label.text, "'")
		root.get_texture().get_image().save_png("res://Tools/relic_smoke_%d.png" % world)
		gm.save_manager.save_path = "user://smoke_save.json"
		gm.save_manager.save_data = gm.save_manager._default_data()
		gm.level_complete()
		for i in 20:
			await process_frame
		root.get_texture().get_image().save_png("res://Tools/relic_smoke_win_%d.png" % world)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke_save.json"))
	quit()
