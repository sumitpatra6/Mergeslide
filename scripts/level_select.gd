extends Control
## Grid of level buttons with the best stars on each. All levels are open in
## this prototype so every board can be tested.

signal level_chosen(index: int)

const StarRow := preload("res://scripts/star_row.gd")

var levels: Array = []


func _ready() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 32)
	margin.add_child(box)

	var title := Label.new()
	title.text = "Mergeglide"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	box.add_child(title)

	var total := 0
	for i in levels.size():
		total += Progress.get_stars(int(levels[i]["id"]))
	var sub := Label.new()
	sub.text = "%d of %d stars" % [total, levels.size() * 3]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 28)
	box.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	scroll.add_child(grid)

	for i in levels.size():
		var id := int(levels[i]["id"])
		var stars := Progress.get_stars(id)
		var b := Button.new()
		b.text = str(id)
		b.custom_minimum_size = Vector2(140, 140)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 40)
		b.pressed.connect(level_chosen.emit.bind(i))
		var row := StarRow.new()
		row.filled = stars
		row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		row.offset_top = -40
		row.offset_bottom = -10
		b.add_child(row)
		grid.add_child(b)

