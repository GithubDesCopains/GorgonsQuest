"""World 4 (the Minotaur's labyrinth): 19 big scrolling mazes. Run: python Tools/world4_maps.py
Rules and guarantees are in maze_builder.py. A maze of w x h rooms is (2w+1) x (2h+1) tiles.
Check: powershell -File Tools/solve_world.ps1 -World 4 -First 1 -Last 19 -Limit 240
(the solver may time out on the biggest ones; loading and the unreachable-urn check always run).
"""
from level_builder import write
from maze_builder import make_level

LEVELS = []


def level(*args, **kwargs):
    LEVELS.append(make_level(*args, **kwargs))


#     n  name                         note                                                              w   h  seed gates spawners
level(1, "Threshold of the Labyrinth", "A first maze wider than the screen: it scrolls sideways. One river cuts the way.", 15, 7, 101, 1, 1)
level(2, "Winding Corridors", "Longer corridors, still one river. Use a straight stretch to push a statue into the water.", 17, 7, 102, 1, 1)
level(3, "The Descent", "The maze now scrolls down as well as sideways.", 14, 10, 103, 1, 1)
level(4, "Two Rivers", "Two rivers cut the maze: each needs its own statue.", 15, 8, 104, 2, 2)
level(5, "Hall of Echoes", "A bigger maze, two rivers, and a birdie that never makes a statue.", 14, 11, 105, 2, 2, extras=["B"])
level(6, "Bronze Gate", "A vortex joins two dead ends: a shortcut inside one part of the maze.", 18, 9, 106, 2, 2, warps=1)
level(7, "Minotaur's Tracks", "Tall and narrow: a jumper hunts in the dead ends.", 12, 15, 107, 2, 2, extras=["j"])
level(8, "The Long Way", "Three rivers along a very long way.", 22, 9, 108, 3, 3)
level(9, "Ariadne's Thread", "A wall hugger follows the walls, three rivers cross the path.", 17, 14, 109, 3, 3, extras=["h"])
level(10, "Bone Gallery", "Wide and low, with a shadow that only moves when your back is turned.", 25, 10, 110, 3, 3, extras=["d"], warps=1)
level(11, "The Pit", "A deep maze, three rivers, a flame beast that melts statues beside it.", 16, 17, 111, 3, 4, extras=["f"])
level(12, "Crossroads of Crete", "Four rivers, two kinds of enemy.", 24, 12, 112, 4, 4, extras=["B", "j"])
level(13, "Daedalus' Workshop", "Two vortexes and four rivers.", 20, 16, 113, 4, 4, extras=["h"], warps=2)
level(14, "The Black Ox", "A wide labyrinth with a jumper, a shadow and a flame beast.", 28, 12, 114, 4, 4, extras=["j", "d", "f"])
level(15, "Heart of the Maze", "A big square maze, four rivers and a crowd.", 22, 18, 115, 4, 5, extras=["B", "h", "d"], warps=1)
level(16, "Thesean Passage", "Very long, four rivers.", 32, 11, 116, 4, 5, extras=["j", "h", "f"])
level(17, "Beneath the Sun", "Large in both directions, five rivers.", 26, 17, 117, 5, 5, extras=["B", "j", "d"], warps=2)
level(18, "Labyrinth Deep", "Five rivers and every kind of enemy.", 29, 18, 118, 5, 6, extras=["B", "j", "h", "d", "f"], warps=2)
level(19, "The Minotaur's Lair", "The last maze before Medusa: the biggest one, five rivers, all the enemies.", 30, 20, 119, 5, 6, extras=["B", "j", "h", "d", "f"], warps=3)

if __name__ == "__main__":
    for doc in LEVELS:
        write(doc)
