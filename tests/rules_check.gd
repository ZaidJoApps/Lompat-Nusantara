extends Node
## Saving, world order, premium locks and the shop interface. Uses its own save file, never the player's.
class FakeShop extends BillingProvider:
	var answer := "ok"
	func available() -> bool: return true
	func buy(product: String) -> void:
		if answer == "ok": purchases_verified.emit(PackedStringArray([product]))
		purchase_result.emit(product, answer)
class RealShop extends FakeShop:
	func keeps_receipts() -> bool: return true
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func _ready() -> void:
	Game.host = self
	Save.path = "user://rules_check.json"; Save.enabled = true; Worlds.receipts = "user://rules_check.dat"; DirAccess.remove_absolute(Worlds.receipts)
	DirAccess.remove_absolute(Save.path); Save.load_game()
	ok("new game: only world 1 is open", Worlds.can_enter("kampung") and not Worlds.can_enter("pasar") and not Worlds.can_enter("hutan"))
	ok("premium worlds: only the free try of level 1", Worlds.can_enter("pulau") and Worlds.is_trial("gunung", 1) and not Worlds.can_enter("pulau", 2) and not Worlds.can_enter("gunung", 4) and not Worlds.is_owned("pulau"))
	ok("only level 1 of it", not Worlds.can_enter("kampung", 2) and not Worlds.can_enter("kampung", 4) and not Worlds.can_enter("kampung", 0))
	Save.finish("kampung", 1, 30, 5); Save.finish("kampung", 1, 12, 2)
	ok("level 1 opens level 2, not world 2", Worlds.can_enter("kampung", 2) and not Worlds.can_enter("kampung", 3) and not Worlds.can_enter("pasar") and Worlds.next_level("kampung") == 2)
	Save.finish("kampung", 2, 0, 0); Save.finish("kampung", 3, 0, 0)
	ok("finishing world 1 opens world 2", Worlds.can_enter("pasar") and not Worlds.can_enter("hutan"))
	Save.load_game()
	ok("progress is still there after a restart", Save.is_done("kampung") and Save.data.coins == 66 and Save.level_percent("kampung", 1) == 100 and Save.percent("kampung") == 80)
	for n in 3: Save.finish("pasar", n + 1, 0, 0); Save.finish("hutan", n + 1, 0, 0)
	ok("a finished campaign opens no premium world", not Worlds.can_enter("pulau", 2) and not Worlds.can_enter("gunung", 2))
	Save.data.worlds["pulau"] = {"levels": {"1": {"done": true, "treasures": 7, "coins": 1}}}; Save.store(); Save.load_game()
	ok("an edited save (or a finished free try) opens no premium world", not Worlds.can_enter("pulau", 2))
	Save.data.worlds.erase("pulau")
	ok("play() refuses a locked world", not Game.play("pulau", 2))
	var l := Game.LEVEL.instantiate(); l.world = "gunung"; l.number = 2; add_child(l)
	ok("the level scene refuses a locked world by itself", l.player == null and not l.is_processing()); 
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(l): l.queue_free()
	Worlds.buy("pulau"); await get_tree().process_frame
	ok("pressing buy without a shop unlocks nothing", not Worlds.is_owned("pulau"))
	var shop := FakeShop.new(); Worlds.set_provider(shop)
	ok("the shop sells the worlds and the bundle", Worlds.can_buy("pulau") and Worlds.can_buy("gunung") and Worlds.can_buy_bundle())
	Worlds.buy("pulau"); await get_tree().process_frame; ok("buying through the shop unlocks it", Worlds.is_owned("pulau"))
	shop.purchases_verified.emit(PackedStringArray())
	ok("no test access in this build", not TesterProvider.allowed())
	for a in ["cancel", "error", "pending"]:
		shop.answer = a; shop.buy("lompat_pulau_legenda"); ok("answer '%s' unlocks nothing" % a, not Worlds.is_owned("pulau"))
	shop.answer = "ok"; shop.buy("lompat_pulau_legenda")
	ok("a verified purchase unlocks its world only", Worlds.is_owned("pulau") and not Worlds.is_owned("gunung"))
	ok("... its first level only", Worlds.can_enter("pulau") and not Worlds.can_enter("pulau", 2) and not Worlds.can_enter("gunung", 2))
	ok("owning one world: the bundle is not sold any more", not Worlds.can_buy_bundle() and Worlds.can_buy("gunung"))
	shop.buy(Worlds.BUNDLE); ok("the bundle unlocks both", Worlds.is_owned("pulau") and Worlds.is_owned("gunung"))
	shop.purchases_verified.emit(PackedStringArray()); ok("a refund locks it again", not Worlds.is_owned("pulau") and Worlds.is_trial("pulau", 1))
	shop.purchases_verified.emit(PackedStringArray(["lompat_pulau_legenda", "lompat_gunung_membara"]))
	ok("both worlds bought one by one: the bundle is not sold", not Worlds.can_buy_bundle())
	shop.purchases_verified.emit(PackedStringArray())
	# premium skins
	Save.wear_skin("garuda"); ok("a skin that is not bought cannot be worn", Outfits.current() == "merah" and Save.data.skin == "")
	Save.data.skin = "garuda"; ok("... not with an edited save either", Outfits.current() == "merah" and not Save.buy_outfit("merah"))
	# the unlock show: only for what the shop has confirmed
	if UnlockShow.now != null: UnlockShow.now.free()
	Save.data.waiting = []; UnlockShow.bought("lompat_skin_garuda", "ok"); ok("an unconfirmed 'ok' is not celebrated", UnlockShow.now == null)
	UnlockShow.bought("lompat_skin_garuda", "cancel"); UnlockShow.bought("lompat_skin_garuda", "error"); ok("a cancelled or failed purchase is not celebrated", UnlockShow.now == null and Save.data.waiting.is_empty())
	UnlockShow.bought("lompat_skin_garuda", "pending"); Save.load_game(); ok("a pending purchase is remembered, not celebrated", UnlockShow.now == null and Save.data.waiting == ["lompat_skin_garuda"] and not UnlockShow.due(false).any(func(q): return q.kind == "premium"))
	shop.purchases_verified.emit(PackedStringArray(["lompat_skin_garuda"])); ok("it is celebrated when the shop confirms it, once", UnlockShow.due(false).any(func(q): return q.kind == "premium" and q.id == "garuda" and q.paid) and UnlockShow.due(false).is_empty())
	ok("the bundle shows both worlds", UnlockShow.of_product(Worlds.BUNDLE).map(func(q): return q.id) == ["pulau", "gunung"])
	ok("the show unlocks nothing by itself", not Worlds.is_owned("pulau") and not Outfits.owns("golden")); shop.purchases_verified.emit(PackedStringArray())
	Save.data.skin = ""; shop.answer = "pending"; Worlds.buy_thing("garuda"); ok("a pending skin is not worn yet", not Outfits.owns("garuda"))
	shop.answer = "ok"; Worlds.buy_thing("garuda"); Save.wear_skin("garuda")
	ok("a bought skin can be worn, opens no world and no other skin", Outfits.current() == "garuda" and not Worlds.is_owned("pulau") and not Outfits.owns("golden") and not Worlds.can_buy_thing("garuda") and Worlds.can_buy_thing("golden"))
	Save.load_game(); ok("the chosen skin is still there after a restart", Outfits.current() == "garuda")
	shop.purchases_verified.emit(PackedStringArray()); ok("after a refund Bimo wears his own clothes", Outfits.current() == "merah")
	shop.buy(Worlds.BUNDLE); ok("the bundle holds the worlds, not the skins", Worlds.is_owned("pulau") and not Outfits.owns("garuda")); Save.data.skin = ""
	shop.purchases_verified.emit(PackedStringArray())
	# batik skins, special hats and the mazes: real money only
	Save.data.coins = 99999; var paid := Worlds.goods().keys(); ok("17 things are sold besides the worlds, each with its own product", paid.size() == 17 and Worlds.product_ids().size() == 20 and range(20).all(func(i): return Worlds.product_ids().find(Worlds.product_ids()[i]) == i))
	ok("no coins buy them", paid.all(func(t): return not Save.buy_outfit(t) and not Save.buy_hat(t)) and Save.data.coins == 99999)
	for t in paid: Save.wear(t); Save.put_hat(t); Save.wear_skin(t)
	ok("they cannot be put on", Outfits.current() == "merah" and Outfits.hat() == "")
	Save.data.wear = "kawung"; Save.data.hat = "mahkota"; ok("not with an edited save either", Outfits.current() == "merah" and Outfits.hat() == "")
	ok("the mazes are locked", MazeData.MAZES.keys().all(func(m): return not Game.play_maze(m)))
	var mz := preload("res://scripts/maze.gd").new(); mz.ride = "candi"; add_child(mz); ok("the maze scene refuses by itself", mz.player == null and not mz.is_processing()); mz.queue_free(); await get_tree().create_timer(0.6).timeout
	ok("no daily task needs a locked maze", range(40).all(func(i): return Daily.task(Ads.today() + 500 + i).id != "maze"))
	shop.answer = "cancel"; Worlds.buy_thing("kawung"); shop.answer = "pending"; Worlds.buy_thing("maze_malam"); ok("cancelled or pending: nothing", not Worlds.has("kawung") and not Worlds.has("maze_malam"))
	shop.answer = "ok"; Worlds.buy_thing("kawung"); Save.wear("kawung"); ok("a bought batik skin can be worn, opens nothing else", Outfits.current() == "kawung" and Worlds.owned.size() == 1)
	shop.purchases_verified.emit(PackedStringArray(["lompat_skin_kawung", "lompat_hat_mahkota", "lompat_maze_candi"])); Save.put_hat("mahkota"); ok("so can a hat; one maze opens only itself", Outfits.hat() == "mahkota" and Worlds.has("maze_candi") and not Worlds.has("maze_malam") and not Game.play_maze("malam"))
	ok("each has its own celebration", UnlockShow.of_product("lompat_hat_mahkota") == [{"kind": "hat", "id": "mahkota", "paid": true}] and UnlockShow.of_product("lompat_maze_candi")[0].kind == "maze" and UnlockShow.of_product("lompat_skin_kawung").size() == 1)
	Save.store(); Save.load_game(); ok("still worn after a restart", Outfits.current() == "kawung" and Outfits.hat() == "mahkota")
	shop.purchases_verified.emit(PackedStringArray()); ok("after a refund: gone, and his own clothes are back", Outfits.current() == "merah" and Outfits.hat() == "" and not Worlds.has("maze_candi"))
	var of := FileAccess.open(Save.path, FileAccess.WRITE); of.store_string('{"version":3,"coins":10,"outfits":["merah","laut","kawung","harimau"],"wear":"kawung","hats":["caping","peci"],"hat":"caping"}'); of.close(); Save.load_game()
	ok("coins spent on them earlier come back, the rest stays", Save.data.coins == 10 + 300 + 100 + 100 and Save.data.outfits == ["merah", "laut"] and Save.data.hats == ["peci"] and Outfits.current() == "merah" and Outfits.hat() == "")
	Save.store(); Save.load_game(); ok("only once", Save.data.coins == 510)
	Save.data = Save.fresh()
	var tp := TesterProvider.new(); Worlds.set_provider(tp); var all_open := Worlds.has("koki") and Worlds.is_owned("pulau"); tp.turn(); ok("the test build can show everything open and everything locked, and sells nothing", all_open and Worlds.owned.is_empty() and not Worlds.can_buy_thing("koki") and not Worlds.can_buy("pulau")); tp.turn(); Worlds.set_provider(shop if is_instance_valid(shop) and not shop.is_queued_for_deletion() else FakeShop.new())
	# offline: only a real shop's confirmed answer is remembered
	ok("a test shop leaves no receipts", not FileAccess.file_exists(Worlds.receipts))
	var real := RealShop.new(); Worlds.set_provider(real); real.purchases_verified.emit(PackedStringArray(["lompat_pulau_legenda"]))
	Worlds.owned.clear(); Worlds.set_provider(RealShop.new())
	ok("bought earlier, now offline: still open", Worlds.is_owned("pulau") and not Worlds.is_owned("gunung"))
	Worlds.provider.purchases_verified.emit(PackedStringArray()); Worlds.owned.clear(); Worlds.set_provider(RealShop.new())
	ok("a refund also clears the receipts", not Worlds.is_owned("pulau"))
	Worlds.owned["lompat_pulau_legenda"] = true; Worlds.store_receipts(); Worlds.owned.clear()
	var raw := FileAccess.get_file_as_bytes(Worlds.receipts); var rf := FileAccess.open(Worlds.receipts, FileAccess.WRITE); rf.store_string('{"time":9999999999,"products":["lompat_pulau_legenda"]}'); rf.close(); Worlds.load_receipts()
	ok("hand-written receipts open nothing", not Worlds.is_owned("pulau") and raw.size() > 40)
	DirAccess.remove_absolute(Worlds.receipts); Worlds.set_provider(FakeShop.new())
	# coins: nothing is paid twice
	Save.data = Save.fresh()
	ok("leaving pays the coins once", Save.bank("kampung", 1, 20) == 20 and Save.bank("kampung", 1, 20) == 0 and Save.bank("kampung", 1, 25) == 5 and not Save.level_done("kampung", 1) and not Save.started("kampung"))
	ok("then finishing pays only the rest + treasures", Save.finish("kampung", 1, 40, 1) == 25)
	ok("a replay pays half, an old treasure nothing", Save.finish("kampung", 1, 40, 1) == 20 and Save.finish("kampung", 1, 0, 1) == 0 and Save.finish("kampung", 1, 0, 2) == 10)
	for n in 4: Save.finish("pulau", n + 1, 1, 0)
	Save.load_game(); ok("a 4th level is saved", Save.level_done("pulau", 4) and Save.is_done("pulau"))
	Save.data = Save.fresh(); Save.data.stats.stomps = 50; Save.finish("kampung", 1, 10, 7); var won := Goals.check()
	ok("a goal pays its coins once", won == ["g_stomp"] and Save.data.coins == 10 + 30 + 100 and Goals.check().is_empty() and Save.data.outfits == ["merah"])
	Save.load_game(); ok("goals are still there after a restart", Goals.done("g_stomp") and Save.data.stats.stomps == 50)
	Save.data = Save.fresh(); ok("leaving a slide pays its coins once", Save.bank_ride("teh", 30) == 30 and Save.bank_ride("teh", 30) == 0 and Save.ride("teh").medal == 0)
	ok("arriving pays the rest, the treasures and the medal", Save.finish_ride("teh", 50, 3, 9000, 2) == 20 + 20 + 40)
	ok("sliding again pays half and keeps the best", Save.finish_ride("teh", 50, 1, 4000, 1) == 25 and Save.ride("teh").best == 9000 and Save.ride("teh").medal == 2)
	Save.load_game(); ok("the slide is still there after a restart", Save.ride("teh").best == 9000 and Save.ride("teh").treasures == 3 and Save.ride("teh").medal == 2)
	Save.finish_ride("malam", 10, 7, 5000, 1); Save.load_game(); ok("so is the maze", Save.ride("malam").best == 5000 and Save.ride("malam").treasures == 7)
	Save.data = Save.fresh()
	Save.data.coins = 320
	ok("an outfit costs coins", Save.buy_outfit("laut") and Save.data.coins == 20 and Save.data.wear == "laut")
	ok("not twice, and not without enough coins", not Save.buy_outfit("laut") and not Save.buy_outfit("emas") and Save.data.coins == 20)
	ok("a hat costs coins too", not Save.buy_hat("peci") and not Save.buy_hat("pancing") and Save.data.hat == "")
	Save.data.coins = 450; ok("a bought hat is worn", Save.buy_hat("pancing") and Save.data.coins == 50 and Save.data.hat == "pancing")
	Save.put_hat("koki"); ok("only your own hats can be worn", Save.data.hat == "pancing")
	Save.load_game(); ok("clothes are still there after a restart", Save.data.wear == "laut" and "laut" in Save.data.outfits and Save.data.hat == "pancing")
	Save.wear("emas"); ok("only your own clothes can be worn", Save.data.wear == "laut")
	var f := FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"version":1,"coins":77,"worlds":{"kampung":{"done":true,"treasures":3,"coins":9},"pasar":{"done":true,"treasures":0,"coins":1},"hutan":{"done":true,"treasures":1,"coins":2}},"settings":{}}'); f.close(); Save.load_game()
	ok("a save from the first version keeps its progress", Save.data.coins == 77 and Save.level_done("kampung", 1) and not Save.level_done("kampung", 2) and Worlds.can_enter("pasar", 2) and Save.level_done("hutan", 3) and Worlds.can_enter("hutan", 1) and Worlds.can_enter("hutan", 3))
	f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"version":2,"coins":310,"outfits":["merah","laut"],"wear":"laut","hats":["peci"],"hat":"peci","worlds":{"kampung":{"levels":{"1":{"done":true,"treasures":7,"coins":60}}},"gunung":{"levels":{"1":{"done":true,"treasures":1,"coins":5},"2":{"done":true,"treasures":2,"coins":6},"3":{"done":true,"treasures":4,"coins":7}}}},"settings":{"music":0.2,"sfx":0.3,"lang":"id"}}'); f.close(); Save.load_game()
	ok("a 0.3.0 save keeps coins, clothes, settings and levels", Save.data.coins == 310 and Save.data.wear == "laut" and Save.data.hat == "peci" and Save.data.settings.lang == "id" and Save.level("kampung", 1).treasures == 7 and Save.level_done("gunung", 3) and Save.level("gunung", 4).treasures == 4 and not Save.level_done("gunung", 2))
	ok("... and is not paid again for old coins", Save.bank("kampung", 1, 60) == 0)
	var had: Dictionary = Save.data.duplicate(true); had.erase("seen"); had.erase("waiting"); f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string(JSON.stringify(had)); f.close(); Save.load_game()
	ok("an older save is not flooded with celebrations", UnlockShow.due(true).is_empty())
	f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string("{broken"); f.close(); Save.load_game()
	ok("a damaged save starts clean without a crash", Save.data.coins == 0 and not Save.is_done("kampung"))
	f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"coins":"x","worlds":{"kampung":5,"pasar":{"done":"yes","treasures":[]}},"settings":{"music":"loud"}}'); f.close(); Save.load_game()
	ok("wrong value types are ignored", Save.data.coins == 0 and not Save.is_done("pasar"))
	for k in Loc.T: if Loc.T[k].size() != 2 or Loc.T[k][0] == "" or Loc.T[k][1] == "": ok("text " + k, false)
	DirAccess.remove_absolute(Save.path); DirAccess.remove_absolute(Save.path + ".broken")
	for n in ["bimo", "skin_garuda", "skin_golden", "skin_guardian"]:          # the greeting: only his arm and face move, never his feet
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://assets/chars/%s.png" % n)); var w := im.get_width() / 8; var h := im.get_height() / 3; var mids: Array = []
		for q in [0, 1, 2, 7, 11, 13, 14, 15]:
			var low := 0; var x0 := 9999; var x1 := 0
			for y in range(h - 1, h - 70, -1):
				for x in w: if im.get_pixel(q % 8 * w + x, q / 8 * h + y).a > 0.5: low = maxi(low, y); x0 = mini(x0, x); x1 = maxi(x1, x)
				if low > 0 and y <= low - 14: break
			mids.append((x0 + x1) / 2.0)
		ok("%s: the feet stand still in every standing drawing" % n, mids.max() - mids.min() <= 1.5)
		if mids.max() - mids.min() > 1.5: print("   ", mids)
	print("RULES CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
