# Mergeglide: game design doc

Written Dec 27, 2026. This file is the design doc kept in the repo; update it in the same commit as any change to the design (see CLAUDE.md).

## Overview

In Mergeglide, one swipe moves every ball on the board, and balls of the same colour that run into each other merge into one bigger ball. Each level is solved when every ball rests on a pad of its colour and size, and a second goal asks you to do it in the fewest swipes.

- **Platform:** Android first, portrait, one thumb, built in Godot 4 with GDScript and exported to Android.
- **Builder:** one Python developer; levels are handcrafted and checked by a Python solver.
- **Closest rival:** Gravity Shift (Testskill) has the swipe-gravity core, 60 levels and a daily puzzle, but no merging.
- **Pillars:** every level has a proven fewest-swipes answer, no timers, no lives, no forced ads, undo is always free.

The merge is additive (red 1 + red 2 = red 3), not doubling, and nothing spawns at random. That keeps it a handcrafted logic puzzle and clearly apart from 2048, which also moves every tile with one swipe.

## Core rules

A swipe slides every ball as far as it can go, and a ball stopped by a same-colour ball merges into it. Everything else follows from five rules.

1. **Swipe:** up, down, left or right. Every ball slides that way until a wall, the board edge or another ball stops it.
2. **Order:** balls are moved front to back along the swipe, so the ball nearest the wall settles first and the others stack behind it.
3. **Merge:** when a ball is stopped by a ball of the same colour, the two become one ball in the front ball’s cell. Sizes add: red 1 + red 2 = red 3.
4. **Chains:** merges chain in one swipe. Three red 1s in a row swiped together become one red 3.
5. **Blocking:** balls of different colours never merge. They stop against each other like walls.

Edge cases, settled so the game and the solver agree:

- **Already touching:** two same-colour balls that touch along the swipe direction merge even if neither moves, because the back ball is “stopped” by the front one.
- **Touching sideways:** balls that touch across the swipe direction do not merge.
- **Stopped by something else:** a ball stopped by a wall or a stopper tile does not merge with a same-colour ball beyond it.
- **Merged ball:** it does not keep sliding in that swipe. It sits in the front ball’s cell, which was already at rest.
- **Size cap:** sizes stop at 9 so the number always fits on the ball. No level should need more than 6.
- **No-op swipes:** a swipe that moves nothing is ignored and does not count as a move.
- **Merges are final:** there is no split. A wrong merge is undone only with Undo, which is free and unlimited.

Balls show their size as a number on the ball, and pads show the colour and size they need as an outlined ring with the same number.

## Winning and the fewest-moves target

A level is won when, after a swipe, every pad holds a ball of its colour and size and no ball is left off a pad. The par is the fewest swipes that win, found by the solver, and it is shown before the first swipe.

| Result | Stars | Rule |
| --- | --- | --- |
| Solved in par | 3 | Swipes equal the solver’s minimum |
| Solved within par + 2 | 2 | Close, worth a retry |
| Solved | 1 | Any number of swipes |

How merges shape the target:

- **Total size is fixed.** Per colour, ball sizes must add up to pad sizes. The solver rejects a level that fails this check, so a level can never be impossible from the start.
- **Merges cannot be undone by play.** A merge too early, or of the wrong pair, can leave the level unwinnable. That dead end is the main source of difficulty, and it is also why par is honest: the player has to plan which balls meet and when.
- **Undo rewinds the count.** The move counter shows the length of the current line of play, so undo is free and never costs stars. Restart sets it to zero.
- **Stuck warning.** When no win is reachable from the current board, a small “No way out from here” note appears with an Undo arrow. The phone can check this live, because even level 20 has under 6,000 reachable positions.
- **Par over a hint.** A hint shows the next swipe of a par solution from the current board. If the player is already off the par line, the hint says so and offers to undo back to the last par position.

## Board elements and when they appear

The first 20 levels teach four ideas fast, then a new element arrives every 10 to 25 levels. Each new element gets 2 or 3 easy levels on its own before it is mixed with the rest.

| From level | Element | Rule |
| --- | --- | --- |
| 1 | Walls, red balls, pads | Balls slide until stopped; a pad wants one ball of its colour and size |
| 3 | Merging | A red ball stopped by a red ball joins it; sizes add |
| 8 | Blue balls | A second colour that blocks red and never merges with it |
| 13 | Stopper tile | A ball that slides onto it stops on it |
| 15 | Yellow balls | A third colour |
| 28 | Hole | A size-1 ball that rolls onto it falls in and fills it; bigger balls roll over |
| 45 | One-way arrow | A ball can cross it only in the arrow’s direction |
| 60 | Paint tile | A ball that crosses it takes its colour, so it can merge with new partners |
| 80 | Anchored ball | A grey ball that never moves, but same-colour balls still merge into it |

To keep the solver honest, every element above is added to `solver.py` before its first level is built. Holes and paint tiles change ball counts or colours mid-swipe, so their exact order of effects should be written down before coding them.

## First 20 levels

All 20 boards below are ready to build, and every par was found and checked by the solver. Pars climb from 1 to 8, and the dead-end column shows how much of each board punishes a wrong merge.

| Level | Teaches | Par | Par solution | Positions | Dead ends |
| --- | --- | --- | --- | --- | --- |
| 1 | One swipe slides a ball onto its pad | 1 | R | 2 | 0% |
| 2 | A wall turns the path | 2 | DR | 3 | 0% |
| 3 | First merge: red 1 + red 1 = red 2 | 1 | R | 3 | 0% |
| 4 | Merge first, then deliver | 2 | RD | 5 | 0% |
| 5 | Two pads: keep the balls apart | 3 | LDR | 28 | 79% |
| 6 | Three into one red 3 | 3 | RUL | 28 | 79% |
| 7 | Split three balls across a 2-pad and a 1-pad | 4 | DRUL | 36 | 78% |
| 8 | Blue arrives and blocks red | 3 | RDR | 42 | 86% |
| 9 | Use the blue ball as a wall | 4 | RDRD | 69 | 86% |
| 10 | Two pairs, two merges, order matters | 5 | DLULD | 86 | 73% |
| 11 | Mixed sizes in both colours | 6 | URURDR | 106 | 72% |
| 12 | Review: build a red 4 | 7 | DLDRULD | 122 | 80% |
| 13 | Stopper tile, on its own | 3 | LLU | 10 | 20% |
| 14 | Stoppers hold balls apart | 4 | RULD | 38 | 79% |
| 15 | Yellow arrives | 5 | RULDL | 133 | 75% |
| 16 | Three colours and one merge | 6 | ULDRUL | 118 | 54% |
| 17 | A red 2 and a red 1 make 3; blues stay apart | 6 | LURULD | 279 | 95% |
| 18 | Stoppers plus a merge | 5 | RURRD | 260 | 94% |
| 19 | Stoppers, two colours, two red pads | 6 | DLULDL | 770 | 97% |
| 20 | Chapter finale: three colours, two stoppers | 8 | UURURDDL | 5,716 | 22% |

Positions counts every board reachable from the start. Dead ends is the share of those from which no win is possible. Levels 1 to 4 and 13 are low on purpose, because they introduce something.

The three boards above 90% dead ends sit at levels 17 to 19, after every element of this chapter has been introduced, so the climb stays gentle until just before the finale.

### Boards

Key: `##` wall, `..` floor, `++` stopper, lowercase = ball (colour + size), uppercase = pad (colour + size needed). Colours: r red, b blue, y yellow.

```text
Level 1 (par 1)    Level 2 (par 2)    Level 3 (par 1)
## ## ## ## ##     ## ## ## ## ##     ## ## ## ## ## ##
## r1 .. R1 ##     ## r1 ## .. ##     ## r1 .. r1 R2 ##
## ## ## ## ##     ## .. ## .. ##     ## ## ## ## ## ##
                   ## .. .. R1 ##
                   ## ## ## ## ##
```

```text
Level 4 (par 2)      Level 5 (par 3)      Level 6 (par 3)
## ## ## ## ## ##    ## ## ## ## ## ##    ## ## ## ## ## ##
## r1 .. .. .. ##    ## .. .. .. r1 ##    ## .. ## R3 .. ##
## ## ## ## .. ##    ## .. R1 ## .. ##    ## .. .. ## .. ##
## r1 .. .. R2 ##    ## ## .. .. .. ##    ## r1 r1 r1 .. ##
## ## ## ## ## ##    ## ## ## r1 R1 ##    ## .. .. ## .. ##
                     ## ## ## ## ## ##    ## ## ## ## ## ##
```

```text
Level 7 (par 4)         Level 8 (par 3)      Level 9 (par 4)
## ## ## ## ## ## ##    ## ## ## ## ## ##    ## ## ## ## ## ## ##
## ## ## .. ## R2 ##    ## b1 .. ## .. ##    ## r1 .. ## .. .. ##
## .. ## R1 .. r1 ##    ## .. .. .. B1 ##    ## .. .. .. b1 ## ##
## .. r1 .. r1 .. ##    ## r1 ## .. .. ##    ## .. .. .. r1 .. ##
## .. ## .. .. ## ##    ## R1 ## .. .. ##    ## ## ## ## B1 R2 ##
## ## ## ## ## ## ##    ## ## ## ## ## ##    ## ## ## ## ## ## ##
```

```text
Level 10 (par 5)        Level 11 (par 6)        Level 12 (par 7)
## ## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## ## ## ## ## ## ##
## .. .. .. r1 .. ##    ## .. .. r1 R1 B2 ##    ## ## ## ## R4 r2 .. ##
## ## ## ## .. .. ##    ## .. .. ## ## r1 ##    ## ## ## .. ## .. r1 ##
## .. .. ## .. ## ##    ## .. .. .. .. .. ##    ## .. .. .. r1 ## .. ##
## B2 .. b1 .. .. ##    ## .. b2 .. ## .. ##    ## .. ## .. b1 b1 .. ##
## R2 .. r1 .. b1 ##    ## .. r1 .. .. R2 ##    ## B2 .. ## .. ## .. ##
## ## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## ## ## ## ## ## ##
```

```text
Level 13 (par 3)     Level 14 (par 4)        Level 15 (par 5)
## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## ## ## ## ## ##
## R1 ## .. .. ##    ## R1 .. .. .. ## ##    ## R1 .. y1 .. .. ##
## .. ++ .. r1 ##    ## ## ## r1 .. .. ##    ## ## Y1 ## r1 ## ##
## ## .. .. ## ##    ## .. r1 R1 .. ## ##    ## .. ## .. .. .. ##
## .. .. .. .. ##    ## ## ++ ## .. ++ ##    ## .. b1 .. .. .. ##
## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## B1 .. .. .. ##
                                             ## ## ## ## ## ## ##
```

```text
Level 16 (par 6)        Level 17 (par 6)        Level 18 (par 5)
## ## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## ## ## ## ## ##
## R2 B1 .. r1 y1 ##    ## .. R3 .. r1 .. ##    ## .. .. .. .. ++ ##
## r1 ## Y1 .. .. ##    ## .. ## .. .. .. ##    ## ## .. B1 ## .. ##
## ## ## b1 .. .. ##    ## r2 .. ## ## .. ##    ## .. r1 ## .. .. ##
## ## ## ## ## .. ##    ## .. ## .. b1 ## ##    ## .. .. .. ++ .. ##
## ## ## ## ## ++ ##    ## B1 .. B1 b1 .. ##    ## b1 r1 .. ## R2 ##
## ## ## ## ## ## ##    ## ## ## ## ## ## ##    ## ## ## ## ## ## ##
```

```text
Level 19 (par 6)        Level 20 (par 8)
## ## ## ## ## ## ##    ## ## ## ## ## ## ## ##
## ++ ## .. .. .. ##    ## ## B2 .. .. .. .. ##
## .. ## .. ## .. ##    ## .. .. ## ## r1 ++ ##
## R1 .. .. b1 ++ ##    ## b1 ## ++ r1 .. y1 ##
## .. ## R1 r1 r1 ##    ## b1 ## ## Y1 .. .. ##
## B2 ## ## b1 .. ##    ## .. .. ## R3 .. r1 ##
## ## ## ## ## ## ##    ## ## ## ## ## ## ## ##
```

The boards for levels 5 to 20 came from the generator and were trimmed so that no floor cell is unused. They are a working set: play each one, keep the good ones, and re-run the solver after any change. The same boards, with pars and solutions, are in `tools/levels/levels.json` in this repo.

## Daily puzzle

Everyone gets the same board each day, with a par of 6 to 9 swipes, built by the generator and checked by the solver. It is the game’s reason to come back, so it stays free.

- **Source:** the generator makes a few hundred boards per week; keep the ones with par 6 to 9 and a high share of dead-end positions, then play each one before it ships.
- **Delivery:** a small JSON file of upcoming boards, bundled with each app update and refreshed from a static file host, so the daily works offline.
- **Day change:** midnight in the player’s own time zone.
- **Score:** swipes used against par, and stars as in the main levels. Hints work as usual.
- **Share card:** “Daily #42: 7 swipes, par 7” with the three stars, and no arrows, so it gives nothing away.
- **No streak penalty:** the app counts days played in total, not a streak that breaks. Missing a day costs nothing.
- **Archive:** past dailies can be played later; the full archive is part of the one unlock purchase.

## Python level solver

A breadth-first search over board positions gives the exact fewest-swipes answer for each level, and every par in this doc came from it. The 20 boards below have from 2 to 5,716 reachable positions, so each level solves in well under a second.

Level format: one row per line, two characters per cell, separated by spaces. `##` wall, `..` floor, `++` stopper, `r1` a red ball of size 1, `R3` a red pad that needs size 3. Colours are r, b and y.

```python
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
    # move the ball nearest the far wall first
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
        if hit_ball and out[front][0] == col:   # stopped by same colour: merge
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
            return "".join(reversed(path))    # len() of this is the par
        for d in "UDLR":
            n = swipe(lv, s, d)
            if n != s and n not in prev:
                prev[n] = (s, d); q.append(n)
    return None                                 # unsolvable
```

This assumes every board has a wall border, as all levels here do. How to use it in the build:

1. **Level file:** keep levels in one `levels.json` with the board text and the par.
2. **Test:** a pytest run solves every level and fails if a stored par differs from the solver’s answer, or a level has no solution, or sizes per colour don’t add up.
3. **Difficulty signal:** also count dead-end positions (from which no win is reachable). A high share means merge order matters; the levels below were picked for it.
4. **Generator:** random boards with set colours, sizes and stoppers, filtered by par range and dead-end share, then picked and tweaked by hand. The daily puzzle uses the same tool.
5. **Keep the game and solver in step:** export a few hundred “board + swipe gives board” cases from Python as JSON, and run the same cases against the GDScript swipe code in the game’s tests, for example with the GUT test add-on for Godot.

## Monetization

The game is free, earns from rewarded hint ads and one unlock purchase, and never shows a forced ad, lives or a streak penalty. This follows the plan in the [research doc](https://claude.ai/artifact/HvboCVLA7PLxxvH4KCnviv).

| What | Price | Where it shows |
| --- | --- | --- |
| First 40 levels and the daily puzzle | Free | Always |
| Hint: the next par swipe from this board | One rewarded ad, or free after purchase | Hint button, only when tapped |
| Unlock all | One purchase: test Rs 299 to 499 in India, about $2.99 in the US | After level 40, and in Settings |
| More level packs | Later, as paid packs | Only once the first 100 levels are out |

- **Unlock all includes:** every level, unlimited hints with no ads, and the daily archive.
- **Free hints:** 3 per day without an ad, so a stuck player is never forced to watch one.
- **Never:** interstitial ads between levels, energy or lives, timers, subscriptions, or a streak that punishes a missed day. These were the top complaints in your Reddit write-up.
- **Launch:** English, all regions, as the research recommends.

## Decisions and play-testing

Every build choice was settled on Dec 27; what remains can wait for play-testing.

- **Name:** Mergeglide. A web search on Dec 27 found no other game by that name; search the Play Store once more before you publish.
- **Engine:** Godot 4 with GDScript.
- **Win rule:** every ball must end on a pad.
- **Level order:** the three hardest early boards sit at levels 17 to 19.

For play-testing:

- **Star line:** is par + 2 the right line for 2 stars, or should it scale with par?
- **Colour-blind play:** give each colour a shape on the ball (circle, square, triangle) as well as a hue.
- **Store listing:** say plainly that it is a handcrafted puzzle, so players don’t take it for a 2048 clone.
- **Feel:** a short slide animation, a soft pop and a light vibration on each merge, all switchable in Settings.
