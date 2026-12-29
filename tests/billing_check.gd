extends Node
## The Google Play code against an imitation of Google's plugin: same signals, same field names. No real purchase happens.
class FakeGoogle extends Node:
	signal connected
	signal disconnected
	signal connect_error(code: int, message: String)
	signal query_product_details_response(r: Dictionary)
	signal query_purchases_response(r: Dictionary)
	signal on_purchase_updated(r: Dictionary)
	var linked := false
	var online := true
	var have := []                    # products that exist in Play Console
	var bought := {}                  # product -> state (1 paid, 2 pending)
	var acked := []
	var code := 0
	var lists := 0
	func get_connection_state() -> int: return 2 if linked else 0
	func is_ready() -> bool: return linked
	func start_connection() -> void:
		linked = online
		if online: connected.emit()
		else: connect_error.emit(2, "offline")
	func query_product_details(ids: PackedStringArray, _t: int) -> void:
		var out := []
		for i in ids: if i in have: out.append({"product_id": i, "one_time_purchase_offer_details_list": [{"formatted_price": "TEST 1"}]})
		query_product_details_response.emit({"response_code": code, "product_details": out})
	func buy_dict(i: String) -> Dictionary: return {"product_ids": [i], "purchase_state": bought[i], "is_acknowledged": i in acked, "purchase_token": i}
	func query_purchases(_t: int) -> void: lists += 1; query_purchases_response.emit({"response_code": 0, "purchases": bought.keys().map(buy_dict)})
	func purchase(i: String) -> Dictionary: return {"response_code": 7 if i in bought else 0}
	func acknowledge_purchase(token: String) -> void: acked.append(token)
	func done(c: int, i := "", state := 1) -> void:
		if i != "": bought[i] = state
		on_purchase_updated.emit({"response_code": c, "purchases": [buy_dict(i)] if i != "" else []})
var bad := 0
var heard := []
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func shop(g: FakeGoogle) -> Node: var p: Node = Worlds.GOOGLE.new(); p.client = g; Worlds.set_provider(p); return p
func _ready() -> void:
	Save.enabled = false; Game.host = self; Worlds.receipts = "user://billing_check.dat"; DirAccess.remove_absolute(Worlds.receipts)
	Worlds.purchase_finished.connect(func(p, r): heard.append([p, r]))
	var g := FakeGoogle.new(); g.online = false; var p := shop(g)
	ok("no internet: nothing can be bought, nothing is open", not Worlds.provider.available() and Worlds.owned.is_empty() and not Worlds.can_buy("pulau") and p.retry > 0.0)
	g.online = true; g.have = ["lompat_skin_kawung", "lompat_maze_candi", "lompat_pulau_legenda"]; p._process(20.0)
	ok("it connects again by itself", Worlds.provider.available() and Worlds.can_buy_thing("kawung") and Worlds.price("lompat_skin_kawung") == "TEST 1")
	ok("a product that is not in Play Console yet: COMING SOON", not Worlds.can_buy_thing("parang") and Worlds.offer("lompat_skin_parang") == Loc.t("soon") and not Worlds.can_buy_bundle() and "TEST 1" in Worlds.offer("lompat_skin_kawung"))
	Worlds.buy_thing("kawung"); ok("tapping BUY alone unlocks nothing", not Worlds.has("kawung"))
	g.done(1); ok("cancelled", heard.back() == ["lompat_skin_kawung", "cancel"] and not Worlds.has("kawung"))
	Worlds.buy_thing("kawung"); g.done(6); ok("error", heard.back()[1] == "error" and not Worlds.has("kawung"))
	Worlds.buy_thing("kawung"); g.done(0, "lompat_skin_kawung", 2); ok("pending (paying in a shop) stays locked and is not confirmed to Google", heard.back()[1] == "pending" and not Worlds.has("kawung") and g.acked.is_empty())
	g.bought["lompat_skin_kawung"] = 1; p._notification(Node.NOTIFICATION_APPLICATION_RESUMED); ok("paid later: open when the player comes back, and confirmed", Worlds.has("kawung") and "lompat_skin_kawung" in g.acked)
	Worlds.buy_thing("maze_candi"); g.done(0, "lompat_maze_candi"); ok("a paid maze opens and only that one", heard.back() == ["lompat_maze_candi", "ok"] and Worlds.has("maze_candi") and not Worlds.has("maze_malam") and Worlds.has("kawung") and "lompat_maze_candi" in g.acked)
	p.buying = ""; p.paid.clear(); Worlds.owned.clear(); p.buy("lompat_maze_candi"); ok("'already owned' opens it from Google's list", Worlds.has("maze_candi") and heard.back()[1] == "ok" and p.buying == "")
	g.bought = {"lompat_pulau_legenda": 2}; p.buy("lompat_pulau_legenda"); ok("'already owned' but not paid: an answer, no unlock, the next purchase works", heard.back()[1] == "error" and not Worlds.is_owned("pulau") and p.buying == "")
	g.bought = {}; g.query_purchases(0); ok("refunded: closed again", Worlds.owned.is_empty())
	g.bought = {"lompat_pulau_legenda": 1}; g.query_purchases(0); ok("restore finds it", Worlds.is_owned("pulau"))
	g.linked = false; g.disconnected.emit(); ok("connection lost: still owned, the shop says so", Worlds.is_owned("pulau") and not Worlds.can_buy_thing("parang") and not Worlds.provider.available())
	var off := FakeGoogle.new(); off.online = false; Worlds.owned.clear(); shop(off); ok("next start without internet: still owned", Worlds.is_owned("pulau") and not Worlds.is_owned("gunung"))
	var fresh := FakeGoogle.new(); fresh.code = 2; fresh.have = ["lompat_hat_koki"]; p = shop(fresh); ok("the price list failed", not Worlds.can_buy_thing("koki")); fresh.code = 0; p._process(20.0); ok("... and is asked again", Worlds.can_buy_thing("koki"))
	ok("every product has a plain id", Array(Worlds.product_ids()).all(func(i): return RegEx.create_from_string("^[a-z0-9][a-z0-9_.]*$").search(i) != null))
	ok("test ads: only with the test feature", Ads.google(true, true) and not Ads.google(false, true) and not Ads.google(true, false))
	DirAccess.remove_absolute(Worlds.receipts)
	print("BILLING CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
