extends "res://tests/ui_check.gd"
## Boss Rush, duels and the task of the day: nothing opens a premium boss early, nothing pays twice, a missed day is free.
func ended() -> void:
	for i in 60: if Game.page.get("hud") != null and Game.page.hud.ended: return
	else: await wait(0.1)
func fight() -> Node: await wait(0.6); var l = Game.page; l.start_boss(); await wait(0.1); return l
func beat(l: Node) -> void: l.boss.hp = 0; l.boss.enter("beaten"); l.boss_beaten()
func fits(what: String) -> void:
	var all := true
	for p in Game.page.find_children("*", "PanelContainer", true, false): if p.is_visible_in_tree(): var q: Rect2 = p.get_global_rect(); all = all and q.position.x >= 4 and q.end.x <= 1276 and q.size.y <= 700
	for b in Game.page.find_children("*", "Button", true, false): if b.is_visible_in_tree(): all = all and get_viewport().get_visible_rect().encloses(b.get_global_rect())
	ok(what, all)
func _ready() -> void:
	Game.host = self; Save.path = "user://arena_check.json"; DirAccess.remove_absolute(Save.path); Save.enabled = true; Save.load_game(); Save.data.settings.lang = "en"; Daily.on = false
	# who may fight whom
	ok("a new player has no boss", Arena.order().is_empty() and not Game.play_rush() and not Game.play_duel("durian") and not Game.play_duel("nobody"))
	Game.show_challenges(); await wait(); ok("everything is locked and says why", find("START!").disabled and Game.page.find_child("Duel_durian", true, false).disabled); fits("locked page fits")
	Game.show_map(); await wait(); var direct := Game.ARENA.new(); direct.kind = "giant"; add_child(direct); await wait(1.0); direct.queue_free(); ok("the scene opened directly shows the page instead", at("challenge_menu.gd"))
	var done := {"done": true, "treasures": 0, "coins": 0}
	for w in ["kampung", "pasar", "hutan"]: Save.data.worlds[w] = {"levels": {"1": done.duplicate(), "2": done.duplicate(), "3": done.duplicate(), "4": done.duplicate()}}
	ok("beaten in his world: the durian is open, only he", Arena.order() == ["durian"] and Arena.of_round(3) == "durian")
	for w in ["pulau", "gunung"]: Save.data.worlds[w] = {"levels": {"1": done.duplicate(), "2": done.duplicate(), "3": done.duplicate(), "4": done.duplicate()}}
	ok("a save that says so opens no premium boss", Arena.order() == ["durian"] and not Game.play_duel("crab"))
	Worlds._on_verified(Worlds.product_ids()); ok("owned and beaten: all three, in turn", Arena.order() == ["durian", "crab", "giant"] and Arena.of_round(1) == "durian" and Arena.of_round(3) == "giant" and Arena.of_round(4) == "durian")
	Goals.check(); Save.data.seen.append_array(Save.data.outfits); Save.data.waiting.clear()
	# a duel
	Save.data.coins = 100; Game.play_duel("durian"); var l = await fight(); ok("a full boss, three hearts, no enemies, chests or coins", l.boss.hits == 4 and l.player.hearts == 3 and l.enemies.is_empty() and l.items.is_empty() and l.kind == "durian")
	l.player.hurt(0); l.time = 200.0; beat(l); await ended(); ok("beaten, but hurt and slow: one star, 25 coins", l.stars == 1 and Save.data.coins == 125); fits("result fits")
	ok("no way to buy the fight back with an ad", Game.page.find_child("Ad_continue", true, false) == null)
	await click("PLAY AGAIN"); l = await fight(); l.time = 20.0; beat(l); await ended(); ok("unhurt and fast: the two new stars are paid", l.stars == 7 and Save.data.coins == 125 + 45)
	Game.play_duel("durian"); l = await fight(); l.time = 90.0; beat(l); await ended(); ok("again: 5 coins, stars and best time stay", Save.data.coins == 175 and Save.data.arena.stars.durian == 7 and Save.data.arena.times.durian < 25.0)
	Game.play_duel("crab"); l = await fight(); l.player.hearts = 1; l.player.safe = 0.0; l.player.hurt(0); await ended(); ok("lost: no star, no coins, one try", l.stars == 0 and Save.data.coins == 175 and not Save.data.arena.stars.has("crab")); fits("lost board fits"); await click("CHALLENGES"); ok("and back to the page", at("challenge_menu.gd"))
	Game.play_duel("durian"); l = await fight(); Game.page.go_back(); await wait(0.3); ok("a fight can be paused", get_tree().paused); await click("CHALLENGES"); await wait(1.2); ok("leaving pays nothing", at("challenge_menu.gd") and not get_tree().paused and Save.data.coins == 175)
	# the rush
	Game.play_rush(); l = await fight(); ok("round 1: the durian with 3 hits", l.boss.hits == 3 and l.boss.tempo == 1.0 and l.number_of_round == 1); ok("the boss is in the picture", absf(l.boss.position.x - l.cam.get_screen_center_position().x) < 560.0)
	l.player.hearts = 1; beat(l); await wait(3.0); l = Game.page; ok("round 2: the crab, faster, one heart back, coins paid", l.kind == "crab" and l.hearts == 2 and l.player.hearts == 2 and l.boss.tempo > 1.0 and Save.data.coins == 190 and Save.data.arena.rush == 1)
	l.start_boss(); beat(l); await wait(3.0); l = Game.page; ok("never more than 3 hearts", l.player.hearts == 3 and l.kind == "giant"); l.start_boss(); beat(l); await wait(3.0); l = Game.page
	ok("after the giant it starts over", l.kind == "durian" and l.number_of_round == 4); l.start_boss(); l.player.hearts = 1; l.player.safe = 0.0; l.player.hurt(0); await ended()
	ok("out of hearts: 3 beaten, bronze, the goal is reached", l.beaten == 3 and Arena.medal(3) == 1 and Save.data.arena.rush == 3 and "g_rush" in l.new_goals); fits("rush board fits")
	ok("the rush pays 45 for a first 3", l.earned == 45)
	Save.rush_round(1); ok("a shorter rush keeps the record", Save.data.arena.rush == 3); ok("it never gets impossible", Arena.tempo(99) == 1.5 and Arena.medal(8) == 3 and Arena.medal(2) == 0)
	# the task of the day
	Daily.on = true; var today := Ads.today(); var q := Daily.task(today); var seen := {}
	for i in 40: seen[Daily.task(today + 1 + i).id] = true
	ok("every task gets its turn", seen.size() == Daily.NEED.size())
	var ids: Array = []; for i in 9: ids.append(Daily.task(today + 100 + i).id)
	ok("never the same one two days running", range(8).all(func(i): return ids[i] != ids[i + 1]))
	Save.data.daily = {"day": today, "id": "stomps", "have": 0, "paid": false, "total": 0}; var purse: int = Save.data.coins
	Daily.note("coins", 500); ok("other things do not count", Save.data.daily.have == 0); for i in 9: Save.count("stomps")
	ok("9 of 10: not yet", not Daily.task().paid and Save.data.coins == purse); Save.count("stomps"); Save.count("stomps"); ok("10: paid once, one stamp", Daily.task().paid and Save.data.coins == purse + 50 and Daily.stamps() == 1)
	Daily.note("stomps", 50); ok("no second pay today", Save.data.coins == purse + 50); Save.load_game(); ok("still done after a restart", Daily.task().paid and Daily.stamps() == 1)
	Daily.task(today - 3); ok("clock set back: no new task", Save.data.daily.paid); q = Daily.task(today + 9); ok("days missed: the stamp stays, a new task", not q.paid and q.total == 1 and q.have == 0)
	Save.data.daily = {"day": today, "id": "slide", "have": 0, "paid": false, "total": 6}; purse = Save.data.coins; Daily.note("slide"); ok("7th stamp: 200 coins, a full card", Save.data.coins == purse + 200 and Daily.stamps() == 7)
	q = Daily.task(today + 1); ok("then a new card", Daily.task(today + 1).total == 7 and int(q.total) % 7 == 0)
	Save.data.daily = {"day": today, "id": "boss", "have": 0, "paid": false, "total": 2}; Game.play_duel("durian"); l = await fight(); beat(l); await ended(); ok("a boss in the arena counts", Daily.task().paid)
	Save.data.daily = {"day": today, "id": "level", "have": 1, "paid": false, "total": 2}; Save.finish("kampung", 1, 5, 0); ok("a finished level counts", Daily.task().paid)
	Save.data.daily = {"day": today, "id": "maze", "have": 0, "paid": false, "total": 2}; Save.finish_ride("sawah", 5, 100, 1, 0); ok("a slide is no maze", not Daily.task().paid); Save.finish_ride(MazeData.MAZES.keys()[0], 5, 100, 1, 0); ok("a maze is", Daily.task().paid)
	Save.data.worlds = {}; ok("no boss task without a boss", range(40).all(func(i): return Daily.task(today + 200 + i).id != "boss"))
	# a damaged save
	var f := FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"version": 3, "daily": {"day": "x", "id": "gold", "have": -4, "paid": 7, "total": null}, "arena": {"rush": "a", "stars": {"durian": 99, "cow": 3}, "times": {"durian": -1, "crab": "z"}}}'); f.close(); Save.load_game()
	ok("nonsense in the save is cleaned", Save.data.daily.have == 0 and Save.data.daily.total == 0 and not Save.data.daily.paid and Save.data.arena.rush == 0 and int(Save.data.arena.stars.get("durian", 0)) <= 7 and not Save.data.arena.stars.has("cow") and Save.data.arena.times.is_empty() and NEED_OK())
	# the page, both languages, every task
	preload("res://tests/bot.gd").all_done(); Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id); Save.data.waiting.clear(); Save.data.arena = {"rush": 12, "stars": {"durian": 7, "crab": 3}, "times": {"durian": 39.0, "crab": 75.0}}
	for lang in ["id", "en"]:
		Save.data.settings.lang = lang
		for t in Daily.NEED: Save.data.daily = {"day": today, "id": t, "have": 0, "paid": false, "total": 3}; Game.show_challenges(); await wait(0.45); fits("page fits: %s %s" % [t, lang])
	Save.data.daily = {"day": today, "id": "slide", "have": 0, "paid": false, "total": 3}; Game.show_map(); await wait(); ok("a red dot leads the way", Game.page.find_child("Dot", true, false) != null)
	await click("GAMES"); await click("CHALLENGES"); ok("games -> challenges", at("challenge_menu.gd")); await click("GO!"); ok("GO! leads to the slides", at("ride_menu.gd")); Daily.note("slide"); await wait(0.3); Game.show_map(); await wait(); ok("done: no dot", Game.page.find_child("Dot", true, false) == null)
	Game.show_challenges(); await wait(); await click("FIGHT!"); ok("a duel starts from the page", at("boss_arena.gd")); Game.show_challenges(); await wait(); await click("START!"); ok("the rush too", at("boss_arena.gd") and Game.page.rush)
	DirAccess.remove_absolute(Save.path); print("ARENA CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
func NEED_OK() -> bool: return Daily.NEED.has(Daily.task().id)
