"""Build the game's level file and the rule test cases from the solver.

Run from the project folder:   python tools/export_levels.py

Reads  tools/levels/levels.json   (source of truth: boards, pars, solutions)
Writes data/levels.json           (what the game loads)
       tests/swipe_cases.json     (board + swipes -> expected balls, for tests/run_tests.gd)

Every case's expected result comes from tools/levels/solver.py, so the GDScript
rules in scripts/board_logic.gd are checked against the Python solver.
"""
import json
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools" / "levels"))
from solver import parse, solve, swipe, won  # noqa: E402

# Hand-made boards for the edge cases the design doc settles.
EDGE_CASES = [
    ("already touching, back ball merges without moving",
     "## ## ## ##\n## r1 r1 ##\n## ## ## ##", "R"),
    ("touching ball merges after the front one settles",
     "## ## ## ## ##\n## r1 r1 .. ##\n## ## ## ## ##", "L"),
    ("touching sideways does not merge",
     "## ## ## ## ##\n## r1 .. .. ##\n## r1 .. .. ##\n## ## ## ## ##", "R"),
    ("chain of three becomes a 3",
     "## ## ## ## ## ## ##\n## r1 r1 .. r1 .. ##\n## ## ## ## ## ## ##", "R"),
    ("different colours block and never merge",
     "## ## ## ## ##\n## r1 b1 .. ##\n## ## ## ## ##", "R"),
    ("stopper stops a ball before a same-colour ball, no merge",
     "## ## ## ## ## ##\n## r1 ++ .. r1 ##\n## ## ## ## ## ##", "R"),
    ("sizes add, 2 + 1 = 3",
     "## ## ## ## ##\n## r2 .. r1 ##\n## ## ## ## ##", "R"),
    ("merged ball does not keep sliding",
     "## ## ## ## ## ##\n## .. r1 .. .. ##\n## .. r1 .. .. ##\n## .. .. .. .. ##\n## ## ## ## ## ##", "U"),
    ("no-op swipe changes nothing",
     "## ## ## ##\n## .. r1 ##\n## ## ## ##", "R"),
    ("board without a wall border stops at the edge",
     "r1 .. .. r1", "L"),
]


def key(state):
    """Same format as BoardLogic.state_key: y,x,colour,size sorted, joined by |."""
    return "|".join(f"{y},{x},{c},{s}" for (y, x), (c, s) in sorted(dict(state).items()))


def run(board, moves):
    lv, s = parse(board)
    keys, wins = [], []
    for d in moves:
        s = swipe(lv, s, d)
        keys.append(key(s))
        wins.append(won(lv, s))
    return {"board": board, "moves": moves, "start": key(parse(board)[1]),
            "expect": keys, "won": wins}


def main():
    src = json.loads((ROOT / "tools/levels/levels.json").read_text())
    levels = []
    for k in sorted(src, key=int):
        L = src[k]
        par, path, _ = solve(L["board"])
        if par != L["par"] or path is None:
            sys.exit(f"Level {k}: stored par {L['par']} but solver says {par}")
        levels.append({"id": int(k), "board": L["board"], "par": L["par"],
                       "solution": L["solution"]})
    (ROOT / "data").mkdir(exist_ok=True)
    (ROOT / "data/levels.json").write_text(json.dumps(levels, indent=1) + "\n")

    rng = random.Random(27122026)
    cases = []
    for name, board, moves in EDGE_CASES:
        c = run(board, moves)
        c["name"] = name
        cases.append(c)
    for L in levels:
        c = run(L["board"], L["solution"])
        c["name"] = f"level {L['id']} par solution"
        c["par"] = L["par"]
        cases.append(c)
        for i in range(6):
            moves = "".join(rng.choice("UDLR") for _ in range(16))
            c = run(L["board"], moves)
            c["name"] = f"level {L['id']} random walk {i + 1}"
            cases.append(c)
    (ROOT / "tests").mkdir(exist_ok=True)
    (ROOT / "tests/swipe_cases.json").write_text(json.dumps(cases, indent=1) + "\n")
    steps = sum(len(c["moves"]) for c in cases)
    print(f"Wrote {len(levels)} levels and {len(cases)} cases ({steps} swipes).")


if __name__ == "__main__":
    main()
