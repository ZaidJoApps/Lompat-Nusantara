extends "res://tests/bot.gd"
var film: Node
var what := ""
var from := 0.0
func _ready() -> void:
	process_physics_priority = -10; seed(5); set_physics_process(false); number = int(what.right(1)); world = what.left(-1); Game.host = film; Game.play(world, number)
	while Game.busy: await get_tree().process_frame
	level = Game.page; react = 135.0; tries = 4
	if from > 0.0: level.player.place(level.at(from, 0) - Vector2(0, 3))
	set_physics_process(true)
func done(_ok: bool, why: String) -> void: set_physics_process(false); film.note("end " + why); film.stop_soon(120)
