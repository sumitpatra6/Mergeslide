extends Node
## Best stars per level, saved on the device.

const SAVE_PATH := "user://progress.json"

var best_stars := {}


func _ready() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			best_stars = data


func get_stars(level_id: int) -> int:
	return int(best_stars.get(str(level_id), 0))


func record(level_id: int, stars: int) -> void:
	if stars > get_stars(level_id):
		best_stars[str(level_id)] = stars
		var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(best_stars))
