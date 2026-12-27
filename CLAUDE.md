# Working on Mergeglide

These rules apply to anyone changing this repository, people and AI
assistants alike.

## Every change is tracked here

1. **Commit every change to this repo.** Code, levels, tools, docs and
   settings all live here; nothing that matters is kept only on a computer or
   in a chat. Commit small, working steps to `main` (or a branch with a pull
   request for bigger work), with a message that says what changed and why.
2. **Log it in `docs/PROGRESS.md` in the same commit.** Add a dated entry at
   the top of the Log section: what changed, what was tested and how, what was
   not tested. Update "Where things stand" when the status or next steps
   change.
3. **Keep `docs/DESIGN.md` true.** When a rule, level plan, monetization
   choice or other design decision changes, update the design doc in the same
   commit, and note the decision in the progress entry.
4. **Never commit secrets.** Keystores, passwords and API keys stay out of git
   (`.gitignore` already covers keystores and export credentials).

## Rules and levels

- All game rules live in `scripts/board_logic.gd`. The Python solver in
  `tools/levels/solver.py` must give the same results. When a rule changes,
  change both, then run:

  ```bash
  python tools/export_levels.py
  python -m pytest tools/test_levels.py
  godot --headless --path . -s res://tests/run_tests.gd
  ```

- `tools/levels/levels.json` is the source of truth for levels.
  `data/levels.json` and `tests/swipe_cases.json` are generated from it by
  `tools/export_levels.py`; don't edit them by hand.
- Say plainly in the progress entry if Godot or a device was not available to
  test a change.
