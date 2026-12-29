extends "res://tests/bot.gd"
var film: Node
var what := ""
var from := 0.0
func _ready() -> void: process_physics_priority = -10; seed(5); Game.host = film; Game.play_duel(what.get_slice("_", 1))
func _physics_process(_d: float) -> void:
	level = Game.page
	if Game.busy or level == null or not "rush" in level: return
	if level.over: for a in ["left", "right", "jump"]: press(a, false); film.stop_soon(150)
	elif not level.player.alive(): for a in ["left", "right", "jump"]: press(a, false)
	elif level.time > 0.0 and level.boss.state != "sleep" and level.boss.state != "beaten": boss(level.player)
	else: press("right", level.time > 0.0 and level.boss.state != "beaten"); press("left", false); press("jump", false)
