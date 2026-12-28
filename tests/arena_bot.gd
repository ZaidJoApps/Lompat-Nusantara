extends "res://tests/bot.gd"
## The test player fights: every duel, and rushes until he is out of hearts. Prints times, stars and rounds.
var log_ := {}
var plan := ["durian", "durian", "durian", "crab", "crab", "giant", "giant", "rush", "rush"]
var delay := 0.0                       # he starts a little later each time, so that no two fights are alike
var seen: Node
var wins := 0
func _ready() -> void:
	process_physics_priority = -10; seed(5); Save.enabled = false; all_done(); Game.host = self; next()
func next() -> void:
	for a in ["left", "right", "jump"]: press(a, false)
	if plan.is_empty(): print("ARENA BOT %s: %d fights won" % ["PASS" if wins >= 3 else "FAIL", wins]); set_physics_process(false); Game.quit(0); return
	var k: String = plan.pop_front(); seen = null; Save.data.arena.rush = 0; seed(plan.size())
	if k == "rush": Game.play_rush()
	else: Game.play_duel(k)
func _physics_process(_d: float) -> void:
	delay = fmod(plan.size() * 0.37, 1.3)
	level = Game.page
	if Game.busy or level == null or not "rush" in level: return
	react = [135.0, 118.0, 150.0, 126.0][plan.size() % 4]
	if level.over and level.hud.ended:
		if seen == level: return
		seen = level
		if level.rush: print("ARENA rush: beaten %d in %.0f s, earned %d" % [level.beaten, level.time, level.earned])
		else: print("ARENA %s: stars %d, %.0f s, hearts lost %d" % [level.kind, level.stars, level.time, level.hearts_lost]); wins += int(level.stars > 0)
		next.call_deferred(); return
	if level.player.hearts < last_hearts: var b: Boss = level.boss; print("  hit t %.0f x %.1f boss %s hp %d %.1f waves %s balls %s" % [level.time, level.player.position.x / 64, b.state, b.hp, b.position.x / 64, b.waves.map(func(w): return snappedf(w.x / 64, 0.1)), level.enemies.filter(func(e): return e.one_way).map(func(e): return snappedf(e.position.x / 64, 0.1))])
	last_hearts = level.player.hearts
	if level.over or not level.player.alive(): for a in ["left", "right", "jump"]: press(a, false)
	elif level.time > delay and level.boss.state != "sleep" and level.boss.state != "beaten": boss(level.player)
	else: press("right", level.time > 0.0 and level.boss.state != "beaten"); press("left", false); press("jump", false)
