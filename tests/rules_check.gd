extends Node
## Saving, world order, premium locks and the shop interface. Uses its own save file, never the player's.
class FakeShop extends BillingProvider:
	var answer := "ok"
	func available() -> bool: return true
	func buy(product: String) -> void:
		if answer == "ok": purchases_verified.emit(PackedStringArray([product]))
		purchase_result.emit(product, answer)
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func _ready() -> void:
	Game.host = self
	Save.path = "user://rules_check.json"; Save.enabled = true
	DirAccess.remove_absolute(Save.path); Save.load_game()
	ok("new game: only world 1 is open", Worlds.can_enter("kampung") and not Worlds.can_enter("pasar") and not Worlds.can_enter("hutan"))
	ok("premium worlds are locked", not Worlds.can_enter("pulau") and not Worlds.can_enter("gunung"))
	ok("only level 1 of it", not Worlds.can_enter("kampung", 2) and not Worlds.can_enter("kampung", 4) and not Worlds.can_enter("kampung", 0))
	Save.finish("kampung", 1, 30, 5); Save.finish("kampung", 1, 12, 2)
	ok("level 1 opens level 2, not world 2", Worlds.can_enter("kampung", 2) and not Worlds.can_enter("kampung", 3) and not Worlds.can_enter("pasar") and Worlds.next_level("kampung") == 2)
	Save.finish("kampung", 2, 0, 0); Save.finish("kampung", 3, 0, 0)
	ok("finishing world 1 opens world 2", Worlds.can_enter("pasar") and not Worlds.can_enter("hutan"))
	Save.load_game()
	ok("progress is still there after a restart", Save.is_done("kampung") and Save.data.coins == 42 and Save.level_percent("kampung", 1) == 100 and Save.percent("kampung") == 80)
	for n in 3: Save.finish("pasar", n + 1, 0, 0); Save.finish("hutan", n + 1, 0, 0)
	ok("a finished campaign opens no premium world", not Worlds.can_enter("pulau") and not Worlds.can_enter("gunung"))
	Save.data.worlds["pulau"] = {"levels": {"1": {"done": true, "treasures": 7, "coins": 1}}}; Save.store(); Save.load_game()
	ok("an edited save opens no premium world", not Worlds.can_enter("pulau"))
	Save.data.worlds.erase("pulau")
	ok("play() refuses a locked world", not Game.play("pulau"))
	var l := Game.LEVEL.instantiate(); l.world = "gunung"; add_child(l)
	ok("the level scene refuses a locked world by itself", l.player == null and not l.is_processing()); 
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(l): l.queue_free()
	Worlds.buy("pulau"); await get_tree().process_frame
	ok("pressing buy without a shop unlocks nothing", not Worlds.is_owned("pulau"))
	var shop := FakeShop.new(); Worlds.set_provider(shop)
	Worlds.buy("pulau"); await get_tree().process_frame
	ok("the shop sells the worlds and the bundle", Worlds.is_owned("pulau") and Worlds.can_buy("gunung") and Worlds.can_buy_bundle())
	shop.purchases_verified.emit(PackedStringArray())
	ok("no test access in this build", not TesterProvider.allowed())
	for a in ["cancel", "error", "pending"]:
		shop.answer = a; shop.buy("lompat_pulau_legenda"); ok("answer '%s' unlocks nothing" % a, not Worlds.is_owned("pulau"))
	shop.answer = "ok"; shop.buy("lompat_pulau_legenda")
	ok("a verified purchase unlocks its world only", Worlds.is_owned("pulau") and not Worlds.is_owned("gunung"))
	ok("... its first level only", Worlds.can_enter("pulau") and not Worlds.can_enter("pulau", 2) and not Worlds.can_enter("gunung"))
	shop.buy(Worlds.BUNDLE); ok("the bundle unlocks both", Worlds.is_owned("pulau") and Worlds.is_owned("gunung"))
	shop.purchases_verified.emit(PackedStringArray()); ok("a refund locks it again", not Worlds.is_owned("pulau") and not Worlds.can_enter("pulau"))
	Save.data.coins = 100
	ok("an outfit costs coins", Save.buy_outfit("laut") and Save.data.coins == 20 and Save.data.wear == "laut")
	ok("not twice, and not without enough coins", not Save.buy_outfit("laut") and not Save.buy_outfit("emas") and Save.data.coins == 20)
	ok("a hat costs coins too", not Save.buy_hat("mahkota") and not Save.buy_hat("caping") and Save.data.hat == "")
	Save.data.coins = 150; ok("a bought hat is worn", Save.buy_hat("caping") and Save.data.coins == 50 and Save.data.hat == "caping")
	Save.put_hat("koki"); ok("only your own hats can be worn", Save.data.hat == "caping")
	Save.load_game(); ok("clothes are still there after a restart", Save.data.wear == "laut" and "laut" in Save.data.outfits and Save.data.hat == "caping")
	Save.wear("emas"); ok("only your own clothes can be worn", Save.data.wear == "laut")
	var f := FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"version":1,"coins":77,"worlds":{"kampung":{"done":true,"treasures":3,"coins":9},"pasar":{"done":true,"treasures":0,"coins":1},"hutan":{"done":true,"treasures":1,"coins":2}},"settings":{}}'); f.close(); Save.load_game()
	ok("a save from the first version keeps its progress", Save.data.coins == 77 and Save.level_done("kampung", 1) and not Save.level_done("kampung", 2) and Worlds.can_enter("pasar", 2) and Save.level_done("hutan", 3) and Worlds.can_enter("hutan", 1) and Worlds.can_enter("hutan", 3))
	f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string("{broken"); f.close(); Save.load_game()
	ok("a damaged save starts clean without a crash", Save.data.coins == 0 and not Save.is_done("kampung"))
	f = FileAccess.open(Save.path, FileAccess.WRITE); f.store_string('{"coins":"x","worlds":{"kampung":5,"pasar":{"done":"yes","treasures":[]}},"settings":{"music":"loud"}}'); f.close(); Save.load_game()
	ok("wrong value types are ignored", Save.data.coins == 0 and not Save.is_done("pasar"))
	for k in Loc.T: if Loc.T[k].size() != 2 or Loc.T[k][0] == "" or Loc.T[k][1] == "": ok("text " + k, false)
	DirAccess.remove_absolute(Save.path); DirAccess.remove_absolute(Save.path + ".broken")
	print("RULES CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
