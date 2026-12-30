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
		# A level may allow the hero to raise pillars: "pillars": {"max": N, "cells": [[x, y], ...]} lists how many he may keep
		# and where the author expects them (the search is exact, so a short list keeps it fast). The level file ignores it.
		# World 1 is proved with the quick closure search (is it winnable?). Its exact length is only measured on request:
		# "summons": N in the level file (the search makes one statue per shot, 5 ms per state: N = 2 is about 8 s on one
		# island, N = 3 is already minutes). Pillars always need the exact search.
		var options: Dictionary = {"max_summons": int(doc.get("summons", 1)) if doc is Dictionary else 1}
		if doc is Dictionary and doc.has("summons"):
			options["force_exact"] = true
		var pillars: Dictionary = doc.get("pillars", {}) if doc is Dictionary else {}
		if not pillars.is_empty():
			options["max_pillars"] = int(pillars.get("max", 1))
			options["pillar_cells"] = pillars.get("cells", [])
			options["max_nodes"] = int(pillars.get("max_nodes", 120000))
		var result: Dictionary = LevelSolver.solve_document(doc, options)
		var warnings: Array = load("res://Scripts/level_checker.gd").check(doc)
		var ok: bool = result.get("status", "") == "solvable" and warnings.is_empty()
		# Difficulty floor: a level solved in fewer actions than this is too easy for its place in the world.
		var floor_actions := _min_actions(world, level_number)
		var actions := int(result.get("actions", 0))
		if ok and result.get("mode", "") == "exact" and actions < floor_actions:
			ok = false
			print("      too easy: %d actions, a level %d-%d needs at least %d" % [actions, world, level_number, floor_actions])
		# The first levels stay simple but must take a while: a floor on the statues that have to be sunk (closure mode).
		var floor_bridges := _min_bridges(world, level_number)
		if ok and result.get("mode", "") == "closure" and int(result.get("needed", 0)) < floor_bridges:
			ok = false
			print("      too short: %d bridges needed, a level %d-%d needs at least %d" % [int(result.get("needed", 0)), world, level_number, floor_bridges])
		if not ok:
			failures += 1
		print("%2d  %s  %s  %s  (%d ms)" % [level_number, "OK  " if ok else "FAIL", str(doc.get("name", "")), _summary(result), Time.get_ticks_msec() - started])
		for warning in warnings:
			print("      warning: %s" % warning)
		if ok:
			for note in _unneeded(doc):
				print("      note: %s" % note)
				# World 2 exists to teach mirrors and hammers: a level that carries one it never needs, or one that is only
				# a wall, does not teach it. Count that as a defect, not a remark.
				if world == 2 and (note == "hammers are not needed" or note == "doors are not needed" or note == "mirrors only act as walls" and level_number >= 10):
					ok = false
					failures += 1
	print("RESULT: %d problem(s)" % failures)
	quit(1 if failures > 0 else 0)

const WORLD_1_MIN_BRIDGES := [2, 3, 3, 3, 4, 4, 0, 0, 4, 4, 4, 4, 4, 4, 5, 5, 4, 4, 4]   # world 1: statues to sink, growing a little each level (7 and 8 need a pillar: the exact search counts their actions instead)

func _min_bridges(world: int, level_number: int) -> int:
	if world == 1 and level_number >= 1 and level_number <= WORLD_1_MIN_BRIDGES.size():
		return WORLD_1_MIN_BRIDGES[level_number - 1]
	return 0

func _min_actions(world: int, level_number: int) -> int:
	if world == 9:
		return 6   # drawings tried with Tools/try_level.py must already meet the hardest floor
	"""Shortest solution a level must have (hero actions that change the puzzle: pushes, turns, gazes). World 2 was too
	easy (1 to 5). Only enforced where the solver is exact: the closure mode has no action count."""
	if world == 1:
		# The Aegean isles: the shortest solution must grow level after level (shoot + shove = 2 actions is the floor).
		return mini(2 + (level_number - 1) * 2 / 3, 14)
	if world != 2:
		return 0
	if level_number <= 7:
		return 1    # the first levels of a mechanism stay short on purpose: they teach it (7 = the first mirror)
	if level_number <= 12:
		return 4
	return 6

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
	if result.has("needed"):
		parts.append("%d bridges" % int(result["needed"]))
	if result.has("nodes"):
		parts.append("%d nodes" % int(result["nodes"]))
	if result.has("solution"):
		parts.append("[" + ", ".join(PackedStringArray(result["solution"])) + "]")   # the shortest solution, step by step
	for key in ["reason", "unreached", "error"]:
		if result.has(key):
			parts.append("%s=%s" % [key, str(result[key])])
	return " ".join(parts)
