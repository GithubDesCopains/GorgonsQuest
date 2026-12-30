"""World 3 (Mount Olympus): 19 puzzle levels. Run: python Tools/world3_maps.py
then check them: powershell -File Tools/solve_world.ps1 -World 3 -First 1 -Last 19
Rule of thumb for every level: the river is a SINGLE water cell in a wall (or a full column), so only the intended
mechanism can bring the block to it. The solver's "x are not needed" notes catch levels that break this.
"""
from level_builder import build, write

LEVELS = []


def level(*args, **kwargs):
    LEVELS.append(build(3, *args, **kwargs))


# --- 1-4: springs, rotators, belts and vortexes send BLOCKS where the hero cannot push them --------
level(1, "Cloud Steps",
      "A block pushed east is flung north by the spring and drops into the gap in the north wall: the only way across.",
      150, [
          "################",
          "#........u.....#",
          "#..............#",
          "#########~######",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#S.k...........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ], springs=[((9, 8), "up")])

level(2, "Winding Stair",
      "Three turning stones: the block goes east, then north, then west, then north again into the gap above column 4.",
      200, [
          "################",
          "#...u..........#",
          "#..............#",
          "####~###########",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.Sk...........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ], rotators=[((12, 10), -1), ((12, 5), -1), ((4, 5), 1)])

level(3, "Zephyr's Belt",
      "The block meets the belt and rides it north into the gap in the wall.",
      150, [
          "################",
          "#.......u......#",
          "#..............#",
          "########~#######",
          "#.......^......#",
          "#.......^......#",
          "#.......^......#",
          "#.......^......#",
          "#.......^......#",
          "#S.k...........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ])

level(4, "Thunder Gate",
      "A solid wall splits the hall. The vortex carries the hero and the block through it; the block slides on and drops into the river.",
      170, [
          "################",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#.S.k..##...~.u#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "#......##...~..#",
          "################",
      ], warps=[((6, 8), "A"), ((9, 8), "A")])

# --- 5-9: one-way gates, then springs and rotators chained with plates, doors and statues ---------
level(5, "Cloud Toll",
      "The gate in the wall only lets the hero through westward, so the way east is the gap at row 10: slide the block into it.",
      150, [
          "################",
          "#......#.......#",
          "#......#.......#",
          "#..............#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#...u...#",
          "#......#.......#",
          "#.S.k..~.......#",
          "#......#.......#",
          "#......#.......#",
          "#......#.......#",
          "################",
      ], gates=[((7, 3), "left")])

level(6, "Bounce and Turn",
      "The spring throws the block north, the turning stone sends it east, and it drops into the gap in the east wall.",
      180, [
          "################",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........~...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#.u.#",
          "#..........#...#",
          "#.Sk.......#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "################",
      ], springs=[((7, 10), "up")], rotators=[((7, 5), 1)])

level(7, "Weight of the Wind",
      "The spring flings the block north up column 7, where it stops on the plate and holds the door in the east wall open.",
      170, [
          "################",
          "################",
          "################",
          "################",
          "#......1...#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "#............u.#",
          "#..........#...#",
          "#.Sk.......#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "################",
      ], springs=[((7, 10), "up")], doors=[((11, 8), "right", "A")])

level(8, "Twin Gusts",
      "Two springs, two blocks, two gaps. A wall splits the north: each gap leads to its own room and its own urn.",
      200, [
          "################",
          "#....u..#..u...#",
          "#.......#......#",
          "#####~#####~####",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.Sk...k.......#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ], springs=[((5, 10), "up"), ((11, 10), "up")])

level(9, "Turning Tide",
      "The plate is at the end of a corridor the hero cannot enter from below. Slide the block east: the turning stone bends it north up the corridor onto the plate, which opens the door to the urn.",
      170, [
          "################",
          "################",
          "#########1#....#",
          "#########..u...#",
          "#########.#....#",
          "#########.######",
          "#########.######",
          "#...#####.######",
          "#.Sk......######",
          "#...############",
          "################",
          "################",
          "################",
          "################",
          "################",
      ], rotators=[((9, 8), -1)], doors=[((9, 3), "right", "A")])

# --- 10-14: springs and turning stones meet plates, doors, hammers and mirrors -------------------
level(11, "Mirror Stair",
      "The turning stone sends the block north; the mirror at the top bends nothing, it only halts the block under the gap.",
      190, [
          "################",
          "#...u..........#",
          "#..............#",
          "####~###########",
          "#..............#",
          "#..............#",
          "#..\\...........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.Sk...........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ], rotators=[((10, 10), -1), ((10, 6), -1)])

level(10, "Hammer in the Clouds",
      "The hammer head points east: a block pushed down column 5 stops against its side and is thrown east along row 6 into the spring, which flings it north into the gap above column 10.",
      190, [
          "################",
          "#.........u....#",
          "#..............#",
          "##########~#####",
          "#..............#",
          "#....k.........#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.S............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "################",
      ], springs=[((10, 6), "up")], hammers=[((4, 7), "right")])

level(12, "Eagle's Eyrie",
      "A pusher walks around the urn and shoves any statue near it. The vortex carries the block into the east room; the turning stone bends its slide north into the gap above column 10.",
      190, [
          "################",
          "#.........u..B.#",
          "#..............#",
          "##########~#####",
          "#...#..........#",
          "#...#..........#",
          "#...#..........#",
          "#...#..........#",
          "#...#..........#",
          "#Sk.#..........#",
          "#...#..........#",
          "#...#..........#",
          "#...#..........#",
          "#...#..........#",
          "################",
      ], warps=[((3, 9), "A"), ((6, 9), "A")], rotators=[((10, 9), -1)])

level(13, "Double Weight",
      "One door, two plates. Each spring flings a block up its own column onto its plate; both must be held at once.",
      200, [
          "################",
          "################",
          "################",
          "################",
          "#....1..1..#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "#...........u..#",
          "#..........#...#",
          "#.Sk...k...#...#",
          "#..........#...#",
          "#..........#...#",
          "#..........#...#",
          "################",
      ], springs=[((5, 10), "up"), ((8, 10), "up")], doors=[((11, 8), "right", "A")])

level(14, "Eye of the Storm",
      "Two plates, one door. The turning stone bends a block's slide north onto the first plate; the second plate is in a sealed pit: turn the mirror and gaze at the noggle inside.",
      240, [
          "################",
          "#.....1.#......#",
          "#.......#...u..#",
          "#.......#......#",
          "#.k.....#......#",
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
      ], rotators=[((6, 4), -1)], doors=[((7, 6), "right", "A")])

level(15, "Fire on the Mountain",
      "A flame beast and a pusher roam the foot of the mountain. The spring throws the block up column 11, two turning stones carry it west and north into the gap.",
      220, [
          "################",
          "#...u..........#",
          "#..............#",
          "####~###########",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#.Sk...........#",
          "#..............#",
          "#.........B..f.#",
          "#..............#",
          "################",
      ], springs=[((11, 10), "up")], rotators=[((11, 6), -1), ((4, 6), 1)])

level(16, "Storm Gate",
      "A spring flings the first block up onto the plate and opens the gate. Beyond it, the hammer throws the second block north into the river that guards the urn.",
      280, [
          "################",
          "###########u####",
          "########~~~~~~~#",
          "#...1..#.......#",
          "#......#.......#",
          "#......#.k.....#",
          "#S.............#",
          "#......#.......#",
          "#.k....#.......#",
          "#......#.......#",
          "################",
          "################",
          "################",
          "################",
          "################",
      ], springs=[((4, 8), "up")], doors=[((7, 6), "right", "A")], hammers=[((12, 6), "up")])

level(17, "Olympian Relay",
      "Two gaps, two blocks, two routes: the spring flings the first block up column 5; the second rides along row 12 to the turning stone and goes north up column 11. A pusher and a flame beast watch from the south.",
      240, [
          "################",
          "#....u..#..u...#",
          "#.......#......#",
          "#####~#####~####",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..............#",
          "#..k...........#",
          "#S.............#",
          "#..k...........#",
          "#......B..f....#",
          "################",
      ], springs=[((5, 10), "up")], rotators=[((11, 12), -1)])

level(18, "Council of Gods",
      "A chain in one push: the spring throws the block north, the turning stone bends it east, and it drops into the gap in the wall that guards the urn.",
      220, [
          "################",
          "#........#.....#",
          "#........#..u..#",
          "#........#.....#",
          "#........#.....#",
          "#........~.....#",
          "#........#.....#",
          "#........#.....#",
          "#........#.....#",
          "#........#.....#",
          "#.Sk.....#.....#",
          "#........#.....#",
          "#......B.#.....#",
          "#......f.#.....#",
          "################",
      ], springs=[((6, 10), "up")], rotators=[((6, 5), 1)])

level(19, "Summit of Olympus",
      "Last puzzle before the Chimera. The spring flings the first block onto the plate and opens the gate; beyond it, the second block rides the turning stone north and bridges the river to the urn.",
      280, [
          "################",
          "#############u##",
          "#############~##",
          "#...1..#.......#",
          "#......#.......#",
          "#......#.......#",
          "#S.............#",
          "#......#.......#",
          "#.k....#.k.....#",
          "#......#.......#",
          "################",
          "################",
          "################",
          "################",
          "################",
      ], springs=[((4, 8), "up")], rotators=[((13, 8), -1)], doors=[((7, 6), "right", "A")])

# BATCH-END


if __name__ == "__main__":
    for doc in LEVELS:
        write(doc)
