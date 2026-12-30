extends "res://tests/survival_check.gd"
## Pictures of the new pages and games: Godot --path . res://tests/games_shots.tscn -- --no-save --out=<folder> [--touch]
var out := ""
func snap(n: String, after := 0.7) -> void:
	await get_tree().create_timer(after).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/n_%s.png" % n)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply(); Game.host = self; process_physics_priority = -10
	Game.show_games(); await snap("games_new"); all_done(); Worlds.owned.erase("lompat_gunung_membara"); Goals.check(); Save.data.seen = Worlds.WORLDS.map(func(w): return w.id) + Save.data.outfits; Save.data.waiting.clear()
	Save.data.times = {"kampung1": 36.4, "kampung2": 55.0, "pasar1": 80.3, "pulau4": 105.2}; Save.data.rides = {"run_kampung": {"best": 236, "medal": 1, "treasures": 0, "paid": 0}}
	Game.show_games(); await snap("games"); Save.data.settings.lang = "id"; Game.show_games(); await snap("games_id"); Save.data.settings.lang = "en"
	Game.show_times(); await snap("times"); Game.show_survival(); await snap("places"); Game.show_shop(); await wait2(0.5); Game.page.page = "goals"; Game.page.build(); await snap("goals", 0.3)
	Game.play_timed("kampung", 1); await snap("time0", 1.0); Input.action_press("right"); await snap("time1", 1.6); Input.action_release("right"); level = Game.page; level.time = 44.0; level.win(); await snap("time_end", 2.6)
	for w in ["kampung", "pasar", "hutan"]:
		Save.data.rides["run_" + w] = {"best": 320, "medal": 1, "treasures": 0, "paid": 0}
		Game.play_survival(w); await wait2(0.7); level = Game.page; level.record = 40; await snap(w + "0", 0.45); await snap(w + "1", 0.5); var k := 2
		var left := 60 * 22
		while left > 0 and not level.over:
			run(level.player); level.player.hearts = 3; left -= 1; await get_tree().physics_frame
			if left % 200 == 0: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/n_%s%d.png" % [w, k]); k += 1
			if left == 500: level.beast.position.x = level.player.position.x - 260.0
		for a in ["left", "right", "jump"]: press(a, false)
		await snap(w + "_caught", 1.4); await snap(w + "_end", 1.8)
	Game.quit(0)
func wait2(s: float) -> void: await get_tree().create_timer(s).timeout
