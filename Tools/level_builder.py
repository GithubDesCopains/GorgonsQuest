"""Builds level JSON files from ASCII maps (15 rows x 16 columns). Used by Tools/world2_maps.py.

Map symbols (every symbol that is not terrain also leaves plain ground under it):
    ~ water   # wall   . ground   i ice   b breakable pillar   : slippery floor   v violet tile (hero only)   o hole
    S hero start   u soul urn   k push block   / \\ mirror   1 2 3 switch plate (ids A B C)
    n noggle (right/left)   N noggle (down/up)   p pusher (shoves statues within 4 cells)   j jumper   h wall hugger (cannot be petrified)   d hades shadow   f flame beast
    > < ^ V conveyor belt   G ambrosia   O gorgon orb
Doors, hammers, warps, springs, rotators (pos, +1/-1) and one-way gates (pos, dir) are passed as keyword lists because they sit on edges or need a partner.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Data" / "Levels"

TERRAIN = set("~#.ibvo")   # v violet tile (hero only), o hole (nobody walks on it)
SPAWNERS = {
    "n": ("noggle", ["right", "left"], 5.2), "N": ("noggle", ["down", "up"], 5.2),
    "j": ("jumper", ["right", "left"], 8.0), "h": ("wall_hugger", ["right", "left"], 8.0),
    "p": ("pusher", ["right", "left"], 8.0), "d": ("hades_shadow", ["right", "left"], 10.0), "f": ("flame_beast", ["right", "left"], 10.0),
}
BELTS = {">": "right", "<": "left", "^": "up", "V": "down"}
PLATES = {"1": "A", "2": "B", "3": "C"}


def build(world, number, name, note, time_limit, rows, doors=(), hammers=(), warps=(), springs=(), rotators=(), gates=(), pillars=None, summons=None):
    cols = len(rows[0])
    assert 3 <= len(rows) <= 200 and 3 <= cols <= 200, f"level {number}: {len(rows)} rows x {cols} columns"
    doc = {"world": world, "level": number, "name": name, "source_note": note, "time_limit": time_limit,
           "player_start": None, "grid": [], "soul_urns": [], "enemies": [], "spawners": [],
           "springs": [{"pos": list(p), "direction": d} for p, d in springs], "rotators": [{"pos": list(p), "quarter_turns": q} for p, q in rotators],
           "warps": [{"pos": list(p), "pair_id": pid} for p, pid in warps],
           "slippery_tiles": [], "one_way_gates": [{"pos": list(p), "direction": d} for p, d in gates], "conveyors": [], "push_blocks": [], "bonus_items": [],
           "mirrors": [], "switches": [],
           "doors": [{"pos": list(p), "direction": d, "id": i} for p, d, i in doors],
           "hammers": [{"pos": list(p), "direction": d} for p, d in hammers]}
    # Solver-only hints, ignored by the game: pillars = {"max": N, "cells": [[x, y], ...]} lets the proof use the hero's
    # stone pillar (Ctrl) on those cells; summons = N asks for the exact search with N statues (slow past 2).
    if pillars:
        doc["pillars"] = pillars
    if summons:
        doc["summons"] = summons
    for y, row in enumerate(rows):
        assert len(row) == cols, f"level {number} row {y} has {len(row)} columns, expected {cols}: {row!r}"
        grid_row = ""
        for x, ch in enumerate(row):
            pos = [x, y]
            if ch == "S":
                doc["player_start"] = pos
            elif ch == "u":
                doc["soul_urns"].append(pos)
            elif ch == "k":
                doc["push_blocks"].append(pos)
            elif ch in "/\\":
                doc["mirrors"].append({"pos": pos, "orientation": "slash" if ch == "/" else "backslash"})
            elif ch in PLATES:
                doc["switches"].append({"pos": pos, "id": PLATES[ch]})
            elif ch in SPAWNERS:
                kind, pattern, interval = SPAWNERS[ch]
                doc["spawners"].append({"type": kind, "pos": pos, "pattern": pattern, "interval": interval})
            elif ch in BELTS:
                doc["conveyors"].append({"pos": pos, "direction": BELTS[ch]})
            elif ch == ":":
                doc["slippery_tiles"].append(pos)
            elif ch == "G":
                doc["bonus_items"].append({"kind": "ambrosia", "pos": pos})
            elif ch == "O":
                doc["bonus_items"].append({"kind": "gorgon_orb", "pos": pos})
            elif ch not in TERRAIN:
                raise ValueError(f"level {number}: unknown symbol {ch!r} at {pos}")
            grid_row += ch if ch in TERRAIN else "."
        doc["grid"].append(grid_row)
    assert doc["player_start"], f"level {number} has no hero start"
    if (cols, len(rows)) != (16, 15):   # a level the size of one screen keeps the old format (no cols/rows)
        head = ("world", "level", "name", "source_note", "time_limit")
        doc = {**{k: doc[k] for k in head}, "cols": cols, "rows": len(rows), **{k: v for k, v in doc.items() if k not in head}}
    return doc


def _inline(value):
    return json.dumps(value, ensure_ascii=False, separators=(", ", ": "))


def write(doc):
    """Same layout as the hand-written levels: one line per entry, grid one row per line."""
    lines = ["{"]
    keys = list(doc)
    for index, key in enumerate(keys):
        value = doc[key]
        tail = "," if index < len(keys) - 1 else ""
        if key == "grid":
            lines.append('\t"grid": [\n' + ",\n".join("\t\t" + json.dumps(row) for row in value) + "\n\t]" + tail)
        elif isinstance(value, list) and value and isinstance(value[0], dict):
            lines.append(f'\t"{key}": [\n' + ",\n".join("\t\t" + _inline(entry) for entry in value) + "\n\t]" + tail)
        else:
            lines.append(f'\t"{key}": {_inline(value)}{tail}')
    lines.append("}")
    path = OUT / f"world_{doc['world']}_level_{doc['level']}.json"
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("wrote", path.relative_to(ROOT))
