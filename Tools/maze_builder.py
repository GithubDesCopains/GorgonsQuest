"""Builds a big level from a perfect maze (recursive backtracker, fixed seed: the files never change by accident).

The maze has (2*w+1) x (2*h+1) cells. Everything else is placed by rules that keep it solvable:
  * the way from the hero to the farthest dead end is cut by one-cell water GATES. A gate sits where the corridor runs
    straight for at least 4 cells before it, so a statue made in that corridor can be shoved along it into the water;
  * noggle spawners (solid like a wall) sit in dead ends on the hero's side: they are the statue supply;
  * urns sit in dead ends, in each region the gates cut out, farthest from the hero first;
  * other enemies sit in dead ends of any region;
  * vortex pairs join two dead ends of the SAME region: a shortcut that never bypasses a gate.
"""
import random
from collections import deque

from level_builder import build

DIRS = [(1, 0), (0, 1), (-1, 0), (0, -1)]
MIN_RUN = 4        # straight cells a corridor needs before a gate, so a statue can be pushed into it
MIN_GAP = 8        # path cells between two gates


def carve_maze(w, h, rng):
    cols, rows = 2 * w + 1, 2 * h + 1
    grid = [["#"] * cols for _ in range(rows)]
    stack = [(1, 1)]
    grid[1][1] = "."
    while stack:
        x, y = stack[-1]
        options = [(dx, dy) for dx, dy in DIRS if 0 < x + 2 * dx < cols - 1 and 0 < y + 2 * dy < rows - 1 and grid[y + 2 * dy][x + 2 * dx] == "#"]
        if not options:
            stack.pop()
            continue
        dx, dy = rng.choice(options)
        grid[y + dy][x + dx] = "."
        grid[y + 2 * dy][x + 2 * dx] = "."
        stack.append((x + 2 * dx, y + 2 * dy))
    return grid


def neighbours(grid, x, y, blocked=()):
    for dx, dy in DIRS:
        nx, ny = x + dx, y + dy
        if 0 <= ny < len(grid) and 0 <= nx < len(grid[0]) and grid[ny][nx] != "#" and (nx, ny) not in blocked:
            yield nx, ny


def bfs(grid, start, blocked=()):
    dist = {start: 0}
    parent = {start: None}
    queue = deque([start])
    while queue:
        cell = queue.popleft()
        for nxt in neighbours(grid, *cell, blocked):
            if nxt not in dist:
                dist[nxt] = dist[cell] + 1
                parent[nxt] = cell
                queue.append(nxt)
    return dist, parent


def path_to(parent, target):
    path = []
    while target is not None:
        path.append(target)
        target = parent[target]
    return path[::-1]


def straight_run(path, i):
    """Cells of straight corridor ending at path[i], counted back along the path."""
    if i < 2:
        return 0
    step = (path[i][0] - path[i - 1][0], path[i][1] - path[i - 1][1])
    run, j = 0, i
    while j > 0 and (path[j][0] - path[j - 1][0], path[j][1] - path[j - 1][1]) == step:
        run += 1
        j -= 1
    return run


def leaves(grid, start):
    return [(x, y) for y in range(len(grid)) for x in range(len(grid[0]))
            if grid[y][x] == "." and (x, y) != start and len(list(neighbours(grid, x, y))) == 1]


def pick_gates(grid, path, count):
    """Indexes along the path where a water gate can go: straight corridor, no side branch, spread out."""
    ok = [i for i in range(6, len(path) - 4) if straight_run(path, i) >= MIN_RUN and len(list(neighbours(grid, *path[i]))) == 2]
    chosen = []
    for goal in range(1, count + 1):
        wanted = len(path) * goal // (count + 1)
        for i in sorted(ok, key=lambda i: abs(i - wanted)):
            if all(abs(i - c) >= MIN_GAP for c in chosen):
                chosen.append(i)
                break
    return sorted(chosen)



def make_level(number, name, note, w, h, seed, gates, spawners, extras=(), warps=0):
    """One maze level. extras are enemy symbols for level_builder ('p' pusher, 'j' jumper, 'h' hugger, 'd' shadow, 'f' flame).
    Some seeds give a maze the rules cannot fill (no room for every gate, urn or spawner): the next seeds are tried, so
    the result is still fixed for a given call, only the seed that worked can be higher than the one asked for."""
    last = None
    for attempt in range(200):
        try:
            return _make_level(number, name, note, w, h, seed + attempt * 1000, gates, spawners, extras, warps)
        except AssertionError as error:
            last = error
    raise AssertionError(f"level {number}: no seed worked in 200 tries ({last})")


def _make_level(number, name, note, w, h, seed, gates, spawners, extras, warps):
    rng = random.Random(seed)
    grid = carve_maze(w, h, rng)
    start = (1, 1)
    dist, parent = bfs(grid, start)
    dead_ends = leaves(grid, start)
    path = path_to(parent, max(dead_ends, key=lambda c: dist[c]))
    cuts = pick_gates(grid, path, gates)
    assert len(cuts) == gates, f"level {number}: only {len(cuts)} of {gates} gates fit, make the maze bigger or ask for fewer"
    water = {path[i] for i in cuts}
    for x, y in water:
        grid[y][x] = "~"
    # Region k is what the hero reaches after k gates: 0 without crossing water.
    region = {}
    for k, seed_cell in enumerate([start] + [path[i + 1] for i in cuts]):
        for cell in bfs(grid, seed_cell, blocked=water)[0]:
            region.setdefault(cell, k)
    regions = len(cuts) + 1
    by_region = {k: sorted((c for c in dead_ends if region.get(c) == k), key=lambda c: -dist[c]) for k in range(regions)}
    used = {start}
    urns = []
    for k in range(regions):
        cell = next((c for c in by_region[k] if c not in used), None)
        assert cell is not None, f"level {number}: region {k} has no dead end for an urn"
        used.add(cell)
        urns.append(cell)
    supply = [c for c in by_region[0] if c not in used]
    assert len(supply) >= spawners, f"level {number}: region 0 has {len(supply)} free dead ends, {spawners} spawners wanted"
    rng.shuffle(supply)
    nest = supply[:spawners]
    used.update(nest)
    spare = [c for c in dead_ends if c not in used]
    rng.shuffle(spare)
    foes = []
    for symbol in extras:
        cell = spare.pop()
        used.add(cell)
        foes.append((cell, symbol))
    twins = []
    for n in range(warps):
        for k in range(regions):
            pool = [c for c in spare if region.get(c) == k and c not in used]
            if len(pool) >= 2:
                a, b = pool[0], pool[-1]
                used.update((a, b))
                twins.append((a, b, chr(ord("A") + n)))
                break
    rows = ["".join(r) for r in grid]

    def put(cell, symbol):
        rows[cell[1]] = rows[cell[1]][:cell[0]] + symbol + rows[cell[1]][cell[0] + 1:]

    put(start, "S")
    for cell in urns:
        put(cell, "u")
    for cell in nest:
        put(cell, "n")
    for cell, symbol in foes:
        put(cell, symbol)
    warp_cells = [(a, pair) for a, b, pair in twins] + [(b, pair) for a, b, pair in twins]
    seconds = 150 + 3 * len(path) + 25 * len(urns)
    return build(4, number, name, note, min(seconds, 3000), rows, warps=warp_cells)

