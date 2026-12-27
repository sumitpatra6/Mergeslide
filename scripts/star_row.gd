extends Control
## Draws three stars, `filled` of them gold. Drawn as shapes so no font
## needs star glyphs.

const GOLD := Color("#f5c518")
const EMPTY := Color(1, 1, 1, 0.22)

var filled := 0:
	set(v):
		filled = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := minf(size.y * 0.5, size.x / 6.6)
	var gap := r * 2.2
	var start_x := size.x * 0.5 - gap
	for i in 3:
		var c := Vector2(start_x + gap * i, size.y * 0.5)
		draw_colored_polygon(star_points(c, r), GOLD if i < filled else EMPTY)


static func star_points(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 10:
		var rad := r if k % 2 == 0 else r * 0.45
		var a := -PI / 2 + k * PI / 5
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	return pts
