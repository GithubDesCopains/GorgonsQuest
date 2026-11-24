extends SceneTree

## In the real game scene: the world theme starts and keeps playing across levels of one world, changes with the world,
## the boss theme replaces it in a boss arena and the world theme comes back.

var failures: Array[String] = []

func _init():
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func run():
	var main = load("res://Scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var gm = main.get_node("GameManager")
	var sm = gm.sound_manager
	check(sm != null and sm.music_player != null, "the game must have a sound manager with a music player")
	if sm == null:
		finish()
		return

	gm.level_manager.load_level(1, 4)
	await create_timer(0.5).timeout
	check(sm.music_player.playing and sm.is_world_music_playing(1), "world 1 must be playing its theme")
	var first_stream = sm.music_player.stream
	var position_before: float = sm.music_player.get_playback_position()
	await create_timer(0.7).timeout
	gm.level_manager.load_level(1, 5)
	await create_timer(0.3).timeout
	check(sm.music_player.stream == first_stream and sm.music_player.get_playback_position() > position_before, "going to the next level of the same world must not restart the music")

	gm.level_manager.load_level(2, 1)
	await create_timer(0.5).timeout
	check(sm.is_world_music_playing(2) and sm.music_player.stream != first_stream, "world 2 must switch to its own theme")

	gm.level_manager.load_level(2, Constants.BOSS_LEVEL)
	await create_timer(0.6).timeout
	check(sm.boss_music_active and sm.music_player.playing, "the boss arena must play the boss theme")
	var boss_stream = sm.music_player.stream
	check(boss_stream != first_stream, "the boss theme must not be a world theme")

	sm.end_boss_music(2)
	await create_timer(0.3).timeout
	check(not sm.boss_music_active and sm.is_world_music_playing(2), "when the boss falls the world theme must come back")

	var bus := AudioServer.get_bus_index("Music")
	check(bus >= 0 and not AudioServer.is_bus_mute(bus), "the Music bus must exist and be audible by default")
	finish()

func finish() -> void:
	if failures.is_empty():
		print("✅ Music integration: world themes play and persist, boss theme takes over and gives back")
		quit(0)
	else:
		for message in failures:
			push_error("MUSIC: " + message)
			print("MUSIC: " + message)
		quit(1)
