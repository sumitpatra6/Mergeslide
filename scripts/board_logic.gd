extends RefCounted
## Mergeglide rules: parsing, swipe, merge and win check.
##
## This is the one place the game rules live. It matches the Python level
## solver in merge-balls/solver.py, and tests/run_tests.gd checks it against
## cases exported from that solver.
##
## Level text: one row per line, two-character cells separated by spaces.
##   ##  wall        ..  floor        ++  stopper (a ball sliding onto it stops)
##   r1  red ball of size 1 (lowercase colour letter + size)
##   R3  red pad that needs a red ball of size 3 (uppercase + size)
## Colours: r red, b blue, y yellow.
##
## Positions are Vector2i(x, y). Balls are a Dictionary {Vector2i: [colour, size]}.

const MAX_SIZE := 9

const DIRS := {
	"U": Vector2i(0, -1),
	"D": Vector2i(0, 1),
	"L": Vector2i(-1, 0),
	"R": Vector2i(1, 0),
}


static func parse(text: String) -> Dictionary:
	var walls := {}
	var stops := {}
	var pads := {}
	var balls := {}
	var rows := text.strip_edges().split("\n")
	var width := 0
	for y in rows.size():
		var tokens := rows[y].strip_edges().split(" ", false)
		width = maxi(width, tokens.size())
		for x in tokens.size():
			var t: String = tokens[x]
			var p := Vector2i(x, y)
			if t == "##":
				walls[p] = true
			elif t == "++":
				stops[p] = true
			elif t == "..":
				pass
			else:
				var c := t.substr(0, 1)
				var s := t.substr(1).to_int()
				if c == c.to_lower():
					balls[p] = [c, s]
				else:
					pads[p] = [c.to_lower(), s]
	return {
		"w": width,
		"h": rows.size(),
		"walls": walls,
		"stops": stops,
		"pads": pads,
		"balls": balls,
	}


static func inside(level: Dictionary, p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < level["w"] and p.y < level["h"]


## Slides every ball one way. Returns:
##   balls:   the new ball Dictionary
##   moves:   [{from, to, merged}] one per old ball, for animation
##   changed: false when nothing moved (a no-op swipe is not a move)
static func swipe(level: Dictionary, balls: Dictionary, dir: Vector2i) -> Dictionary:
	var walls: Dictionary = level["walls"]
	var stops: Dictionary = level["stops"]
	# Front to back along the swipe, so the ball nearest the wall settles first.
	var order: Array = balls.keys()
	order.sort_custom(func(a, b): return a.x * dir.x + a.y * dir.y > b.x * dir.x + b.y * dir.y)
	var out := {}
	var moves := []
	for p in order:
		var ball: Array = balls[p]
		var cur: Vector2i = p
		var hit_ball := false
		while true:
			var n: Vector2i = cur + dir
			if walls.has(n) or not inside(level, n):
				break
			if out.has(n):
				hit_ball = true
				break
			cur = n
			if stops.has(cur):
				break
		var front: Vector2i = cur + dir
		# Merge only when stopped by a ball of the same colour. Chains allowed.
		if hit_ball and out[front][0] == ball[0]:
			out[front] = [ball[0], mini(out[front][1] + ball[1], MAX_SIZE)]
			moves.append({"from": p, "to": front, "merged": true})
		else:
			out[cur] = [ball[0], ball[1]]
			moves.append({"from": p, "to": cur, "merged": false})
	return {"balls": out, "moves": moves, "changed": state_key(out) != state_key(balls)}


## Won when every pad holds a ball of its colour and size and no ball is off a pad.
static func is_won(level: Dictionary, balls: Dictionary) -> bool:
	var pads: Dictionary = level["pads"]
	if balls.size() != pads.size():
		return false
	for p in pads:
		if not balls.has(p):
			return false
		if balls[p][0] != pads[p][0] or balls[p][1] != pads[p][1]:
			return false
	return true


## Canonical text for a ball set: "y,x,colour,size" sorted by row then column,
## joined by "|". The Python exporter writes the same format.
static func state_key(balls: Dictionary) -> String:
	var keys: Array = balls.keys()
	keys.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	var parts := PackedStringArray()
	for p in keys:
		parts.append("%d,%d,%s,%d" % [p.y, p.x, balls[p][0], balls[p][1]])
	return "|".join(parts)


static func copy_balls(balls: Dictionary) -> Dictionary:
	var out := {}
	for p in balls:
		out[p] = [balls[p][0], balls[p][1]]
	return out


## Fewest swipes to win from `start`, by breadth-first search. -1 if none.
## Used by the tests to re-derive every par with the game's own rules.
static func solve(level: Dictionary, start: Dictionary, limit: int = 200000) -> int:
	var seen := {state_key(start): 0}
	var queue := [start]
	var head := 0
	while head < queue.size():
		var s: Dictionary = queue[head]
		head += 1
		var depth: int = seen[state_key(s)]
		if is_won(level, s):
			return depth
		for d in ["U", "D", "L", "R"]:
			var r := swipe(level, s, DIRS[d])
			if not r["changed"]:
				continue
			var k := state_key(r["balls"])
			if not seen.has(k):
				seen[k] = depth + 1
				queue.append(r["balls"])
		if seen.size() > limit:
			return -1
	return -1
