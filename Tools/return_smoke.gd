extends SceneTree

## Plays level 1-3, then leaves it by every route: pause menu, first-clear Continue, replay "Niveau suivant", replay
## "Carte du monde". Errors show in the console.
## Run: godot --headless --path . --script res://Tools/return_smoke.gd

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var session = root.get_node("GameSession")
	for route in ["pause", "victory", "replay_next", "replay_map"]:
		session.selected_world = 1
		session.selected_level = 3
		change_scene_to_file("res://Scenes/main.tscn")
		for i in 5:
			await process_frame
		var main = current_scene
		var gm = main.get_node("GameManager")
		gm.save_manager.save_path = "user://smoke_save.json"
		gm.save_manager.save_data = gm.save_manager._default_data()
		gm.save_manager.save_data["max_level_w1"] = 3 if route in ["pause", "victory"] else 6
		print("ROUTE ", route)
		if route == "pause":
			main._on_pause_overworld()
		else:
			gm.level_complete()
			await process_frame
			var screen = main.get_children().filter(func(n): return n.has_signal("map_pressed"))[0]
			print("BUTTONS continue=", screen.continue_button.visible, " next=", screen.next_level_button.visible, " map=", screen.map_button.visible)
			match route:
				"victory": screen.continue_button.pressed.emit()
				"replay_next": screen.next_level_button.pressed.emit()
				"replay_map": screen.map_button.pressed.emit()
		for i in 10:
			await process_frame
		print("NOW ", current_scene.name, " selected ", session.selected_world, "-", session.selected_level)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://smoke_save.json"))
	quit()
