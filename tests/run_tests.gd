extends SceneTree
## Rule tests. Checks scripts/board_logic.gd against cases exported from the
## Python solver (tests/swipe_cases.json), and re-derives every level's par
## with the game's own rules.
##
## Run from the project folder:
##   godot --headless --path . -s res://tests/run_tests.gd
## Exit code 0 means every check passed.

const Logic := preload("res://scripts/board_logic.gd")


func _init() -> void:
	var failures := 0
	var checks := 0

	var cases = JSON.parse_string(FileAccess.get_file_as_string("res://tests/swipe_cases.json"))
	for c in cases:
		var level := Logic.parse(c["board"])
		var balls: Dictionary = level["balls"]
		checks += 1
		if Logic.state_key(balls) != c["start"]:
			failures += 1
			print("FAIL %s: parsed start %s, expected %s" % [c["name"], Logic.state_key(balls), c["start"]])
			continue
		var moves: String = c["moves"]
		for i in moves.length():
			var r := Logic.swipe(level, balls, Logic.DIRS[moves[i]])
			balls = r["balls"]
			var got := Logic.state_key(balls)
			checks += 1
			if got != c["expect"][i]:
				failures += 1
				print("FAIL %s, swipe %d (%s): got %s, expected %s" % [c["name"], i + 1, moves[i], got, c["expect"][i]])
				break
			checks += 1
			if Logic.is_won(level, balls) != bool(c["won"][i]):
				failures += 1
				print("FAIL %s, swipe %d: win check disagrees with the solver" % [c["name"], i + 1])
				break

	var levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	for l in levels:
		var level := Logic.parse(l["board"])
		var par := Logic.solve(level, level["balls"])
		checks += 1
		if par != int(l["par"]):
			failures += 1
			print("FAIL level %d: game rules give par %d, level file says %d" % [l["id"], par, l["par"]])

	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures > 0 else 0)
