"""World 2 (Underworld of Hades): 19 puzzle levels. Run: python Tools/world2_maps.py
then check them: godot --headless --path . --script res://Tools/solve_levels.gd -- 2 1 19
"""
from level_builder import build, write

LEVELS = []


def level(*args, **kwargs):
    LEVELS.append(build(2, *args, **kwargs))


# --- 1-3: the basics again, on a bigger stage ------------------------------------------------
level(1, "Styx Landing",
      "Recap: three islands on the river Styx. The one-cell strait needs one statue, the two-cell strait needs two.",
      170, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~u......u~~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~n......u~~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~........~~~~",
          "~~~..........~~~",
          "~~~.S.......n~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(2, "Charon's Ferry",
      "Recap of heavy blocks: a block stopped by the wall lines up with the strait; a statue finishes the crossing.",
      190, [
          "~~~~~~~~~~~~~~~~",
          "~~~~u......u~~~~",
          "~~~~...u....~~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~........~~~~",
          "~~~..........~~~",
          "~~~..........~~~",
          "~~~..........~~~",
          "~~~S.k..#....~~~",
          "~~~.........n~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(3, "Asphodel Run",
      "Recap of vortexes: step on the vortex and it carries the hero over the river to the far meadow. The polished lane is only a fast way to reach it.",
      170, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~u.....~~..u.~~",
          "~~......~~.....~",
          "~~......~~.....~",
          "~~......~~.....~",
          "~S::::..~~.....~",
          "~~......~~.....~",
          "~~......~~.....~",
          "~~......~~.....~",
          "~~u.....~~..u.~~",
          "~~~B....~~.....~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ], warps=[((6, 6), "A"), ((10, 6), "A")])

# --- 4-6: doors, plates and hammers, one at a time ---------------------------------------------
# --- 4-6: doors and plates, then hammers ------------------------------------------------------
# Block puzzles carry no walking enemy: the solver would let it make free statues and hide a broken puzzle.
level(4, "Gate of Tartarus",
      "A wall splits the hall; its only gap is shut by a door. Push the block against the wall so it rests on the plate.",
      150, [
          "################",
          "#......#.......#",
          "#......#.......#",
          "#..............#",
          "#......#.......#",
          "#S.k..1#.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#...u...#",
          "#......#.......#",
          "#......#...u...#",
          "#......#.......#",
          "################",
      ], doors=[((6, 3), "right", "A")])

level(5, "Twin Plates",
      "One door, two plates: both plates must be held at once, so both blocks go against the wall.",
      190, [
          "################",
          "#......#.......#",
          "#......#.......#",
          "#..k..1#...u...#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#S.............#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#..k..1#...u...#",
          "#......#.......#",
          "#......#.......#",
          "################",
      ], doors=[((7, 7), "left", "A")])

level(6, "Hephaestus' Anvil",
      "The only way to the urn is the gap in the north wall. Push the block into the hammer: its swing turns the block north.",
      170, [
          "################",
          "#####u##########",
          "#~~~~~~~~~~~~~~#",
          "#..............#",
          "#..............#",
          "#..k...........#",
          "#..............#",
          "#..............#",
          "#.S............#",
          "#..............#",
          "#..............#",
          "#...........u..#",
          "#..............#",
          "#..............#",
          "################",
      ], hammers=[((6, 6), "up")])

# --- 7-9: mirrors ---------------------------------------------------------------------------------
# Level 7 teaches rotating a mirror (press E when facing it). The hero must turn it, stand west, and gaze east:
# the beam bends down, petrifies the noggle, and the statue holds the plate that opens the door.
# The game explains this with an on-screen hint; that hint appears because this is the first level with a mirror.
level(7, "Hall of Mirrors",
      "The urns are behind a door held open by a plate in a sealed pit where a noggle sleeps. The mirror faces the wrong way: stand east of it, face it and press E to turn it, then gaze west: the beam bends down into the pit and the statue holds the plate.",
      180, [
          "################",
          "#......#.......#",
          "#......#.......#",
          "#.u....#.......#",
          "#......#.......#",
          "#....u.#.......#",
          "#..............#",
          "#....u.#...S...#",
          "#......#.......#",
          "#......#\\......#",
          "########1#######",
          "########N#######",
          "################",
          "################",
          "################",
      ], doors=[((7, 6), "left", "A")])
# Level 8: a mirror also stops a sliding block. Two gaps need two blocks; the mirror halts each one under its gap.
level(8, "Twin Gaps",
      "Two gaps, two blocks. Each mirror halts a block under the gap it must fill. Turn the mirror to redirect the beam if you need to reach the second noggle.",
      230, [
          "################",
          "###u######u#####",
          "#~~~~~~~~~~~~~~#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.S............#",
          "#....k.....\\...#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.\\......k.....#",
          "#..............#",
          "################",
      ])

# Level 9: three mirrors, three gaps, three blocks. No beam needed: pure mirror-as-stopper.
level(9, "Echo Chamber",
      "Three mirrors, three gaps, three blocks. Each block stops against the mirror directly under its gap. Plan each push: a block past its mirror is wasted.",
      240, [
          "################",
          "###u###u###u####",
          "#~~~~~~~~~~~~~~#",
          "###..........###",
          "###..........###",
          "###.k...\\....###",
          "###..........###",
          "###....Sk...\\###",
          "###..........###",
          "###....k.....###",
          "###..........###",
          "################",
          "################",
          "################",
          "################",
      ])

# --- 10-12: mechanisms chained: hammer -> plate -> door, statue -> plate -> door ------------------
level(10, "Forge Gate",
      "The door on the east wall opens only while a block rests on the plate at the top of column 5. Strike the block with the hammer: it flies north.",
      180, [
          "################",
          "#....1...#.....#",
          "#........#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#..k.....#.....#",
          "#........#.....#",
          "#........#.....#",
          "#.S............#",
          "#........#.....#",
          "#........#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#........#.....#",
          "################",
      ], doors=[((8, 8), "right", "A")], hammers=[((6, 6), "up")])

level(11, "Weight of Stone",
      "A petrified noggle can hold a plate too. Gaze at the noggle in column 5, walk round it and shove its statue south onto the plate.",
      200, [
          "################",
          "#........#.....#",
          "#........#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#....N.........#",
          "#........#.....#",
          "#........#.....#",
          "#........#.....#",
          "#.S......#.....#",
          "#........#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#....1...#.....#",
          "################",
      ], doors=[((8, 5), "right", "A")])

level(12, "Pit of Echoes",
      "A noggle is sealed in a pit that holds the plate. The mirror starts facing the wrong way: turn it, stand west of it and gaze east, and the beam bends down into the pit.",
      200, [
          "################",
          "#.......#......#",
          "#.......#...u..#",
          "#.......#......#",
          "#.......#......#",
          "#.......#......#",
          "#.S............#",
          "#.......#......#",
          "#.......#...u..#",
          "#.../####......#",
          "####1####......#",
          "####N####......#",
          "#########......#",
          "#########..u...#",
          "################",
      ], doors=[((7, 6), "right", "A")])

level(13, "Two Keys",
      "One door, two plates. Slide the block east onto the first plate; make the statue in the sealed pit for the second.",
      240, [
          "################",
          "#.......#......#",
          "#.......#...u..#",
          "#..k...1#......#",
          "#.......#......#",
          "#.......#......#",
          "#.S............#",
          "#.......#......#",
          "#.......#...u..#",
          "#.../####......#",
          "####1####......#",
          "####N####......#",
          "#########......#",
          "#########..u...#",
          "################",
      ], doors=[((7, 6), "right", "A")])

level(14, "Twin Anvils",
      "Two gaps, two hammers. Each block slides east into the side of a hammer head, which sends it north up the column of its gap.",
      200, [
          "################",
          "###u#######u####",
          "#~~~~~~~~~~~~~~#",
          "#..............#",
          "#..............#",
          "#.k......k.....#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#......S.......#",
          "#..............#",
          "#..............#",
          "#......u.......#",
          "#..............#",
          "################",
      ], hammers=[((4, 6), "up"), ((12, 6), "up")])

level(15, "Double Lock",
      "Door A opens when the hammer sends the block onto its plate. Beyond it, a statue made in the pit of column 12 holds plate B and opens the way north.",
      260, [
          "################",
          "#....1...#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#........#.....#",
          "#..k.....#.....#",
          "#........###.###",
          "#........#.....#",
          "#.S............#",
          "#........#....u#",
          "#........#.....#",
          "#........#.....#",
          "#........###2###",
          "#........###N###",
          "################",
      ], doors=[((8, 8), "right", "A"), ((12, 6), "up", "B")], hammers=[((6, 6), "up")])

# --- 16-19: everything together, with the full bestiary around ----------------------------------
level(16, "River of Fire",
      "A flame beast burns statues next to it, a jumper hops about. Bridge the Styx in two places with a block and a statue.",
      230, [
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~u......u~~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~........~~~~",
          "~~~..........~~~",
          "~~~.S..k.....~~~",
          "~~~..........~~~",
          "~~~j........f~~~",
          "~~~~........~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
          "~~~~~~~~~~~~~~~~",
      ])

level(17, "Cerberus' Kennel",
      "Two gaps, two blocks. The hammer sends the first north up its column; the second is halted by the mirror under the second gap. A birdie and a flame beast patrol the hall.",
      260, [
          "################",
          "###u####u#######",
          "#~~~~~~~~~~~~###",
          "#............###",
          "#...........B###",
          "#Sk..........###",
          "#............###",
          "#............###",
          "#....k...\\...###",
          "#...........f###",
          "################",
          "################",
          "################",
          "################",
          "################",
      ], hammers=[((4, 6), "up")])

level(18, "Judgment Hall",
      "One door, three plates: two blocks slid against the wall hold two of them, a statue made in the sealed pit holds the third.",
      300, [
          "################",
          "#.......#......#",
          "#.......#...u..#",
          "#..k...1#......#",
          "#.......#......#",
          "#..k...1#......#",
          "#.S............#",
          "#.......#......#",
          "#.......#...u..#",
          "#.../####......#",
          "####1####......#",
          "####N####......#",
          "#########......#",
          "#########..u...#",
          "################",
      ], doors=[((7, 6), "right", "A")])

level(19, "Gates of Hades",
      "Last puzzle before the Hydra. A block on the plate opens the gate; beyond it, the hammer sends the second block north to bridge the river to the urn.",
      280, [
          "################",
          "###########u####",
          "########~~~~~~~#",
          "#.k...1#.......#",
          "#......#.......#",
          "#......#.k.....#",
          "#.S............#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "################",
          "################",
          "################",
          "################",
          "################",
      ], doors=[((7, 6), "right", "A")], hammers=[((12, 6), "up")])

# BATCH-END


if __name__ == "__main__":
    for doc in LEVELS:
        write(doc)
