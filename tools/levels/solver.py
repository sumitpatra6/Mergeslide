"""Level solver for the merging-balls puzzle.

Cell tokens (2 chars, space separated):
  ##  wall          ..  floor
  r1  red ball, size 1 (colour letter lowercase + size)
  R3  red pad needing a red ball of size 3 (uppercase + size)
  ++  stopper tile: a ball that slides onto it stops there
Win: after a swipe, every pad holds a ball of its colour and size,
and every ball sits on a pad.
"""
from collections import deque

DIRS = {"U": (-1, 0), "D": (1, 0), "L": (0, -1), "R": (0, 1)}


def parse(text):
    rows = [r.split() for r in text.strip().splitlines()]
    walls, stops, pads, balls = set(), set(), {}, {}
    for y, row in enumerate(rows):
        for x, t in enumerate(row):
            if t == "##":
                walls.add((y, x))
            elif t == "++":
                stops.add((y, x))
            elif t == "..":
                pass
            elif t[0].islower():
                balls[(y, x)] = (t[0], int(t[1]))
            elif t[0].isupper():
                pads[(y, x)] = (t[0].lower(), int(t[1]))
            else:
                raise ValueError(t)
    h, w = len(rows), max(len(r) for r in rows)
    return dict(walls=walls, stops=stops, pads=pads, h=h, w=w), frozenset(balls.items())


def swipe(lv, state, d):
    dy, dx = DIRS[d]
    balls = dict(state)
    # front-to-back order along the swipe direction
    order = sorted(balls, key=lambda p: -(p[0] * dy + p[1] * dx))
    out = {}
    for p in order:
        col, size = balls[p]
        y, x = p
        hit_ball = False
        while True:
            ny, nx = y + dy, x + dx
            if (ny, nx) in lv["walls"] or not (0 <= ny < lv["h"] and 0 <= nx < lv["w"]):
                break
            if (ny, nx) in out:
                hit_ball = True
                break
            y, x = ny, nx
            if (y, x) in lv["stops"]:
                break
        front = (y + dy, x + dx)
        # merge only when this ball was stopped by a same-colour ball
        if hit_ball and out[front][0] == col:
            out[front] = (col, out[front][1] + size)  # merge, chains allowed
        else:
            out[(y, x)] = (col, size)
    return frozenset(out.items())


def won(lv, state):
    balls = dict(state)
    if len(balls) != len(lv["pads"]):
        return False
    return all(balls.get(p) == need for p, need in lv["pads"].items())


def solve(text, limit=200000):
    lv, start = parse(text)
    # sanity: per colour, ball sizes must sum to pad sizes
    tot = {}
    for _, (c, s) in start:
        tot[c] = tot.get(c, 0) + s
    for c, s in lv["pads"].values():
        tot[c] = tot.get(c, 0) - s
    if any(tot.values()):
        return None, "sizes do not add up", 0
    prev = {start: None}
    q = deque([start])
    while q:
        s = q.popleft()
        if won(lv, s):
            path = []
            while prev[s]:
                s, d = prev[s]
                path.append(d)
            return len(path), "".join(reversed(path)), len(prev)
        for d in "UDLR":
            n = swipe(lv, s, d)
            if n != s and n not in prev:
                prev[n] = (s, d)
                q.append(n)
        if len(prev) > limit:
            return None, "too big", len(prev)
    return None, "no solution", len(prev)


def count_solutions(text, depth):
    """How many distinct swipe sequences of exactly `depth` win (rough difficulty signal)."""
    lv, start = parse(text)
    n = 0
    def rec(s, k, seen):
        nonlocal n
        if won(lv, s):
            n += k == 0
            return
        if k == 0:
            return
        for d in "UDLR":
            t = swipe(lv, s, d)
            if t != s:
                rec(t, k - 1, seen)
    rec(start, depth, None)
    return n
