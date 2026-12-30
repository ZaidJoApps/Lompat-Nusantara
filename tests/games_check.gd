extends "res://tests/arena_check.gd"
## The games page, Time Attack and the rules of Survival Rush: what opens when, what is saved, what is paid.
func up(text: String) -> void: Game.page.find_child(text, true, false).pressed.emit(); await wait(1.0)
func _ready() -> void:
	Game.host = self; Save.path = "user://games_check.json"; DirAccess.remove_absolute(Save.path); Save.enabled = true; Save.load_game(); Save.data.settings.lang = "en"; Daily.on = false
	ok("a new player: nothing of it is open", not TimeAttack.any() and not SurvivalData.open("kampung") and not Game.play_timed("kampung", 1) and not Game.play_survival("kampung") and not Game.play_survival("gunung") and not Daily.can_do("run"))
	Game.show_games(); await wait(); ok("and the games page says so", Game.page.find_child("Open_m_run", true, false).disabled and Game.page.find_child("Open_m_time", true, false).disabled and not Game.page.find_child("Open_m_slides", true, false).disabled); fits("page fits, locked")
	var direct = preload("res://scripts/survival.gd").new(); direct.world = "kampung"; add_child(direct); await wait(1.0); direct.queue_free(); ok("the scene opened directly shows the page instead", at("survival_menu.gd"))
	direct = preload("res://scripts/time_run.gd").new(); direct.world = "gunung"; add_child(direct); await wait(1.0); direct.queue_free(); ok("Time Attack too", at("time_menu.gd"))
	var done := {"done": true, "treasures": 0, "coins": 40, "paid": 40}
	for w in ["kampung", "gunung"]: Save.data.worlds[w] = {"levels": {"1": done.duplicate(), "2": done.duplicate()}}
	ok("finished levels are open, unfinished and not owned ones are not", TimeAttack.open("kampung", 2) and not TimeAttack.open("kampung", 3) and not TimeAttack.open("gunung", 2) and not Game.play_timed("gunung", 2))
	Save.data.goals = Goals.LIST.keys(); Save.data.seen.append_array(Save.data.outfits); Save.data.waiting.clear()
	for lang in ["id", "en"]:
		Save.data.settings.lang = lang; Game.show_games(); await wait(); fits("games page fits: " + lang)
		Game.show_survival(); await wait(); fits("places fit: " + lang); Game.show_times(); await wait(); fits("levels fit: " + lang)
	# the way through the pages
	Game.games_back = Game.show_menu; Game.show_games(); await wait()
	for q in [["Open_m_run", "survival_menu.gd"], ["Open_m_time", "time_menu.gd"], ["Open_m_slides", "ride_menu.gd"], ["Open_challenges", "challenge_menu.gd"]]:
		await up(q[0]); ok("%s opens" % q[1], at(q[1])); await click("BACK"); ok("and BACK returns", at("games_menu.gd"))
	await click("BACK"); ok("BACK again: the menu", at("main_menu.gd"))
	# Time Attack
	ok("medals", TimeAttack.medal("kampung1", 38.0) == 3 and TimeAttack.medal("kampung1", 38.1) == 2 and TimeAttack.medal("kampung1", 70.0) == 1 and TimeAttack.medal("kampung1", 77.0) == 0 and TimeAttack.medal("kampung1", INF) == 0 and TimeAttack.text(65.27) == "1:05.2" and TimeAttack.text(59.99) == "0:59.9")
	Save.data.coins = 0; Game.show_times(); await wait(); await up("Time_kampung1"); var l = Game.page; ok("a level starts with its enemies, coins and treasures", at("time_run.gd") and l.enemies.size() > 3 and l.items.filter(func(q): return q.kind == "chest").size() == 3)
	await wait(1.0); ok("the clock waits for the first step", l.time == 0.0); Input.action_press("right"); await wait(0.6); Input.action_release("right"); ok("then it runs", l.time > 0.3)
	l.time = 50.0; for q in l.items: if q.kind == "chest": l.take(q); break
	ok("a treasure takes 3 seconds off", absf(l.time - 47.0) < 0.3); get_tree().paused = false
	l.lives = 1; l.player.hearts = 1; l.player.safe = 0.0; l.player.hurt(0); await wait(2.0); ok("no game over here", not l.over and l.player.alive() and l.player.hearts == 3)
	l.coins = 20; l.time = 45.0; l.win(); await ended(); await wait(0.4); ok("45 seconds: silver, saved, paid like a second run + 40", l.medal == 2 and absf(Save.data.times.kampung1 - 45.0) < 0.1 and Save.data.coins == 10 + 10 + 40); fits("board fits")
	await click("PLAY AGAIN"); l = Game.page; l.time = 60.0; l.win(); await ended(); await wait(0.4); ok("a slower run changes nothing and pays no medal", l.medal == 1 and not l.record and Save.data.times.kampung1 < 46.0 and Save.data.coins == 60)
	Game.play_timed("kampung", 1); await wait(); l = Game.page; l.time = 30.0; l.win(); await ended(); await wait(0.4); ok("gold pays only the new medal", l.medal == 3 and l.record and Save.data.coins == 80)
	await click("OTHER LEVELS"); ok("the board leads to the levels", at("time_menu.gd"))
	# Survival Rush
	Save.data.coins = 0; ok("the other places are closed", not SurvivalData.open("pasar")); Game.play_survival("kampung"); await wait(2.6); l = Game.page; ok("the durian falls down and rolls", l.state == "roll" and l.beast.position.x < l.player.position.x)
	Game.page.go_back(); await wait(0.3); var x: float = l.beast.position.x; await wait(0.5); ok("pause stops him", get_tree().paused and l.beast.position.x == x); await click("RESUME")
	l.coins = 30; l.metres = 160; l.player.safe = 99.0; l.player.position.x = l.beast.position.x + 60.0; await wait(0.3); ok("a touch ends the run, whatever protects him", l.caught and not l.player.alive()); await ended()
	ok("160 m: bronze, all coins, saved", l.medal == 1 and SurvivalData.metres("kampung") >= 160 and Save.data.coins == 30 + 20 and Save.ride("run_kampung").medal == 1); fits("end board fits")
	var ad: Button = Game.page.find_child("Ad_continue", true, false); ok("one more chance for an ad", ad != null)
	l.hud.menu = null; UiKit.close(ad); l.hud.ended = false; l.go_on(); await wait(0.5); ok("he goes on, the durian is far behind and waits a moment", l.state == "wait" and l.player.alive() and not l.over and l.player.position.x - l.beast.position.x > 500.0)
	await wait(1.3); ok("then he rolls again", l.state == "roll"); l.player.safe = 0.0; l.player.hearts = 1; l.player.hurt(0); await ended(); await wait(0.4); ok("the same coins are not paid twice, and no second chance", Save.data.coins == 50 and Game.page.find_child("Ad_continue", true, false) == null)
	Save.data.rides.run_kampung.best = 200; ok("200 m open the market, not the jungle", SurvivalData.open("pasar") and not SurvivalData.open("hutan"))
	Game.play_survival("kampung"); await wait(2.6); l = Game.page; l.hud.toggle_pause(); await click("OTHER PLACES"); ok("leaving is always possible", at("survival_menu.gd") and not get_tree().paused)
	# the save
	Save.data.times.kampung2 = 41.5; Save.store(); Save.load_game(); ok("saved and read again", absf(Save.data.times.kampung2 - 41.5) < 0.01 and SurvivalData.metres("kampung") == 200)
	var f := FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"times": {"kampung1": -4, "nix": 20.0, "pasar1": "x"}, "rides": {"run_gunung": {"best": 9000}, "run_pasar": {"best": "a"}}}'); f.close(); Save.load_game()
	ok("nonsense in the file is ignored", Save.data.times.is_empty() and not Save.data.rides.has("run_gunung") and SurvivalData.metres("pasar") == 0)
	DirAccess.remove_absolute(Save.path); print("GAMES CHECK: ", bad, " failures"); Game.quit(bad)
