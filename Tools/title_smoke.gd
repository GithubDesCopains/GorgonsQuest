extends SceneTree

## Saves Tools/title_smoke_N.png: the title screen with a save (item 0 selected, then item 2) and without one.
## Run with a window (not --headless): godot --path . --script Tools/title_smoke.gd

func _init() -> void:
	call_deferred("run")

func shot(name: String) -> void:
	for i in 4:
		await process_frame
	root.get_texture().get_image().save_png("res://Tools/title_smoke_%s.png" % name)

func run() -> void:
	var title = load("res://Scenes/title_screen.tscn").instantiate()
	root.add_child(title)
	await process_frame
	title.has_save = true
	title.selected_item = 0
	title._step = 1
	title.queue_redraw()
	await shot("a")
	title.selected_item = 2
	title.queue_redraw()
	await shot("b")
	title.has_save = false
	title.selected_item = 0
	title.queue_redraw()
	await shot("c")
	print("TITLE OK")
	quit()
