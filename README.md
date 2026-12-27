# Mergeglide

A merging-balls gravity-slide puzzle for Android, built in Godot 4 with GDScript.

One swipe slides every ball on the board. A ball stopped by a ball of the same
colour merges into it and the sizes add (red 1 + red 2 = red 3). A level is won
when every ball rests on a pad of its colour and size. Each level has a par, the
fewest swipes that win, found by the Python solver.

This first build has the 20 levels from the design doc, swipe and arrow-key
input, moves against par with stars, free undo and restart, and a level select.
Art is plain shapes. There are no ads or purchases yet.

## Docs and how changes are tracked

- `docs/DESIGN.md`: the game design doc, with every decision so far.
- `docs/PROGRESS.md`: what's built, what was tested, and a dated log of every
  change.
- `CLAUDE.md`: the rules for changing this repo. Every change is committed
  here, with a dated entry in `docs/PROGRESS.md` in the same commit, and
  `docs/DESIGN.md` updated when the design changes.

## Open and play it on Windows

1. Download **Godot 4.3 or newer**, the standard build (not .NET), from
   godotengine.org. It is a single .exe; no installer is needed.
2. Start Godot. In the Project Manager choose **Import**, pick this folder's
   `project.godot`, then **Import & Edit**. The first import takes a few seconds.
3. Press **F5** (or the play button) to run.

Controls on desktop:

| Action  | Keys or mouse                                    |
|---------|--------------------------------------------------|
| Swipe   | Arrow keys, or click and drag on the board        |
| Undo    | Z or Backspace, or the Undo button                |
| Restart | R, or the Restart button                          |

The desktop window opens at phone proportions (405 x 720). The game is laid out
for a 720 x 1280 portrait screen and stretches to fit other sizes.

## Project layout

```text
project.godot            portrait, GL Compatibility renderer (works on most phones)
scenes/main.tscn         the only scene; screens are built in code
scripts/board_logic.gd   ALL game rules: parse, swipe, merge, win check, solver
scripts/board_view.gd    draws the board and animates each swipe
scripts/game.gd          one level: input, move counter, stars, undo, win panel
scripts/level_select.gd  level grid with best stars
scripts/progress.gd      autoload that saves best stars to user://progress.json
scripts/star_row.gd      draws stars as shapes
data/levels.json         the levels the game loads (generated, do not edit)
tests/run_tests.gd       rule tests against the Python solver
tests/swipe_cases.json   test cases (generated)
tools/levels/            Python solver, generator and the source level file
tools/export_levels.py   builds data/levels.json and tests/swipe_cases.json
tools/test_levels.py     pytest check that every stored par is right
```

`tools/` has a `.gdignore` file, so Godot leaves the Python files alone.

## Levels and the solver

`tools/levels/levels.json` is the source of truth for boards, pars and par
solutions. After you add or change a level there:

```bash
python tools/export_levels.py
python -m pytest tools/test_levels.py
```

The export script re-solves every level and stops if a stored par is wrong,
then rewrites `data/levels.json` and the test cases.

Board text uses two characters per cell, separated by spaces: `##` wall,
`..` floor, `++` stopper, `r1` a red ball of size 1, `R3` a red pad that needs a
red 3. Colours are `r`, `b` and `y`.

To make new boards, `tools/levels/gen.py` has the generator used for levels 5 to
20.

## Run the rule tests

The game's rules in `scripts/board_logic.gd` are checked against the Python
solver: 150 cases and 2,014 swipes (every level's par solution, six random
16-swipe walks per level, and the edge cases from the design doc), plus a
re-solve of every level's par with the game's own code.

From this folder, with Godot on your PATH (or use the full path to the .exe):

```bash
godot --headless --path . --import
godot --headless --path . -s res://tests/run_tests.gd
```

The last line printed is the number of checks and failures. The exit code is 0
when everything passes.

## Export an Android build

You need, once:

1. **OpenJDK 17**, for example the Temurin 17 installer from adoptium.net.
2. **The Android SDK.** The easiest way is to install Android Studio and open
   its SDK Manager once; it puts the SDK in
   `C:\Users\<you>\AppData\Local\Android\Sdk`. Install the SDK Platform-Tools,
   Build-Tools and a recent Android platform there.
3. In Godot: **Editor > Editor Settings > Export > Android**, set **Java SDK
   Path** (the JDK 17 folder) and **Android SDK Path** (the folder above).
4. **Editor > Manage Export Templates > Download and Install**, for your Godot
   version.

Then, for a test build on your phone:

1. **Project > Export > Add... > Android**.
2. Leave the defaults. Godot makes a debug keystore by itself the first time.
   Under **Package**, set a unique name such as `com.yourname.mergeglide`.
3. Under **Resources > Filters to export non-resource files**, add `*.json`
   so the level file is packed into the build for sure.
4. **Export Project** and save `mergeglide.apk` (keep **Export With Debug**
   ticked for a test build). Copy it to the phone and open it to install
   (allow installs from unknown sources when asked).

Or turn on USB debugging on the phone, plug it in, and use the Android button
that appears at the top right of the editor to run it straight on the phone.

For the Play Store you will later need an `.aab` file, signed with your own
release keystore: **Project > Install Android Build Template**, then in the
Android export preset turn on **Gradle Build > Use Gradle Build**, set
**Export Format** to AAB, and fill in the release keystore under **Keystore**.
Keep that keystore and its password safe; Play needs the same key for every
update. `.gitignore` keeps keystores and the build template out of git.

## Rules, as built

- A swipe moves every ball up, down, left or right until a wall, the board edge
  or another ball stops it. Balls nearest the wall settle first.
- A ball stopped by a same-colour ball merges into it; the merged ball stays in
  the front ball's cell. Merges chain in one swipe.
- Different colours block each other and never merge. A ball stopped by a wall
  or a stopper does not merge with a ball beyond it.
- A ball that slides onto a stopper stops on it.
- Sizes cap at 9.
- A swipe that moves nothing does not count.
- Stars: 3 at par, 2 within par + 2, 1 for any win. Undo takes back a move and
  its count. All 20 levels are open in this build for testing.
