extends "res://tests/bot.gd"
## Survival Rush: the test player runs over every piece of road in every place (the durian waits), then runs for real.
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func run(p: Player) -> void:
	travel(p); press("left", false); press("right", true)
func road(w: String) -> void:
	SurvivalData.open(w); Game.play_survival(w); while Game.busy or not is_instance_valid(Game.page) or not "beast" in Game.page: await get_tree().physics_frame
	level = Game.page; level.plan = range(SurvivalData.PIECES.size()); level.record = 0
	var starts := []; var hits_at := {}; var frames := 0; var last_x := 0.0; var still := 0
	var base: float = level.road; for q in SurvivalData.PIECES: starts.append(base); base += q.length
	while level.player.position.x / 64.0 < base and frames < 60 * 150:
		var p: Player = level.player; level.beast.position.x = minf(level.beast.position.x, p.position.x - 750.0)
		if p.hearts < 3: var i := starts.filter(func(x): return x <= p.position.x / 64.0 + 0.5).size() - 1; hits_at[i] = hits_at.get(i, 0) + 3 - p.hearts; p.hearts = 3
		still = still + 1 if p.position.x <= last_x + 1.0 else 0; last_x = maxf(last_x, p.position.x)
		if still > 300: break
		run(p); await get_tree().physics_frame; frames += 1
	press("right", false); press("jump", false)
	ok("%s: every piece can be run in %.0f s (normal %.0f s), hearts lost per piece %s" % [w, frames / 60.0, (base - 20) * 64 / 340.0, hits_at], level.player.position.x / 64.0 >= base and frames / 60.0 < (base - 20) * 64 / 340.0 * 1.25 and hits_at.values().all(func(n): return n <= 2))
	ok("%s: the road behind is cleared away (%d things)" % [w, level.get_child_count()], level.parts.size() < 12 and level.get_child_count() < 700)
func real(w: String, n: int) -> int:
	seed(n); Game.play_survival(w); await get_tree().physics_frame
	while Game.busy or not is_instance_valid(Game.page) or Game.page == level: await get_tree().physics_frame
	level = Game.page; react = [135.0, 118.0, 150.0][n % 3]; held = 0; var frames := 0
	var near := 9999.0; var h := 3; var lost := []
	while not level.over and frames < 60 * 240:
		if level.player.alive(): run(level.player)
		if level.state == "roll": near = minf(near, level.player.position.x - level.beast.position.x - 150.0)
		if level.player.hearts < h: lost.append("%d%s" % [level.metres, "s" if level.player.power == "sambal" else ""])
		h = level.player.hearts
		await get_tree().physics_frame; frames += 1
	for a in ["left", "right", "jump"]: press(a, false)
	print("  run ", w, " ", n, ": ", level.metres, " m, ", frames / 60, " s, ", "caught" if level.caught else "no hearts", ", closest ", int(near), " px, hearts lost at ", lost, ", coins ", level.coins, " earned ", level.earned); return level.metres
func _physics_process(_d: float) -> void: pass
func _ready() -> void:
	var only: String = SurvivalData.PLACES.keys()[int(name.right(1)) - 1]                # survival1_check.tscn = the first place ...
	Engine.time_scale = 1.0; Save.enabled = false; Game.host = self; all_done(); process_physics_priority = -10; Save.data.rides = {"run_kampung": {"best": 500, "medal": 0, "treasures": 0, "paid": 0}, "run_pasar": {"best": 500, "medal": 0, "treasures": 0, "paid": 0}}
	if only != "":
		await road(only); var far: Array = []
		for i in (8 if "--long" in OS.get_cmdline_user_args() else 2): far.append(await real(only, i))
		ok("%s: the durian wins in the end, but not at once %s" % [only, far], far.min() > 40 and far.max() < 3000)
	print("SURVIVAL CHECK: ", bad, " failures"); Game.quit(bad)
