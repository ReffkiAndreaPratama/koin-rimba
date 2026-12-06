extends Node
## Skor tertinggi, disimpan di user://.

const SAVE_PATH := "user://koin_rimba.json"

var best := 0


func _ready() -> void:
	load_score()


func submit(score: int) -> bool:
	if score > best:
		best = score
		save_score()
		return true
	return false


func save_score() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"best": best}))


func load_score() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) == TYPE_DICTIONARY:
		best = int(d.get("best", 0))
