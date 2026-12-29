extends Node
## Pictures of every screen: Godot --path . res://tests/shots.tscn -- --no-save --out=<folder> [--touch] [--only=a,b]
class PriceShop extends BillingProvider:
	func available() -> bool: return true
	func price(_p: String) -> String: return "TEST 1.000"
	func buy(_p: String) -> void: pass
var out := ""
var only: PackedStringArray = []
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
	Save.enabled = false; Save.data.coins = 137; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply()
	preload("res://tests/bot.gd").all_done(); Save.data.worlds.hutan.levels.erase("3"); Save.data.worlds.kampung.levels["1"].treasures = 5; Save.data.outfits = ["merah", "padi"]; Save.data.wear = "padi"; Save.data.coins = 160
	Game.host = self
	if want("menu"): Game.show_menu(false); await snap("menu"); Save.data.settings.lang = "id"; Game.show_menu(false); await snap("menu_id"); Save.data.settings.lang = "en"
	if want("settings"): Game.show_menu(false); await wait(0.3); UiKit.settings(Game.page, func(): pass); await snap("settings"); Game.show_menu(false); await wait(0.3); Save.data.settings.lang = "id"; UiKit.settings(Game.page, func(): pass); await snap("settings_id"); Save.data.settings.lang = "en"
	if want("map"): for w in Worlds.WORLDS: Save.data.seen.append(w.id)
	if want("map"): Save.data.waiting.clear(); Game.show_map("hutan"); await snap("map")
	if want("shop"): Game.show_shop(); await snap("shop")
	if want("shop2"): Save.data.hats = ["koki"]; Save.data.hat = "koki"; Game.show_shop(); await snap("shop2"); Game.page.page = "hats"; Game.page.build(); await snap("shop3"); Save.data.hat = ""
	if want("map2"): Game.show_map("gunung"); await snap("map2")
	for s in [["kampung1", 4, 0], ["kampung1", 27, 1], ["kampung1", 58, 0.4], ["kampung1", 98, 1], ["kampung1", 133, 2], ["kampung1", 148, 0], ["pasar1", 9, 0], ["pasar1", 37, 1], ["pasar1", 88, 0], ["pasar1", 112, 4], ["hutan3", 9, 0], ["hutan3", 44, 3], ["hutan3", 61, 0], ["hutan3", 107, 2], ["kampung2", 55, 1.2], ["kampung3", 128, 0], ["pasar2", 47, 4.6], ["pasar3", 92, 4], ["hutan1", 39, 3], ["hutan1", 129, 1], ["hutan2", 78, 6], ["hutan2", 45, 3], ["pulau1", 27, 0], ["pulau1", 52, 0], ["pulau1", 98, 1.4], ["pulau2", 60, 1], ["pulau2", 118, 1.6], ["pulau3", 58, 2], ["gunung1", 22, 1], ["gunung1", 40, 2.2], ["gunung1", 99, 0], ["gunung2", 77, 3], ["gunung2", 38, 2.6], ["gunung3", 55, 0], ["gunung3", 116, 2]]:
		var n := "%s_%d" % [s[0], s[1]]
		if not want(n): continue
		Game.play(s[0].left(-1), int(s[0].right(1))); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(s[1], s[2]) - Vector2(0, 3)); l.cam_at = Vector2(l.player.position.x, minf(360, l.player.position.y - 216))
		if s[1] in [27, 88]: l.player.give_power("sambal"); Input.action_press("right")
		if s[1] == 98 or s[1] == 107: Input.action_press("special")
		await snap(n, 0.45)
		for a in ["right", "special"]: Input.action_release(a)
	if want("ride"):
		Save.data.rides = {"teh": {"best": 18680, "medal": 3, "treasures": 7, "paid": 0}, "candi": {"best": 5940, "medal": 2, "treasures": 7, "paid": 0}}; Game.show_rides(); await snap("ride_menu"); Game.play_ride("teh"); await wait(0.6); var l = Game.page; l.hud.root.add_child(preload("res://scripts/ride_touch.gd").new())
		for k in ["first_jump", "first_duck", "stream", "treasure1", "geese", "roller", "bigramp", "baskets", "finish"]:
			var x := 0.0
			for n in l.info.pieces:
				if n == k: break
				for q in RideData.PIECES[n].k: x += q[0]
			l.rider = RideRider.new(l.track, x + {"first_duck": 420, "stream": 300, "bigramp": 420, "finish": 500, "geese": 300, "first_jump": 300}.get(k, 200)); l.rider.vel = Vector2(620, 0); l.prev = l.rider.pos; l.safe = 0.0; l.hearts = 3; l.first = 0; l.cam_at.y = l.rider.pos.y
			if k in ["bigramp", "roller", "stream"]: get_tree().create_timer(0.55).timeout.connect(func(): Input.action_press("jump"))
			if k == "first_duck": get_tree().create_timer(0.3).timeout.connect(func(): Input.action_press("duck"))
			await snap("ride_" + k, {"bigramp": 1.35, "finish": 1.6, "stream": 0.85}.get(k, 0.7))
			for a in ["jump", "duck"]: Input.action_release(a)
		await wait(1.6); await snap("ride_end", 0.5)
	if want("sand"):
		Game.play_ride("pasir"); await wait(0.6); var l = Game.page; l.hud.root.add_child(preload("res://scripts/ride_touch.gd").new())
		for k in ["glide", "dunes", "thorns", "stream", "crabs", "flagway", "bigdune", "ramp", "finish"]:
			var x := 0.0
			for n in l.info.pieces:
				if n == k: break
				for q in RideData.PIECES[n].k: x += q[0]
			l.rider = RideRider.new(l.track, x + {"first_duck": 420, "stream": 300, "bigramp": 420, "finish": 500, "geese": 300, "first_jump": 300}.get(k, 200)); l.rider.vel = Vector2(620, 0); l.prev = l.rider.pos; l.safe = 0.0; l.hearts = 3; l.first = 0; l.cam_at.y = l.rider.pos.y
			if k in ["bigramp", "roller", "stream"]: get_tree().create_timer(0.55).timeout.connect(func(): Input.action_press("jump"))
			if k == "first_duck": get_tree().create_timer(0.3).timeout.connect(func(): Input.action_press("duck"))
			await snap("sand_" + k, {"bigramp": 1.35, "finish": 1.6, "stream": 0.85}.get(k, 0.7))
			for a in ["jump", "duck"]: Input.action_release(a)
		await wait(1.6); await snap("sand_end", 0.5)
	if want("maze"):
		Game.show_rides(); await snap("ride_menu"); Game.play_maze("malam"); await wait(0.9); var m = Game.page
		var t: Control = m.hud.make_touch(); m.hud.root.add_child(t); await snap("maze_start", 0.2)
		var at := func(x: float, f: int, dir: float): var m2 = Game.page; m2.player.place(Game.page.map.at([x, f])); m2.player.facing = dir; m2.cam.position = m2.look_at_point(); m2.down = 0.0
		var foe := func(i: int, x: float, f: int, dir: float): var v = m.villains[i]; v.position = Game.page.map.at([x, f]); v.face = dir; v.path = []; v.ladder = -1; v.time = 0.0; v.reset_physics_interpolation()
		m.safe = 99.0
		for q in [["a", 700, 1], ["b", 1700, 2], ["c", 2600, 1], ["d", 3600, 2], ["e", 4600, 1], ["f", 5700, 2]]: at.call(q[1], q[2], 1.0); await snap("maze_" + q[0], 0.35)
		at.call(3650, 1, 1.0); foe.call(4, 3960, 1, -1.0); await snap("maze_guard", 0.3)
		at.call(1480, 1, 1.0); m.player.position.y += 200; Input.action_press("go_up"); await snap("maze_climb", 0.25); Input.action_release("go_up"); m.player.ladder = -1
		at.call(2850, 1, 1.0); await wait(0.15); Input.action_press("go_down"); await wait(0.1); Input.action_release("go_down"); foe.call(3, 3010, 1, -1.0); await snap("maze_hide", 0.4); m.leave_hide()
		m.safe = 0.0; at.call(4550, 1, -1.0); foe.call(6, 4790, 1, -1.0); m.villains[6].become("alarm"); m.villains[6].last = m.bimo; await snap("maze_alarm", 0.2)
		m.safe = 9.0; at.call(5480, 3, 1.0); foe.call(6, 5800, 3, -1.0); Input.action_press("special"); await wait(0.1); Input.action_release("special"); await snap("maze_pop", 0.02); await snap("maze_dizzy", 0.6)
		for look in [["laut", "caping", ""], ["merah", "", "garuda"]]:
			Worlds.owned = {"lompat_skin_garuda": true}; Save.data.wear = look[0]; Save.data.hat = look[1]; Save.data.skin = look[2]; Game.play_maze("malam"); await wait(1.0); m = Game.page; m.safe = 99.0
			at.call(1480, 1, 1.0); m.player.position.y += 200; Input.action_press("go_up"); await snap("look_%s_climb" % look[0], 0.25); Input.action_release("go_up"); m.player.ladder = -1
			at.call(1800, 0, 1.0); Input.action_press("special"); await wait(0.1); Input.action_release("special"); await snap("look_%s_pop" % look[0], 0.02)
		m.treasures = 7; m.open_gate(); at.call(5900, 0, 1.0); await snap("maze_gate", 0.4); at.call(6235, 0, 1.0); await wait(2.0); await snap("maze_end", 0.4)
	if want("ads"):
		for lang in ["en", "id"]:
			Save.data.settings.lang = lang; Save.data.ads = {"day": 0, "all": 0, "shop": 0}; Save.data.coins = 160; Save.data.seen.append_array(Save.data.outfits); UnlockShow.due(true)
			Game.show_shop(); await snap("ad_shop_" + lang)
			Game.play("kampung", 2); await wait(0.7); Game.page.lives = 1; Game.page.lost_life(); await wait(1.5); await snap("ad_over_" + lang, 0.5)
			Game.play("hutan", 2); await wait(0.7); Game.page.coins = 48; Game.page.treasures = 3; Game.page.win(); await wait(1.8); await snap("ad_done_" + lang, 1.3)
			Game.play_maze("candi"); await wait(0.7); Game.page.coins = 48; Game.page.treasures = 7; Game.page.continued = true; Game.page.score = 9000; Game.page.finish(); await wait(1.6); await snap("ad_maze_" + lang, 0.6)
		Ads.watch("shop", func(): pass); await snap("ad_pretend", 0.5); Ads.source.left = 0.0; Ads.source.end()
	if want("unlock"):
		Save.data.coins = 400; Game.show_shop(); await wait(0.6)
		for q in [["outfit", "ombak", false], ["hat", "mahkota", false], ["premium", "garuda", true], ["world", "gunung", true]]:
			UnlockShow.start([{"kind": q[0], "id": q[1], "paid": q[2], "coins": q[0] == "outfit"}]); var u = UnlockShow.now; var t0 := 0.0
			for k in [0.75, 1.5, 2.15, 2.75, 3.3, 6.2]: await snap("un_%s_%d" % [q[0], k * 100], k - t0); t0 = k
			u.queue_free(); await wait(0.2)
	if want("candi"):
		Game.show_rides(); await snap("ride_menu"); Game.play_maze("candi"); await wait(0.9); var m = Game.page; m.hud.root.add_child(m.hud.make_touch()); await snap("candi_start", 0.2); m.safe = 99.0
		var at := func(x: float, f: int): m.player.place(m.map.at([x, f])); m.down = 0.0
		at.call(1200, 4); m.player.position.y += 120; Input.action_press("go_up"); await snap("candi_climb", 0.2); Input.action_release("go_up"); m.player.ladder = -1
		m.safe = 0.0; at.call(2500, 3); m.villains[3].position = m.map.at([2800, 3]); m.villains[3].become("alarm"); m.villains[3].last = m.bimo; await snap("candi_alarm", 0.2)
	if want("greet"):                                                      # the greeting must not move his feet
		preload("res://tests/bot.gd").all_done(); Save.data.waiting.clear(); Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id); Save.data.coins = 900
		Game.play("kampung"); await wait(0.6); Game.page.win(); await snap("gr_win1", 1.0); await snap("gr_win2", 0.5)
		Game.show_shop(); await snap("gr_shop1"); Save.buy_outfit("laut"); Save.wear("laut"); Game.page.build(); await snap("gr_shop2", 0.3)
		UnlockShow.start([{"kind": "outfit", "id": "laut", "coins": true}]); await snap("gr_un0", 6.0)
		for i in 6: await snap("gr_un%d" % (i + 1), 0.25)
		UnlockShow.start([{"kind": "world", "id": "pasar"}]); await wait(6.0)
		for i in 6: await snap("gr_wo%d" % i, 0.3)
	if want("arena"):
		preload("res://tests/bot.gd").all_done(); Save.data.waiting.clear(); Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id)
		Save.data.arena = {"rush": 5, "stars": {"durian": 7, "crab": 3}, "times": {"durian": 39.0, "crab": 75.0}}; Save.data.daily = {"day": Ads.today(), "id": "stomps", "have": 4, "paid": false, "total": 3}
		Game.show_map(); await snap("ch_map"); Game.show_rides(); await snap("ch_games"); Game.show_challenges(); await snap("ch_page"); Save.data.settings.lang = "id"; Game.show_challenges(); await snap("ch_page_id"); Save.data.settings.lang = "en"
		Worlds.owned.clear(); Game.show_challenges(); await snap("ch_locked"); preload("res://tests/bot.gd").all_done()
		Game.play_rush(2, {"hearts": 2, "time": 41.0, "earned": 15}); await snap("ch_round", 1.0); await snap("ch_fight", 3.0); Daily.on = true; Save.data.daily.id = "boss"
		var l = Game.page; l.boss.hp = 0; l.boss.enter("beaten"); l.boss_beaten(); await snap("ch_beaten", 0.9); await wait(3.0)
		l = Game.page; l.lost_life(); await snap("ch_rush_end", 2.0); Daily.on = false
		Game.play_duel("durian"); await wait(2.5); l = Game.page; l.time = 38.0; l.boss.hp = 0; l.boss.enter("beaten"); l.boss_beaten(); await snap("ch_duel_end", 2.6)
	if want("boss"):
		Game.play("hutan", 3); await wait(0.6)
		var l = Game.page; l.player.place(l.at(149, 1) - Vector2(0, 3)); l.player.safe = 99.0
		await snap("boss1", 1.9); await wait(1.4); await snap("boss2", 0.5); l.boss.waves.clear(); l.boss.enter("dizzy"); await snap("boss3", 0.4)
		l.boss.hp = 0; l.boss.enter("beaten"); l.boss_beaten(); await wait(1.3); l.player.place(l.gem_at + Vector2(0, 58)); await snap("gem", 1.0); await snap("complete", 2.2)
	for b in ["pulau", "gunung"]:
		if not want("boss_" + b): continue
		Game.play(b, 4); await wait(0.6)
		var l = Game.page; l.player.place(l.at(l.d.arena[0] + 3.2, 1) - Vector2(0, 3)); await wait(1.5); l.player.safe = 0.0; l.boss.hp = 2; l.boss.position.x = l.player.position.x + 400
		l.boss.enter("crouch"); await snap(b + "_1", 0.3); await snap(b + "_2", 0.65); l.boss.enter("throw"); await snap(b + "_3", 1.5); l.boss.enter("dizzy"); await snap(b + "_4", 0.3)
	for k in [["goose", "kampung", 2], ["cat", "pasar", 1], ["bat", "hutan", 2], ["fish", "pulau", 1], ["crab", "pulau", 1], ["lizard", "gunung", 1]]:
		if not want("strip_" + k[0]): continue                                            # each new enemy in 8 moments of its trick
		var n := 1
		while n < 3 and not LevelData.L[k[1] + str(n)].enemies.any(func(q): return q[0] == k[0]): n += 1
		Game.play(k[1], n); await wait(0.6)
		var l = Game.page; l.hud.visible = false; var e: Enemy = null
		for q in l.enemies: if q.kind == k[0] and (e == null): e = q
		var home_at: Vector2 = e.position if k[0] != "fish" else Vector2(e.position.x, e.goal.y)
		l.player.set_physics_process(false); l.player.position = home_at + Vector2(-210, 0 if not k[0] in ["bat", "fish"] else 190); l.player.safe = 99.0
		if k[0] == "fish": l.player.position.y = home_at.y
		l.player.place(l.player.position); var seen := Vector2.INF
		while seen.distance_to(l.player.get_global_transform_with_canvas().origin) > 1.0: seen = l.player.get_global_transform_with_canvas().origin; await wait(0.15)
		if k[0] != "fish": e.position = home_at; e.home = home_at; e.hop = 0.0; e.act = ""
		e.wait = 0.0
		var row := Image.create(8 * 400, 330, false, Image.FORMAT_RGB8)
		for i in 8:
			await wait(0.2); await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var c: Vector2 = l.player.get_global_transform_with_canvas().origin
			row.blit_rect(im, Rect2i(clampi(int(c.x) - 90, 0, 880), clampi(int(c.y) - 270, 0, 390), 400, 330), Vector2i(i * 400, 0))
		row.save_png(out + "/strip_" + k[0] + ".png")
	if want("hats"):                                                       # every hat in every drawing, on the real player
		Game.play("kampung"); await wait(0.6)
		var l = Game.page; l.player.set_physics_process(false); l.hud.visible = false
		var sheet := Image.create(12 * 150, 8 * 170, false, Image.FORMAT_RGB8); var row := 0
		for h in Outfits.HATS:
			Outfits.put_on(l.player.sprite, h)
			for i in 12:
				l.player.sprite.frame = [0, 2, 4, 6, 7, 8, 9, 10, 12, 13, 16, 19][i]; l.player.sprite.flip_h = i % 4 == 3; l.player.sprite.offset.x = -6.0 if i % 4 == 3 else 6.0; Outfits.fit(l.player.sprite)
				await get_tree().process_frame; await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var c: Vector2 = l.player.get_global_transform_with_canvas().origin
				sheet.blit_rect(im, Rect2i(int(c.x) - 75, int(c.y) - 150, 150, 170), Vector2i(i * 150, row * 170))
			row += 1
		sheet.save_png(out + "/hats.png")
	if want("run"):                                                       # a film strip: Bimo, chicken and monkey while moving
		Game.play("kampung"); await wait(0.6)
		var l = Game.page; l.player.safe = 0.0; l.player.place(l.at(0.8, 0) - Vector2(0, 3)); await wait(0.5); Input.action_press("right"); await wait(0.15)
		var strip := Image.create(8 * 150, 170, false, Image.FORMAT_RGB8)
		for i in 8:
			await wait(0.05); await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
			var c: Vector2 = l.player.get_global_transform_with_canvas().origin
			strip.blit_rect(im, Rect2i(int(c.x) - 75, int(c.y) - 140, 150, 170), Vector2i(i * 150, 0))
		Input.action_release("right"); strip.save_png(out + "/run.png")
	if want("skins"):                                                      # every printed skin in every drawing, on the real player
		Game.play("kampung"); await wait(0.6)
		var l = Game.page; l.player.set_physics_process(false); l.hud.visible = false; Outfits.put_on(l.player.sprite, "")
		var ids := Outfits.LIST.keys().filter(Outfits.is_skin); var sheet := Image.create(12 * 150, 6 * 170, false, Image.FORMAT_RGB8)
		for r in 6:
			l.player.sprite.material = Outfits.material(ids[r])
			for i in 12:
				l.player.sprite.frame = [0, 2, 4, 6, 7, 8, 9, 10, 12, 13, 16, 19][i]; Outfits.fit(l.player.sprite)
				await get_tree().process_frame; await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var c: Vector2 = l.player.get_global_transform_with_canvas().origin
				sheet.blit_rect(im, Rect2i(int(c.x) - 75, int(c.y) - 150, 150, 170), Vector2i(i * 150, r * 170))
		sheet.save_png(out + "/skins.png")
	if want("paid"):                                                       # skins, hats, mazes: without a shop, with one (made-up prices), owned
		Save.data.waiting.clear(); Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id); Save.data.coins = 700
		for n in 3:
			if n == 0: Worlds.owned.clear()
			elif n == 1: Worlds.set_provider(PriceShop.new()); Worlds.owned.clear()
			else: preload("res://tests/bot.gd").all_done()
			for page in ["clothes", "skins", "hats"]: Game.show_shop(); await wait(0.5); Game.page.page = page; Game.page.build(); await snap("pd_%s%d" % [page, n], 0.3)
			Game.show_rides(); await snap("pd_games%d" % n)
		for q in [["maze", "maze_malam"], ["outfit", "parang"], ["hat", "mahkota"]]: UnlockShow.start([{"kind": q[0], "id": q[1], "paid": true}]); await snap("pd_u_" + q[0], 7.5); UnlockShow.now.free()
	if want("tester"):                                                     # run with --tester
		Save.data.waiting.clear(); Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id)
		for n in 2:
			for page in ["skins", "premium", "hats"]: Game.show_shop(); await wait(0.5); Game.page.page = page; Game.page.build(); await snap("te_%s%d" % [page, n], 0.3)
			Game.show_rides(); await snap("te_games%d" % n); (Worlds.provider as TesterProvider).turn()
	if want("premium"):
		Save.data.skin = "garuda"; Game.show_shop(); await wait(0.6); Game.page.page = "premium"; Game.page.build(); await snap("premium"); Worlds.owned.clear(); Worlds.set_provider(PriceShop.new()); Game.page.build(); await snap("premium2"); preload("res://tests/bot.gd").all_done(); Save.data.skin = ""
	if want("pskins"):                                                     # the premium skins on the real player beside each other, with a hat
		var sheet := Image.create(12 * 150, 3 * 170, false, Image.FORMAT_RGB8)
		for r in 3:
			Save.data.skin = Outfits.PREMIUM.keys()[r]; Save.data.hats = ["caping"]; Save.data.hat = "caping" if r == 1 else ""
			Game.play("kampung"); await wait(0.7); var l = Game.page; l.player.set_physics_process(false); l.hud.visible = false
			for i in 12:
				l.player.sprite.frame = [0, 2, 4, 5, 6, 7, 8, 9, 10, 12, 13, 16][i]; Outfits.fit(l.player.sprite)
				await get_tree().process_frame; await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var c: Vector2 = l.player.get_global_transform_with_canvas().origin
				sheet.blit_rect(im, Rect2i(int(c.x) - 75, int(c.y) - 150, 150, 170), Vector2i(i * 150, r * 170))
		sheet.save_png(out + "/pskins.png"); Save.data.skin = ""; Save.data.hat = ""
	if want("newart"):
		for k in [["pulau", 2, 26, 2], ["pulau", 2, 108, 0], ["pulau", 3, 88, 3], ["pulau", 3, 131, 1.2], ["gunung", 2, 14, 0], ["gunung", 2, 58, 1], ["gunung", 2, 106, 1.8]]:
			Game.play(k[0], k[1]); await wait(0.6)
			var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(k[2], k[3]) - Vector2(0, 3)); await snap("new_%s%d_%d" % [k[0], k[1], k[2]], 0.6)
	if want("shop4"):
		Save.data.stats.stomps = 50; Save.data.stats.music = 11; Game.show_shop(); await wait(0.6)
		for k in ["skins", "goals"]: Game.page.page = k; Game.page.build(); await snap("shop_" + k)
	if want("map3"): Worlds.owned.clear(); Game.show_map("pulau"); await snap("map3"); preload("res://tests/bot.gd").all_done(); Game.show_map("pulau"); await snap("map4")
	if want("map5"):                                                       # the card as a real shop would fill it (a test shop with made-up prices)
		Worlds.owned.clear(); Worlds.set_provider(PriceShop.new()); Game.show_map("pulau"); await snap("map5")
		preload("res://tests/bot.gd").all_done()
	if want("tide"):
		Game.play("pulau", 3); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(48, 4) - Vector2(0, 3))
		for t in [["low", 1.0], ["warn", 4.6], ["high", 9.0]]: l.clock = t[1]; await snap("tide_" + t[0], 0.4)
	if want("geyser"):
		Game.play("gunung", 2); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(34, 2) - Vector2(0, 3)); await wait(0.6)
		for t in [["still", 0.5], ["warn", 2.9], ["blow", 3.9]]:
			for g in l.geysers: g.t = t[1]
			await snap("geyser_" + t[0], 0.25)
	if want("secret"):
		for k in [["kampung", 1, 73.4, 77, 0], ["pasar", 2, 22.4, 26, 1], ["gunung", 3, 60.4, 64, 1]]:
			Game.play(k[0], k[1]); await wait(0.6)
			var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(k[2], k[4]) - Vector2(0, 3)); await snap("secret_%s_a" % k[0], 0.6); l.player.place(l.at(k[3], k[4]) - Vector2(0, 3)); await snap("secret_%s_b" % k[0], 0.6)
	if want("coconut"):
		Game.play("pulau", 1); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(23, 0) - Vector2(0, 3)); await snap("coconut", 1.6)
	if want("pause"): Game.play("pasar"); await wait(0.8); Game.page.hud.toggle_pause(); await snap("pause")
	if want("over"): Game.play("pasar"); await wait(0.8); Game.page.lives = 1; Game.page.lost_life(); await snap("ko", 0.8); await snap("over", 1.5)
	Game.quit()
func want(n: String) -> bool: return only.is_empty() or n in only
func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout
func snap(n: String, after := 0.8) -> void:
	await wait(after); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + n + ".png")
