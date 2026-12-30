"""World 1 (the Aegean isles): 19 puzzle levels. Run: python Tools/world1_maps.py
then prove them: godot --headless --path . --script res://Tools/solve_levels.gd -- 1 1 19

The world teaches three things and nothing else: shoot an enemy to turn it to stone (Space), push the statue (or a blue
block) so it slides and sinks into the water as a bridge, and raise a stone pillar (Ctrl) in front of you to stop a sliding
block or statue where you want it. Every level is a group of islands in the sea; the urns sit on the far ones.

Symbols (see level_builder.py): ~ water   . ground   # wall   S hero   u urn   k blue block   n noggle (walks right/left)
N noggle (walks down/up)   p pusher (shoves statues within 4 cells)   h wall hugger (cannot be petrified)   G ambrosia
O gorgon orb.
"""
from level_builder import build, write

LEVELS = []


def level(*args, **kwargs):
    LEVELS.append(build(1, *args, **kwargs))


# --- 1-6: shoot an enemy, push the statue, bridge the strait -----------------------------------
level(1, "First Crossing",
      "Two straits of one cell with an islet between them. The first statue sinks in the first strait; the second slides over that bridge, across the islet, and sinks in the second one.",
      130, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~u~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~G.G~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~.......~~~~",
          "~~~~~.......~~~~",
          "~~~~~.n.....~~~~",
          "~~~~~.......~~~~",
          "~~~~~...S...~~~~",
          "~~~~~.......~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(2, "Twin Islets",
      "Two urns. The one on the left is two straits away (an islet carries a bonus between them), the one on the right only one.",
      170, [
          "~~~~~~~~~~~~~~~~",
          "~~~u~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~G..~~~~~~~u~~~",
          "~~~~~~~~~~~~~~~~",
          "~~............~~",
          "~~............~~",
          "~~............~~",
          "~~...n....n...~~",
          "~~............~~",
          "~~.....S......~~",
          "~~............~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(3, "Three Islets",
      "Three urns on three one-cell islets, one strait each: three statues, three bridges.",
      200, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~u~~u~~u~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~.........~~~~",
          "~~~.........~~~~",
          "~~~.........~~~~",
          "~~~..n...n..~~~~",
          "~~~.........~~~~",
          "~~~....S....~~~~",
          "~~~.........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(4, "Stepping Stones",
      "Two straits in a row to the urn on the left (the first islet carries a bonus), and one strait to the urn on the right.",
      200, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~u..~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~G..~~~~~~~u~~~",
          "~~~~~~~~~~~~~~~~",
          "~~............~~",
          "~~............~~",
          "~~...n....n...~~",
          "~~............~~",
          "~~.....S......~~",
          "~~............~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(5, "The Dogleg",
      "East over two straits, then north over two more: four bridges. The statues for the north straits are made on the islets, since the noggle follows you over each bridge.",
      260, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~u~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~...~~",
          "~~~~~~~~~~~~~~~~",
          "~.....~.G.~...~~",
          "~..n..~...~...~~",
          "~.S...~...~...~~",
          "~.....~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(6, "The Pier",
      "A pier of three islets runs east in a straight line, four straits of one cell. Shoot along the row, then push each statue east: it slides over the bridges already built and sinks in the next strait.",
      200, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~.n...~~~~~~~~~~",
          "~S....~.~..~.~u~",
          "~.n...~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

# --- 7-9: the stone pillar (Ctrl) stops a sliding block or statue where you want it ---------------
level(7, "The Pillar",
      "Push the blue block up against the wall, raise a pillar (Ctrl) on the row so the block stops in line with the strait, push it in, then send a statue over the bridge.",
      300, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~.u.~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~...~~~~~~~",
          "~~~~#~~~~~~~~~~~",
          "~~~........~~~~~",
          "~~~........~~~~~",
          "~~~........~~~~~",
          "~~~.k#.....~~~~~",
          "~~~S.....n.~~~~~",
          "~~~........~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ], pillars={"max": 1, "cells": [[8, 7]]})

level(8, "Two Cells of Sea",
      "The strait is two cells wide. Stop the block under the strait with a pillar (Ctrl), push it in, then slide a statue over the bridge to sink one cell further.",
      320, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~u~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~#~~~~~~~~~",
          "~~~~.........~~~",
          "~~~~.........~~~",
          "~~~~.........~~~",
          "~~~~..k......~~~",
          "~~~~S........~~~",
          "~~~~.....n...~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ], pillars={"max": 1, "cells": [[11, 7]]})

# --- 9-19: only statues and bridges again, now with walls, more islets and the gorgon orb --------
level(9, "The Wall",
      "A wall of stone splits the island in two. Walk round it at the top or the bottom; each side sends two statues north over its own islet, one strait of one cell at a time.",
      220, [
          "~~~~~~~~~~~~~~~~",
          "~~~u~~~~~~~~u~~~",
          "~~~~~~~~~~~~~~~~",
          "~~G..~~~~~~..G~~",
          "~~~~~~~~~~~~~~~~",
          "~~............~~",
          "~~..n..#..n...~~",
          "~~.....#......~~",
          "~~.....#......~~",
          "~~.....#......~~",
          "~~.....#......~~",
          "~~.....#......~~",
          "~~.....S......~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(10, "Diamond Isle",
      "A diamond isle with an islet on each side, and a second one beyond it: the urns sit at the far ends. Send the statues west and east along the middle row; the orb turns every noggle to stone at once.",
      240, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~..~~~~~~~",
          "~~~~~~.O..~~~~~~",
          "~~~G~....n.~G~~~",
          "u~..~......~..~u",
          "~~~~~.n....~~~~~",
          "~~~~~~.S..~~~~~~",
          "~~~~~~~..~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(11, "Cross Isle",
      "A cross-shaped isle with a stone beyond each arm. The left one has an islet in the way: two straits there, one to the right and one to the top. Four bridges, three urns.",
      220, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~u~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~...~~~~~~~~",
          "~~~~~...~~~~~~~~",
          "~~~~~...~~~~~~~~",
          "~~~~~~.~~~~~~~~~",
          "~u~.~.....~u~~~~",
          "~~~~..n.n.~~~~~~",
          "~~~~...S..~~~~~~",
          "~~~~~~...~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(12, "Aerial Pass",
      "A ring of ground round two islets, and a stone above each end of the ring. Each islet and each stone has its own strait of one cell: four bridges, four urns.",
      220, [
          "~~~~~~~~~~~~~~~~",
          "~~~~u~~~~~~u~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~............~~",
          "~~............~~",
          "~~...~~~~~~~..~~",
          "~~...~u.~.u~..~~",
          "~~...~..~..~..~~",
          "~~...~..~..~..~~",
          "~~...~~~~~~~..~~",
          "~~.n.......n..~~",
          "~~......S.....~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(13, "Cracked Wall",
      "A wall of stone splits the isle, with a gap at the bottom. Two islets lie to the north, each with a stone beyond it: send the statues up the columns, four bridges in all.",
      230, [
          "~~~~~~~~~~~~~~~~",
          "~~~u~~~~~~~~u~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~..~~~~~~..~~~",
          "~~~..~~~~~~..~~~",
          "~~~~~~~~~~~~~~~~",
          "~~............~~",
          "~~.....#......~~",
          "~~..n..#......~~",
          "~~.....#...n..~~",
          "~~.....#......~~",
          "~~.....S......~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(14, "Violet Gate",
      "A row of violet tiles splits the isle: only the hero crosses it, noggles stay on their side. The pusher on the north side makes the statues for the bridges. Four bridges, three urns.",
      230, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~u~~~~~~~",
          "~~~~~~u~~~u~~~~~",
          "~~~~~~.~.~.~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~........~~~~",
          "~~~....p.....~~~",
          "~~~vvvvvvvvvv~~~",
          "~~~.n......n.~~~",
          "~~~~...S....~~~~",
          "~~~~~......~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(15, "Grand Crossing",
      "Four urns on four islets, one strait of one cell each (two of them in a chain), a pillar of stone in the middle of the isle and a jumper among the noggles.",
      300, [
          "~~~~~~~~~~~~~~~~",
          "~~~u~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~u..~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~........~~~~u~",
          "~~..n.....~~~~~~",
          "~~...##...~~..~~",
          "~~...##...~~~~~~",
          "~~..j.....~~.u~~",
          "~~.....S..~~~~~~",
          "~~........~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(16, "Stepping Stones",
      "Three islets in a chain to the north, two more beyond them: five bridges. The isle is small, so the statues have to be made on the islets in turn.",
      300, [
          "~~~~~~~~~~~~~~~~",
          "~~~~u~~~~~u~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~..~~~~..~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~..~~..~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~........~~~~",
          "~~~..n....n..~~~",
          "~~~.....S....~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(17, "Marble Shore",
      "The row in the middle is polished marble: the hero slides along it until something stops him. Send statues from the isle to the islets on the north, five bridges in all.",
      280, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~u~~u~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~..~~..~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~..........~~~",
          "~~~..n....n..~~~",
          "~~~..........~~~",
          "~~~S::::::::.~~~",
          "~~~~~.....~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(18, "Belt Line",
      "A belt carries the hero east along the middle row, and the way back is on foot. Two urns on islets to the north need bridges; the third sits at the end of the belt.",
      300, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~u~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~u~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~..........~~~",
          "~~~.n........~~~",
          "~~~.>>>>>>.u.~~~",
          "~~~..........~~~",
          "~~~..S.......~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(19, "Last Garden",
      "Two vortexes are shortcuts from the isle to the islets in the north, where the urns are one strait away; the urn in the middle needs a bridge from the isle. Without the vortexes the way is three more bridges.",
      260, [
          "~~~~~~~~~~~~~~~~",
          "~~~~u~~u~~u~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~...~..~...~~~",
          "~~~...~..~...~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~..~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~..........~~~",
          "~~~.n......n.~~~",
          "~~~....S.....~~~",
          "~~~..........~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ], warps=[((4, 8), "A"), ((4, 4), "A"), ((11, 8), "B"), ((11, 4), "B")])

# BATCH-STATUES-END
# BATCH-END


if __name__ == "__main__":
    for doc in LEVELS:
        write(doc)
