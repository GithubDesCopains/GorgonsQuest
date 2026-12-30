extends SceneTree

## Draws Polyphemus in every pose and phase, plus the 8 idle frames, and saves Tools/cyclops_smoke.png.
## Run with a window (not --headless): godot --path . --script Tools/cyclops_smoke.gd

func _init() -> void:
	await process_frame   # nodes added before the tree runs get _ready (and process) later, undoing set_process(false)
	var holder := Node2D.new()
	root.add_child(holder)
	var bg := ColorRect.new()
	bg.color = Color("F3E6C0")
	bg.size = Vector2(1920, 1080)
	holder.add_child(bg)
	var poses := ["idle", "stomp_windup", "stomp", "throw_windup", "throw", "raise", "roar", "hurt"]
	var art_script = load("res://Scripts/cyclops_art.gd")
	for level in range(1, 4):
		for i in poses.size():
			var art := Node2D.new()
			art.set_script(art_script)
			art.phase_level = level
			art.pose = poses[i]
			art.scale = Vector2(0.8, 0.8)
			art.position = Vector2(110 + i * 230, 130 + (level - 1) * 230)
			holder.add_child(art)
			art.set_process(false)
			art._frame = 1
			art.queue_redraw()
	# The idle loop: 8 frames, phase 1 (the last one is the blink).
	for i in 8:
		var art := Node2D.new()
		art.set_script(art_script)
		art.scale = Vector2(0.8, 0.8)
		art.position = Vector2(110 + i * 230, 850)
		holder.add_child(art)
		art.set_process(false)
		art._frame = i
		art.queue_redraw()
	for i in 4:
		await process_frame
	var image := root.get_texture().get_image()
	image.save_png("res://Tools/cyclops_smoke.png")
	print("CYCLOPS SMOKE OK ", image.get_size())
	quit()
