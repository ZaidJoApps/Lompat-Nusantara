extends "res://tests/maze_check.gd"
var film: Node
var what := ""
var from := 0.0
func _ready() -> void: Game.host = film; await bot(what.get_slice("_", 1), int(what.get_slice("_", 2))); film.stop_soon(5)
