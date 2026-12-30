extends Node
## Every button is clicked with a real mouse event and must lead to the right page; then two fingers on the touch controls.
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func wait(s := 0.7) -> void: await get_tree().create_timer(s, true).timeout
func find(text: String, from: Node = null) -> Button:
	if from == null: from = self
	var hit: Button = null
	if from is Button and from.is_visible_in_tree() and from.text == text: hit = from
	for c in from.get_children(): 
		var x := find(text, c)
		if x != null: hit = x                                            # the topmost one
	return hit
func big(id: String) -> void:                                            # one of the big menu buttons
	var b: Button = Game.page.find_child("Big_" + id, true, false); ok("%s is on the screen" % id, b != null and get_viewport().get_visible_rect().encloses(b.get_global_rect())); tap(b.get_global_rect().get_center()); await wait()
func open(id: String) -> void: tap(Game.page.find_child("Open_" + id, true, false).get_global_rect().get_center()); await wait()
func click(text: String) -> bool:
	var b := find(text)
	if b == null: ok("button '%s' exists" % text, false); return false
	var p := b.get_global_rect().get_center()
	if not get_viewport().get_visible_rect().encloses(b.get_global_rect()): ok("button '%s' is on the screen" % text, false)
	tap(p); await wait(); return true
func tap(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = p; e.global_position = p
		get_viewport().push_input(e, true)
func finger(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = down; get_viewport().push_input(e, true)
func party(kind: String, id: String, button: String) -> void:             # the unlock show: seen, skipped with a tap, closed
	var u = UnlockShow.now; ok("unlocking %s is celebrated" % id, u != null and u.item.kind == kind and u.item.id == id)
	if u == null: return
	ok("it takes a moment", not u.ready_now); tap(Vector2(640, 300)); await wait(0.3); ok("a tap skips to the end", u.ready_now); await click(button); ok("and it closes", UnlockShow.now == null)
func at(script: String) -> bool: return Game.page.get_script().resource_path.ends_with(script)

func _ready() -> void:
	Save.enabled = false; Game.host = self; Save.data.settings.lang = "en"
	Game.show_menu(false); await wait()
	await click("SETTINGS"); ok("settings open, with the privacy policy", find("BACK") != null and find("PRIVACY POLICY") != null and not find("PRIVACY POLICY").disabled and UiKit.PRIVACY.begins_with("https://"))
	await click("English"); ok("language changes", Save.data.settings.lang == "id" and find("KEMBALI") != null)
	await click(Loc.t("lang_name")); await click("BACK"); ok("settings close", find("BACK") == null and find("SETTINGS") != null)
	await big("rides"); ok("games open", at("games_menu.gd")); await click("BACK"); ok("games -> menu, where he came from", at("main_menu.gd")); await big("shop"); ok("the shop opens", at("shop.gd")); await click("BACK")
	Game.show_map(); await wait(); ok("the map opens", at("world_map.gd"))
	for id in Game.page.pins:
		tap(Game.page.pins[id].button.get_global_rect().get_center() if id != "hutan" else Game.page.pins[id].button.get_global_rect().get_center() - Vector2(60, 0)); await wait(0.2)
		if Game.page.pick != id: ok("island %s can be chosen" % id, false)
	ok("islands can be chosen", true)
	ok("premium world shows COMING SOON, no price", find("COMING SOON") != null and find("COMING SOON").disabled)
	await click("RESTORE PURCHASES"); ok("restore answers honestly", Game.page.note == Loc.t("no_shop"))
	await click("BACK"); ok("back to the menu", at("main_menu.gd"))
	await big("adventure"); ok("a new player starts in world 1", at("level.gd") and Game.page.world == "kampung")
	await click("II"); ok("pause stops the game", get_tree().paused)
	await click("SETTINGS"); await click("BACK"); ok("settings return to pause", get_tree().paused and find("RESUME") != null)
	await click("RESUME"); ok("resume", not get_tree().paused)
	var e := InputEventAction.new(); e.action = "pause"; e.pressed = true; Input.parse_input_event(e); await wait(0.3); ok("Escape pauses", get_tree().paused)
	var old := Game.page; await click("RESTART LEVEL"); ok("restart", at("level.gd") and Game.page != old and not get_tree().paused)
	await click("II"); await click("WORLD MAP"); ok("pause -> map", at("world_map.gd") and not get_tree().paused)
	await click("1"); await click("II"); await click("MAIN MENU"); ok("pause -> menu", at("main_menu.gd") and not get_tree().paused)
	for b in [["TRY AGAIN", "level.gd"], ["WORLD MAP", "world_map.gd"], ["MAIN MENU", "main_menu.gd"]]:
		Game.play("kampung"); await wait(); Game.page.hud.show_game_over(); await wait(0.4); await click(b[0]); ok("game over -> " + b[0], at(b[1]))
	Game.play("kampung"); await wait(); Game.page.over = true; Save.finish("kampung", 1, 9, 1); Game.page.hud.show_complete(false); await wait(0.4)
	await click("NEXT LEVEL"); ok("next level", at("level.gd") and Game.page.number == 2)
	Save.finish("kampung", 2, 0, 0); Game.play("kampung", 3); await wait(); Game.page.over = true; Save.finish("kampung", 3, 0, 0); Game.page.hud.show_complete(false); await wait(0.4)
	await click("CONTINUE"); ok("last level: continue -> map on the next world", at("world_map.gd") and Game.page.pick == "pasar"); await party("world", "pasar", "LATER")
	await click("1"); ok("level button on the map", at("level.gd") and Game.page.world == "pasar" and Game.page.number == 1)
	Goals.check(); Save.data.coins = 310; Game.show_map(); await wait(); ok("a new world is celebrated once", UnlockShow.now == null); await click("SHOP"); ok("shop opens", at("shop.gd"))
	await click("300"); await party("outfit", Save.data.wear, "GREAT!"); ok("an outfit can be bought", Save.data.coins == 10 and Save.data.wear in ["laut", "padi"])
	await click("WEAR"); ok("clothes can be changed", Save.data.wear == "merah")
	Save.data.coins = 400; await click("HATS"); await click("400"); await party("hat", Save.data.hat, "GREAT!"); ok("a hat can be bought", Save.data.coins == 0 and Save.data.hat == "pancing")
	await click("TAKE OFF"); ok("and taken off", Save.data.hat == "")
	await click("SKINS"); ok("batik skins: marked, COMING SOON without a shop, never free", find("COMING SOON").disabled and find("WEAR") == null and Game.page.find_children("Badge", "", true, false).size() == 6)
	await click("PREMIUM"); ok("premium skins: COMING SOON without a shop", find("COMING SOON") != null and find("COMING SOON").disabled and find("WEAR") == null)
	await click("RESTORE PURCHASES"); ok("restore in the shop answers honestly", Game.page.note == Loc.t("no_shop"))
	await click("GOALS"); ok("the list of goals opens", Game.page.page == "goals")
	await click("BACK"); ok("shop -> menu", at("main_menu.gd"))
	Game.show_rides(); await wait(); ok("both mazes are locked", find("SNEAK IN!") == null and Game.page.find_child("Buy_maze_malam", true, false).disabled and Game.page.find_child("Buy_maze_candi", true, false).disabled); for m in MazeData.MAZES: Worlds.owned["lompat_maze_" + m] = true
	for id in RideData.RIDES.keys() + MazeData.MAZES.keys(): Save.data.rides[id] = {"best": 88888, "medal": 3, "treasures": 7, "paid": 0}
	for lang in ["id", "en"]:
		Save.data.settings.lang = lang; Game.show_rides(); await wait()
		var cards := Game.page.find_children("*", "PanelContainer", true, false).filter(func(c): return c.name != "Badge"); var inside := cards.size() == RideData.RIDES.size() + MazeData.MAZES.size()
		for c in cards: var q: Rect2 = c.get_global_rect(); inside = inside and q.position.x >= 8 and q.end.x <= 1272 and q.size.y <= 630      # the windowless test screen is square: 640 = 720 less the title
		if not inside: print("    cards: ", cards.map(func(c): return c.get_global_rect()), " view ", get_viewport().get_visible_rect())
		ok("all game cards fit with big scores (%s)" % lang, inside)
	Save.data.rides = {}; Game.show_menu(); await wait()
	if Loc.touch():
		Game.play("kampung"); await wait(); var t: Control = Game.page.hud.touch; var p: Player = Game.page.player
		var s: Dictionary = t.spots(); var o := t.global_position
		finger(0, o + s.right[0], true); await wait(0.4); var x := p.position.x; await wait(0.2)
		ok("holding the right arrow runs", p.position.x > x + 20)
		finger(1, o + s.jump[0], true); await wait(0.15)
		ok("second finger jumps while running", p.velocity.y < 0 and p.velocity.x > 100)
		finger(1, o + s.jump[0], false); ok("first finger still holds", Input.is_action_pressed("right") and not Input.is_action_pressed("jump"))
		var d := InputEventScreenDrag.new(); d.index = 0; d.position = o + s.left[0]; get_viewport().push_input(d, true)
		ok("the thumb slides to the left arrow", Input.is_action_pressed("left") and not Input.is_action_pressed("right"))
		finger(0, o + s.left[0], false); await wait(0.5); finger(2, o + s.special[0], true); await wait(0.1); ok("angklung button", p.shake_wait > 0)
		finger(2, o + s.special[0], false); finger(3, o + s.right[0], true); Game.page.hud.toggle_pause(); ok("pausing lets go of the arrows", not Input.is_action_pressed("right")); Game.page.hud.toggle_pause()
	var free := true
	for w in Worlds.WORLDS:
		Game.show_map(w.id); await wait(); var m = Game.page
		for id in m.pins: free = free and not m.card.get_global_rect().intersects(m.pins[id].tag.get_global_rect()) and not m.card.get_global_rect().has_point(m.pins[id].button.get_global_rect().get_center()) and Rect2(Vector2.ZERO, m.size).encloses(m.pins[id].tag.get_global_rect())
	ok("the details never cover an island", free)
	Game.show_map(); await wait(); await click("GAMES"); await open("m_slides"); ok("the slides open", at("ride_menu.gd")); await click("SLIDE!"); ok("a slide starts", at("ride.gd"))
	if Loc.touch():
		var r = Game.page; finger(0, Vector2(900, 400), true); await wait(0.1); ok("a touch on the right half jumps", not r.rider.ground); finger(0, Vector2(900, 400), false)
		finger(1, Vector2(300, 400), true); await wait(0.1); ok("a touch on the left half ducks", r.rider.duck); finger(1, Vector2(300, 400), false)
	Game.page.go_back(); await wait(0.4); ok("a slide can be paused", get_tree().paused); await click("WORLD MAP"); ok("and left", at("ride_menu.gd") and not get_tree().paused); await click("SNEAK IN!"); ok("the maze starts", at("maze.gd"))
	if Loc.touch():
		var m = Game.page; var x: float = m.bimo.x; finger(0, Vector2(250, 500), true); var d2 := InputEventScreenDrag.new(); d2.index = 0; d2.position = Vector2(340, 500); get_viewport().push_input(d2, true); await wait(0.3); ok("the thumb stick moves Bimo", m.bimo.x > x + 20)
		var a: int = m.ammo; var p2: Vector2 = m.hud.touch.global_position + m.hud.touch.spots().special[0]; finger(1, p2, true); await wait(0.1); ok("POP shoots while he walks", m.ammo == a - 1 and m.hud.touch.stick.x > 0.5); finger(1, p2, false); finger(0, Vector2(340, 500), false)
	Game.page.go_back(); await wait(0.4); ok("the maze can be paused", get_tree().paused); await click("WORLD MAP"); ok("and left", at("ride_menu.gd") and not get_tree().paused); await click("BACK"); await click("BACK"); ok("slides -> games -> map", at("world_map.gd"))
	Game.show_map(); await wait(); get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await wait(); ok("Android back: map -> menu", at("main_menu.gd"))
	Game.play("kampung"); await wait(); get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST); await wait(0.3); ok("Android back in a level pauses", get_tree().paused)
	Save.data.worlds = {"kampung": {"levels": {"1": {"done": true, "treasures": 0, "coins": 0}}}}
	for lang in ["id", "en"]:
		Save.data.settings.lang = lang; Game.show_menu(); await wait(); var inside := true
		for b in Game.page.find_children("*", "Button", true, false): inside = inside and b.get_global_rect().end.y - b.get_viewport_rect().size.y / 2 <= 356.0 and b.find_children("*", "Label", true, false).all(func(l): return l.get_global_rect().end.x <= b.get_global_rect().end.x - 6)
		ok("the menu fits, words inside the buttons (%s)" % lang, inside)
	await big("adventure"); ok("later the adventure opens the map at the next level", at("world_map.gd") and Game.page.pick == "kampung")
	print("UI CHECK: %d failures" % bad); Game.quit(mini(bad, 1))
