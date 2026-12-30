"""Try a level drawing before it goes into world2_maps.py.

    python Tools/try_level.py <file.txt>

The file holds the level_builder map (15 rows of 16 symbols, see level_builder.py) and, after a line '---', the keyword
arguments of build() as a Python dict, e.g.  {"doors": [((7, 7), "right", "A")], "hammers": [((5, 6), "up")]}.
It writes the level to Data/Levels/_try.json, runs the solver on it and prints the solution step by step, so a drawing that
is too easy (0 or 1 action: the urns are reachable at once) or impossible is seen at once, with the reason.
"""
import ast
import json
import subprocess
import sys
from pathlib import Path

from level_builder import ROOT, build, write

GODOT = r"D:\Godot\Godot_v4.5.1-stable_win64_console.exe"


def main(path):
    text = Path(path).read_text(encoding="utf-8")
    drawing, _, extra = text.partition("---")
    rows = [line.rstrip("\n") for line in drawing.strip("\n").split("\n")]
    kwargs = ast.literal_eval(extra.strip()) if extra.strip() else {}
    doc = build(9, 1, "try", "try", 240, rows, **kwargs)
    out = ROOT / "Data" / "Levels" / "world_9_level_1.json"
    write(doc)
    run = subprocess.run([GODOT, "--headless", "--path", str(ROOT), "--script", "res://Tools/solve_levels.gd", "--", "9", "1", "1"],
                         capture_output=True, text=True, timeout=120, encoding="utf-8", errors="replace")
    for line in run.stdout.splitlines():
        if line.strip() and ("OK" in line[:8] or "FAIL" in line[:8] or "warning" in line or "note" in line or "too easy" in line):
            print(line)
    out.unlink(missing_ok=True)


if __name__ == "__main__":
    main(sys.argv[1])
