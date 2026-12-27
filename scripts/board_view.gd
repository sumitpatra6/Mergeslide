extends Control
## Draws the board, pads and balls with plain shapes and animates a swipe.

const COLOURS := {
	"r": Color("#e5484d"),
	"b": Color("#3e7bfa"),
	"y": Color("#f5c518"),
}
const FLOOR := Color("#2a2d38")
const WALL := Color("#14151b")
const STOPPER := Color("#8b8fa3")
const SLIDE_TIME := 0.14

var level: Dictionary = {}
var balls: Dictionary = {}

var _anim: Array = []  # [{colour, size, from, to}] while sliding
var _anim_t := 1.0
var _tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func show_state(new_balls: Dictionary) -> void:
	finish_animation()
	balls = new_balls
	queue_redraw()


## Animate the moves from one swipe, then show `new_balls`.
func animate(old_balls: Dictionary, moves: Array, new_balls: Dictionary) -> void:
	finish_animation()
	_anim = []
	for m in moves:
		var b: Array = old_balls[m["from"]]
		_anim.append({"colour": b[0], "size": b[1], "from": m["from"], "to": m["to"]})
	balls = new_balls
	_anim_t = 0.0
	_tween = create_tween()
	var step := _tween.tween_method(_set_anim_t, 0.0, 1.0, SLIDE_TIME)
	step.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.finished.connect(finish_animation)
	queue_redraw()


func finish_animation() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
	_anim = []
	_anim_t = 1.0
	queue_redraw()


func _set_anim_t(t: float) -> void:
	_anim_t = t
	queue_redraw()


func _cell_size() -> float:
	if level.is_empty():
		return 0.0
	return floorf(minf(size.x / level["w"], size.y / level["h"]))


func _origin() -> Vector2:
	var c := _cell_size()
	return (size - Vector2(level["w"] * c, level["h"] * c)) * 0.5


func _centre(p: Vector2) -> Vector2:
	var c := _cell_size()
	return _origin() + (p + Vector2(0.5, 0.5)) * c


func _draw() -> void:
	if level.is_empty():
		return
	var c := _cell_size()
	var o := _origin()
	var font := ThemeDB.fallback_font
	for y in level["h"]:
		for x in level["w"]:
			var p := Vector2i(x, y)
			var rect := Rect2(o + Vector2(x, y) * c, Vector2(c, c))
			if level["walls"].has(p):
				draw_rect(rect, WALL)
				continue
			draw_rect(rect.grow(-1.0), FLOOR)
			if level["stops"].has(p):
				var m := _centre(Vector2(p))
				var d := c * 0.22
				draw_colored_polygon(PackedVector2Array([
					m + Vector2(0, -d), m + Vector2(d, 0), m + Vector2(0, d), m + Vector2(-d, 0)
				]), STOPPER)
			if level["pads"].has(p):
				var need: Array = level["pads"][p]
				var col: Color = COLOURS.get(need[0], Color.WHITE)
				var m := _centre(Vector2(p))
				draw_arc(m, c * 0.43, 0, TAU, 48, col, maxf(3.0, c * 0.06), true)
				_draw_number(font, m, str(need[1]), c * 0.34, col.lerp(Color.WHITE, 0.2))

	if _anim.is_empty():
		for p in balls:
			_draw_ball(font, Vector2(p), balls[p][0], balls[p][1], c, _on_matching_pad(p))
	else:
		for a in _anim:
			var pos: Vector2 = Vector2(a["from"]).lerp(Vector2(a["to"]), _anim_t)
			_draw_ball(font, pos, a["colour"], a["size"], c, false)


func _on_matching_pad(p: Vector2i) -> bool:
	var pads: Dictionary = level["pads"]
	return pads.has(p) and pads[p][0] == balls[p][0] and pads[p][1] == balls[p][1]


func _draw_ball(font: Font, cell: Vector2, colour: String, n: int, c: float, glow: bool) -> void:
	var m := _origin() + (cell + Vector2(0.5, 0.5)) * c
	var col: Color = COLOURS.get(colour, Color.WHITE)
	var r := c * (0.28 + 0.02 * mini(n, 5))
	if glow:
		draw_circle(m, r + c * 0.06, Color(1, 1, 1, 0.85))
	draw_circle(m, r, col)
	draw_circle(m + Vector2(-r * 0.3, -r * 0.3), r * 0.25, Color(1, 1, 1, 0.25))
	var text_col := Color("#1a1a1a") if colour == "y" else Color.WHITE
	_draw_number(font, m, str(n), c * 0.36, text_col)


func _draw_number(font: Font, centre: Vector2, text: String, font_px: float, col: Color) -> void:
	var fs := int(font_px)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var asc := font.get_ascent(fs)
	var desc := font.get_descent(fs)
	draw_string(font, centre + Vector2(-w * 0.5, (asc - desc) * 0.5), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
