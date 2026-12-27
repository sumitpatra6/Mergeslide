from collections import deque

DIRS = {"U": (-1, 0), "D": (1, 0), "L": (0, -1), "R": (0, 1)}

def parse(text):
    walls, stops, pads, balls = set(), set(), {}, {}
    rows = [r.split() for r in text.strip().splitlines()]
    for y, row in enumerate(rows):
        for x, t in enumerate(row):
            if t == "##": walls.add((y, x))
            elif t == "++": stops.add((y, x))
            elif t[0].islower(): balls[(y, x)] = (t[0], int(t[1]))
            elif t[0].isupper(): pads[(y, x)] = (t[0].lower(), int(t[1]))
    return dict(walls=walls, stops=stops, pads=pads), frozenset(balls.items())

def swipe(lv, state, d):
    dy, dx = DIRS[d]
    balls, out = dict(state), {}
    for p in sorted(balls, key=lambda p: -(p[0] * dy + p[1] * dx)):
        col, size = balls[p]
        y, x = p
        hit_ball = False
        while True:
            n = (y + dy, x + dx)
            if n in lv["walls"]: break
            if n in out: hit_ball = True; break
            y, x = n
            if (y, x) in lv["stops"]: break
        front = (y + dy, x + dx)
        if hit_ball and out[front][0] == col:
            out[front] = (col, out[front][1] + size)
        else:
            out[(y, x)] = (col, size)
    return frozenset(out.items())

def won(lv, state):
    balls = dict(state)
    return len(balls) == len(lv["pads"]) and all(
        balls.get(p) == need for p, need in lv["pads"].items())

def solve(text):
    lv, start = parse(text)
    prev, q = {start: None}, deque([start])
    while q:
        s = q.popleft()
        if won(lv, s):
            path = []
            while prev[s]:
                s, d = prev[s]; path.append(d)
            return "".join(reversed(path))
        for d in "UDLR":
            n = swipe(lv, s, d)
            if n != s and n not in prev:
                prev[n] = (s, d); q.append(n)
    return None
