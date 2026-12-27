"""pytest check for the level file: every level solves at its stored par,
and per colour the ball sizes add up to the pad sizes.

Run from the project folder:   python -m pytest tools/test_levels.py
"""
import json
import sys
from pathlib import Path

import pytest

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / "levels"))
from solver import parse, solve  # noqa: E402

LEVELS = json.loads((HERE / "levels" / "levels.json").read_text())


@pytest.mark.parametrize("num", sorted(LEVELS, key=int))
def test_level(num):
    level = LEVELS[num]
    par, path, _ = solve(level["board"])
    assert par == level["par"], f"level {num}: solver says {par} ({path})"
    lv, balls = parse(level["board"])
    totals = {}
    for _, (c, s) in balls:
        totals[c] = totals.get(c, 0) + s
    for c, s in lv["pads"].values():
        totals[c] = totals.get(c, 0) - s
    assert not any(totals.values())
