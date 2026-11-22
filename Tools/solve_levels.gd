extends SceneTree

## Solves and checks level files. Usage:
##   godot --headless --path . --script res://Tools/solve_levels.gd -- <world> [first] [last]
## Prints, per level: solver status, shortest solution length and the checker's warnings. Then, for levels with doors,
## hammers or mirrors, it removes that mechanism and solves again: a level that stays solvable does not need it.

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var world := int(args[0]) if args.size() > 0 else 1
	var first := int(args[1]) if args.size() > 1 else 1
	var last := int(args[2]) if args.size() > 2 else Constants.LEVELS_PER_WORLD - 1
	var failures := 0
	for level_number in range(first, last + 1):
		var path := "res://Data/Levels/world_%d_level_%d.json" % [world, level_number]
		if not FileAccess.file_exists(path):
			print("%2d  MISSING" % level_number)
			failures += 1
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		var started := Time.get_ticks_msec()
		var result: Dictionary = LevelSolver.solve_document(doc)
		var warnings: Array = load("res://Scripts/level_checker.gd").check(doc)
		var ok: bool = result.get("status", "") == "solvable" and warnings.is_empty()
		if not ok:
			failures += 1
		print("%2d  %s  %s  %s  (%d ms)" % [level_number, "OK  " if ok else "FAIL", str(doc.get("name", "")), _summary(result), Time.get_ticks_msec() - started])
		for warning in warnings:
			print("      warning: %s" % warning)
		if ok:
			for note in _unneeded(doc):
				print("      note: %s" % note)
	print("RESULT: %d problem(s)" % failures)
	quit(1 if failures > 0 else 0)

func _unneeded(doc: Dictionary) -> Array:
	"""Mechanisms the level carries but could be finished without."""
	var notes: Array = []
	# One-way gates only restrict the hero, so a level stays solvable without them: they are not tested here.
	for key in ["warps", "springs", "slippery_tiles", "conveyors", "rotators"]:
		if not doc.get(key, []).is_empty():
			var without: Dictionary = doc.duplicate(true)
			without[key] = []
			if LevelSolver.solve_document(without).get("status", "") == "solvable":
				notes.append("%s are not needed" % key)
	if not doc.get("doors", []).is_empty():
		var shut: Dictionary = doc.duplicate(true)
		shut.erase("switches")   # no plate is ever held, so every door stays shut
		if LevelSolver.solve_document(shut).get("status", "") == "solvable":
			notes.append("doors are not needed")
	if not doc.get("hammers", []).is_empty():
		var bare: Dictionary = doc.duplicate(true)
		bare.erase("hammers")
		if LevelSolver.solve_document(bare).get("status", "") == "solvable":
			notes.append("hammers are not needed")
	if not doc.get("mirrors", []).is_empty():
		var walled: Dictionary = doc.duplicate(true)
		for mirror in walled["mirrors"]:   # a wall in its place still stops blocks but can no longer bend the gaze
			var row: String = walled["grid"][mirror["pos"][1]]
			walled["grid"][mirror["pos"][1]] = row.substr(0, mirror["pos"][0]) + "#" + row.substr(mirror["pos"][0] + 1)
		walled.erase("mirrors")
		if LevelSolver.solve_document(walled).get("status", "") == "solvable":
			notes.append("mirrors only act as walls")
	return notes

func _summary(result: Dictionary) -> String:
	var parts := [str(result.get("status", "?")), str(result.get("mode", ""))]
	if result.has("actions"):
		parts.append("%d actions" % int(result["actions"]))
	if result.has("nodes"):
		parts.append("%d nodes" % int(result["nodes"]))
	for key in ["reason", "unreached", "error"]:
		if result.has(key):
			parts.append("%s=%s" % [key, str(result[key])])
	return " ".join(parts)
