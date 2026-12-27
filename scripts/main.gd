extends Control
## Loads the levels and switches between the level select and the game.

const LevelSelect := preload("res://scripts/level_select.gd")
const Game := preload("res://scripts/game.gd")
const LEVELS_PATH := "res://data/levels.json"

var levels: Array = []
var _screen: Control


func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(LEVELS_PATH))
	if parsed is Array:
		levels = parsed
	else:
		push_error("Could not read " + LEVELS_PATH)
	show_level_select()


func _swap(screen: Control) -> void:
	if _screen:
		_screen.queue_free()
	_screen = screen
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen)


func show_level_select() -> void:
	var s := LevelSelect.new()
	s.levels = levels
	s.level_chosen.connect(start_level)
	_swap(s)


func start_level(index: int) -> void:
	if index < 0 or index >= levels.size():
		show_level_select()
		return
	var g := Game.new()
	g.levels = levels
	g.index = index
	g.back_pressed.connect(show_level_select)
	g.level_requested.connect(start_level)
	_swap(g)
