extends Control
## One level: swipe and arrow-key input, move counter against par, stars,
## free undo, restart and the win panel.

signal back_pressed
signal level_requested(index: int)

const Logic := preload("res://scripts/board_logic.gd")
const BoardView := preload("res://scripts/board_view.gd")
const StarRow := preload("res://scripts/star_row.gd")
const SWIPE_MIN_PX := 40.0

var levels: Array = []
var index := 0

var _level: Dictionary
var _par := 0
var _id := 0
var _history: Array = []  # ball states, oldest first; size - 1 = moves
var _won := false

var _board: BoardView
var _moves_label: Label
var _target_label: Label
var _undo_button: Button
var _win_panel: PanelContainer
var _win_label: Label
var _win_stars: StarRow
var _next_button: Button

var _touch_start := Vector2.ZERO
var _touching := false


func _ready() -> void:
	var data: Dictionary = levels[index]
	_id = int(data["id"])
	_par = int(data["par"])
	_level = Logic.parse(data["board"])
	_build_ui()
	_restart()


# --- input -----------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if _won:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
			_touching = true
		elif _touching:
			_touching = false
			_handle_drag(event.position - _touch_start)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var d := ""
		if event.is_action("ui_up"):
			d = "U"
		elif event.is_action("ui_down"):
			d = "D"
		elif event.is_action("ui_left"):
			d = "L"
		elif event.is_action("ui_right"):
			d = "R"
		elif event.keycode == KEY_Z or event.keycode == KEY_BACKSPACE:
			_undo()
		elif event.keycode == KEY_R:
			_restart()
		if d != "":
			try_move(d)
			get_viewport().set_input_as_handled()


func _handle_drag(delta: Vector2) -> void:
	if delta.length() < SWIPE_MIN_PX:
		return
	if absf(delta.x) > absf(delta.y):
		try_move("R" if delta.x > 0 else "L")
	else:
		try_move("D" if delta.y > 0 else "U")


# --- game flow -------------------------------------------------------------

func try_move(d: String) -> void:
	if _won:
		return
	var current: Dictionary = _history.back()
	var r: Dictionary = Logic.swipe(_level, current, Logic.DIRS[d])
	if not r["changed"]:
		return  # a swipe that moves nothing is not a move
	_history.append(r["balls"])
	_board.animate(current, r["moves"], r["balls"])
	_refresh()
	if Logic.is_won(_level, r["balls"]):
		_on_won()


func _undo() -> void:
	if _history.size() <= 1:
		return
	_history.pop_back()
	_won = false
	_win_panel.visible = false
	_board.show_state(_history.back())
	_refresh()


func _restart() -> void:
	_history = [Logic.copy_balls(_level["balls"])]
	_won = false
	if _win_panel:
		_win_panel.visible = false
	_board.show_state(_history.back())
	_refresh()


func moves() -> int:
	return _history.size() - 1


static func stars_for(move_count: int, par: int) -> int:
	if move_count <= par:
		return 3
	if move_count <= par + 2:
		return 2
	return 1


func _on_won() -> void:
	_won = true
	var stars := stars_for(moves(), _par)
	Progress.record(_id, stars)
	var word := "swipe" if moves() == 1 else "swipes"
	_win_label.text = "Solved in %d %s\nPar %d" % [moves(), word, _par]
	_win_stars.filled = stars
	_next_button.visible = index + 1 < levels.size()
	# Let the last slide play before the panel covers the board.
	get_tree().create_timer(BoardView.SLIDE_TIME + 0.1).timeout.connect(_show_win_panel)


func _show_win_panel() -> void:
	if _won:
		_win_panel.visible = true


func _refresh() -> void:
	_moves_label.text = "Moves %d" % moves()
	_target_label.text = "Par %d  ·  2 stars within %d" % [_par, _par + 2]
	_undo_button.disabled = _history.size() <= 1


# --- UI --------------------------------------------------------------------

func _make_button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 96)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 34)
	b.pressed.connect(action)
	return b


func _make_label(size_px: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size_px)
	return l


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	add_child(margin)

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 20)
	margin.add_child(box)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var back := _make_button("Levels", func(): back_pressed.emit())
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.custom_minimum_size = Vector2(180, 80)
	top.add_child(back)
	var title := _make_label(44)
	title.text = "Level %d" % _id
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(180, 0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)

	_moves_label = _make_label(52)
	box.add_child(_moves_label)
	_target_label = _make_label(28)
	_target_label.modulate = Color(1, 1, 1, 0.7)
	box.add_child(_target_label)

	_board = BoardView.new()
	_board.level = _level
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_board)

	var hint := _make_label(24)
	hint.text = "Swipe to slide every ball"
	hint.modulate = Color(1, 1, 1, 0.5)
	box.add_child(hint)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 24)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bottom)
	_undo_button = _make_button("Undo", _undo)
	bottom.add_child(_undo_button)
	bottom.add_child(_make_button("Restart", _restart))

	_build_win_panel()


func _build_win_panel() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_win_panel = PanelContainer.new()
	_win_panel.custom_minimum_size = Vector2(560, 0)
	_win_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#20222c")
	style.set_corner_radius_all(24)
	style.set_content_margin_all(36)
	style.border_color = Color(1, 1, 1, 0.15)
	style.set_border_width_all(2)
	_win_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_win_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	_win_panel.add_child(box)
	_win_stars = StarRow.new()
	_win_stars.custom_minimum_size = Vector2(0, 90)
	box.add_child(_win_stars)
	_win_label = _make_label(40)
	box.add_child(_win_label)
	_next_button = _make_button("Next level", func(): level_requested.emit(index + 1))
	box.add_child(_next_button)
	box.add_child(_make_button("Undo last swipe", _undo))
	box.add_child(_make_button("Play again", _restart))
	box.add_child(_make_button("Levels", func(): back_pressed.emit()))
