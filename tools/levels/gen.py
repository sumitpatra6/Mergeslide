import random, sys
from collections import deque
from solver import parse, swipe, won

def analyse(text, limit=60000):
    lv, start = parse(text)
    prev = {start: None}; q = deque([start]); order=[start]; wins=[]
    edges = {}
    while q:
        s = q.popleft()
        if won(lv, s): wins.append(s); continue
        nx=[]
        for d in "UDLR":
            n = swipe(lv, s, d)
            if n != s:
                nx.append(n)
                if n not in prev:
                    prev[n]=(s,d); q.append(n); order.append(n)
        edges[s]=nx
        if len(prev)>limit: return None
    if not wins: return None
    # par
    s=None
    for x in order:
        if won(lv,x): s=x; break
    path=[]; t=s
    while prev[t]: t,d=prev[t]; path.append(d)
    path=path[::-1]
    # dead states: cannot reach any win
    good=set(wins); changed=True
    while changed:
        changed=False
        for st,nx in edges.items():
            if st not in good and any(n in good for n in nx):
                good.add(st); changed=True
    dead = sum(1 for st in prev if st not in good)
    return len(path), "".join(path), len(prev), dead

def make(h, w, wall_p, colours, sizes_per_colour, stops=0, rng=random):
    grid=[["##"]*w for _ in range(h)]
    cells=[(y,x) for y in range(1,h-1) for x in range(1,w-1)]
    for c in cells:
        grid[c[0]][c[1]] = "##" if rng.random()<wall_p else ".."
    free=[c for c in cells if grid[c[0]][c[1]]==".."]
    rng.shuffle(free)
    for col, (balls, pads) in zip(colours, sizes_per_colour):
        for s in balls:
            if not free: return None
            y,x=free.pop(); grid[y][x]=f"{col}{s}"
        for s in pads:
            if not free: return None
            y,x=free.pop(); grid[y][x]=f"{col.upper()}{s}"
    for _ in range(stops):
        if not free: return None
        y,x=free.pop(); grid[y][x]="++"
    return "\n".join(" ".join(r) for r in grid)

if __name__=="__main__":
    pass
