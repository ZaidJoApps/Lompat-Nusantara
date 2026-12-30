extends "res://tests/ui_check.gd"
## The promise of ADS_PLAN.md: only on a tap, one reward, limits, nothing paid twice, continue works everywhere.
class FakeAd extends Node:
	signal closed(earned: bool)
	var loaded := true
	var shown := 0
	func has_ad() -> bool: return loaded
	func show_ad() -> void: shown += 1
## Google's library as addons/AdmobPlugin offers it, answering when the test says so.
class FakeGoogle extends Node:
	signal initialization_completed(s)
	signal rewarded_ad_loaded(a, b)
	signal rewarded_ad_failed_to_load(a, b)
	signal rewarded_ad_showed_full_screen_content(a)
	signal rewarded_ad_user_earned_reward(a, b)
	signal rewarded_ad_dismissed_full_screen_content(a)
	signal rewarded_ad_failed_to_show_full_screen_content(a, b)
	var is_real := true
	var child_directed := -1
	var max_ad_content_rating := 3
	var personalization_state := 0
	var first_party_id_enabled := true
	var is_initialization_completed := false
	var calls: Array = []
	func initialize() -> void: calls.append("init")
	func load_rewarded_ad() -> void: calls.append("load")
	func show_rewarded_ad() -> void: calls.append("show")
	func remove_rewarded_ad() -> void: calls.append("remove")
	func n(what: String) -> int: return calls.count(what)
var ad: FakeAd
var got := 0
func named(n: String) -> Button:
	for b in Game.page.find_children(n, "Button", true, false): if b.is_visible_in_tree(): return b
	return null
func press(b: Button) -> void: tap(b.get_global_rect().get_center()); await wait(0.2)
func fresh_day() -> void: Save.data.ads = {"day": 0, "all": 0, "shop": 0}
func on_screen(what: String) -> void:
	var all := true
	for b in Game.page.find_children("*", "Button", true, false): if b.is_visible_in_tree(): all = all and get_viewport().get_visible_rect().encloses(b.get_global_rect()) and b.size.y > 0
	for p in Game.page.find_children("*", "PanelContainer", true, false): if p.is_visible_in_tree(): all = all and p.size.y <= 720.0
	ok(what, all)

func _ready() -> void:
	Game.host = self; Save.path = "user://ads_check.json"; DirAccess.remove_absolute(Save.path); Save.enabled = true; Save.load_game(); Save.data.settings.lang = "en"
	ok("pretend ads only in debug on a computer", Ads.pretend(true, false) and not Ads.pretend(true, true) and not Ads.pretend(false, false) and not Ads.pretend(false, true))
	ad = FakeAd.new(); Ads.use(ad)
	ok("no offers before the first level is finished", not Ads.can("continue") and not Ads.can("shop") and Ads.button("double", "x", Callable()) == null)
	preload("res://tests/bot.gd").all_done(); ok("offers after it", Ads.can("continue") and Ads.can("double") and Ads.can("shop"))
	ad.loaded = false; ok("no ad loaded: no button, no ad", Ads.button("shop", "x", Callable()) == null and not Ads.watch("shop", func(): got += 1) and ad.shown == 0); ad.loaded = true
	# one ad, one reward
	var after: Array = []; Ads.watch("double", func(): got += 1, func(e): after.append(e)); ok("the game stands still and is silent", get_tree().paused and AudioServer.is_bus_mute(0) and Ads.showing)
	ok("a second tap opens nothing", not Ads.watch("double", func(): got += 1) and ad.shown == 1)
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST); ok("the back button does not end the game behind it", Ads.showing)
	ad.closed.emit(false); ok("closed early: no reward, not counted", got == 0 and after == [false] and Ads.counts().all == 0 and not get_tree().paused and not AudioServer.is_bus_mute(0))
	ad.closed.emit(true); ok("a late answer pays nothing", got == 0)
	Ads.watch("double", func(): got += 1); ad.closed.emit(true); ad.closed.emit(true); ok("watched: paid once", got == 1 and Ads.counts().all == 1)
	# limits
	for i in 5: if Ads.watch("shop", func(): got += 1): ad.closed.emit(true)
	ok("shop: 3 a day", got == 4 and not Ads.can("shop") and Ads.can("double"))
	Save.load_game(); ok("still so after a restart", not Ads.can("shop") and Ads.counts().all == 4)
	for i in 20: if Ads.watch("double", func(): got += 1): ad.closed.emit(true)
	ok("12 a day in all", got == 12 and not Ads.can("continue"))
	Ads.counts(Ads.today() - 3); ok("clock set back: no new ads", Save.data.ads.all == 12); ok("next day: new ads", Ads.counts(Ads.today() + 1).all == 0)
	# the shop
	fresh_day(); preload("res://tests/bot.gd").all_done(); Goals.check(); Save.data.coins = 7; var earned_before: int = Save.data.stats.earned; Save.data.seen.append_array(Save.data.outfits); UnlockShow.due(true); var shown := ad.shown
	Game.show_shop(); await wait(); on_screen("shop: all on the screen"); ok("opening the shop starts no ad", ad.shown == shown)
	await press(named("Ad_shop")); ok("the button opens the ad", ad.shown == shown + 1); ad.closed.emit(false); await wait(0.1); ok("closed early: same purse, the offer stays", Save.data.coins == 7 and named("Ad_shop") != null)
	for i in 3: await press(named("Ad_shop")); ad.closed.emit(true); await wait(0.1)
	ok("3 x 40 coins, then the button is gone", Save.data.coins == 127 and named("Ad_shop") == null); ok("they do not count for the coin goal", Save.data.stats.earned == earned_before)
	fresh_day(); Game.page.page = "premium"; Game.page.build(); await wait(0.1); ok("no ad beside real-money buttons", named("Ad_shop") == null)
	# a level: continue
	Save.data.worlds.kampung.levels["1"] = {"done": true, "treasures": 0, "coins": 40, "paid": 40}
	Game.play("kampung", 1); await wait(); var l = Game.page; l.coins = 50; l.treasures = 1; l.checkpoint = l.at(27, 1); l.lives = 1; var purse: int = Save.data.coins; l.lost_life(); await wait(1.8)
	ok("lost: the new coins are paid", Save.data.coins == purse + 10 and l.over); on_screen("game over: all on the screen"); ok("the normal way is there and has the focus", named("Ad_continue") != null and find("TRY AGAIN") != null and find("TRY AGAIN").has_focus() and find("TRY AGAIN").size.x >= named("Ad_continue").size.x)
	await press(named("Ad_continue")); ad.closed.emit(true); await wait(0.5)
	ok("continue: 1 life, 3 hearts, at the flag, coins kept", not l.over and l.lives == 1 and l.player.hearts == 3 and l.player.mode == "play" and absf(l.player.position.x - l.checkpoint.x) < 80 and l.coins == 50 and l.treasures == 1 and find("TRY AGAIN") == null and not l.hud.ended)
	var e := InputEventAction.new(); e.action = "pause"; e.pressed = true; Input.parse_input_event(e); await wait(0.3); ok("pause works again", get_tree().paused); await click("RESUME")
	l.coins = 60; l.hearts_lost = 3; l.win(); await wait(2.4); ok("won after it: the coins of this run are not paid twice", Save.data.coins == purse + 10 + l.earned and l.earned == 30 - 10 + 10)
	on_screen("level done: all on the screen"); purse = Save.data.coins; var b := named("Ad_double"); ok("double coins is offered", b != null)
	await press(b); ad.closed.emit(true); await wait(1.0); ok("doubled once", Save.data.coins == purse + l.earned and named("Ad_double") == null)
	Game.play("kampung", 1); await wait(); l = Game.page; l.continued = true; l.lives = 1; l.lost_life(); await wait(1.8); ok("only one continue per run", l.over and named("Ad_continue") == null)
	Game.play("kampung", 1); await wait(); l = Game.page; l.coins = 3; l.win(); await wait(2.4); ok("no double for a few coins", named("Ad_double") == null)
	# a boss fight goes on
	Game.play("hutan", 3); await wait(); l = Game.page; l.start_boss(); l.boss.hp = 2; l.lives = 1; l.lost_life(); await wait(1.8); await press(named("Ad_continue")); ad.closed.emit(true); await wait(0.5)
	ok("the boss keeps his lost hits and waits", l.boss != null and l.boss.hp == 2 and l.boss.state == "sleep" and not l.over)
	# slides and mazes
	fresh_day()
	for id in ["teh", "pasir", "malam", "candi"]:
		var maze := MazeData.MAZES.has(id); Save.data.rides[id] = {"best": 1, "medal": 3, "treasures": 0, "paid": 0}
		if maze: Game.play_maze(id)
		else: Game.play_ride(id)
		await wait(); l = Game.page; l.coins = 40; l.treasures = 1; l.hearts = 1; purse = Save.data.coins
		if maze: l.safe = 0.0; l.caught(l.villains[0])
		elif id == "teh": l.safe = 0.0; l.hurt()
		else: var g: Array = l.track.gaps[0]; l.rider = RideRider.new(l.track, g[0] + 20.0); l.rider.fell = true; l.fall()
		await wait(1.8); on_screen(id + ": game over on the screen"); ok(id + ": lost, coins paid", l.over and Save.data.coins == purse + 40)
		await press(named("Ad_continue")); ad.closed.emit(true); await wait(0.5)
		ok(id + ": goes on with 1 heart, coins and treasure", not l.over and l.hearts == 1 and l.coins >= 40 and l.coins < 50 and l.treasures == 1 and l.continued)
		if id == "pasir": ok("behind the gap", l.rider.pos.x > l.track.gaps[0][1])
		l.score = 99999; l.coins = 40; l.treasures = 1; l.finish(); await wait(2.0); ok(id + ": no gold after a continue, nothing paid twice", l.medal == 2 and l.earned == 10 and Save.data.rides[id].medal == 3); on_screen(id + ": end on the screen")
	# the pretend ad with real clicks
	var p := preload("res://scripts/pretend_ad.gd").new(); p.seconds = 1.0; Ads.use(p); fresh_day(); Save.data.coins = 0; Game.show_shop(); await wait()
	await press(named("Ad_shop")); await press(find("X", Ads)); ok("pretend ad closed early: nothing", Save.data.coins == 0 and not Ads.showing)
	await press(named("Ad_shop")); await wait(1.3); await press(find("X", Ads)); ok("pretend ad watched: +40", Save.data.coins == 40 and not Ads.showing)
	await google_check()
	DirAccess.remove_absolute(Save.path); print("ADS CHECK: %d failures" % bad); Game.quit(mini(bad, 1))

func google_check() -> void:
	ok("Google's test ads only in test builds", Ads.google(true, true) and not Ads.google(false, true) and not Ads.google(true, false))
	var g := FakeGoogle.new(); var s = preload("res://scripts/google_ad.gd").new(g); var worlds: Dictionary = Save.data.worlds; Save.data.worlds = {}; Ads.use(s); fresh_day(); Save.data.coins = 0
	await wait(0.3); ok("child-safe: test ads, for children, rating G, nothing personal", not g.is_real and g.child_directed == 1 and g.max_ad_content_rating == 0 and g.personalization_state == 2 and not g.first_party_id_enabled)
	ok("no word to Google before the first finished level", g.calls.is_empty()); Save.data.worlds = worlds; await wait(0.2)
	ok("then it starts, once", g.calls == ["init"]); g.is_initialization_completed = true; g.initialization_completed.emit(null); ok("and loads one ad", g.n("load") == 1 and not Ads.can("shop"))
	g.rewarded_ad_failed_to_load.emit(null, null); await wait(0.2); ok("offline: no button, no hurry", not Ads.can("shop") and g.n("load") == 1); s.clock = 11.0; await wait(0.1); ok("tries again", g.n("load") == 2)
	Game.show_shop(); await wait(); ok("shop without an ad: no button", named("Ad_shop") == null); g.rewarded_ad_loaded.emit(null, null); await wait(0.1); ok("the ad arrives: the button too", named("Ad_shop") != null); on_screen("shop with it: all on the screen")
	await press(named("Ad_shop")); ok("the tap shows it", g.n("show") == 1 and Ads.showing); ok("nothing of the game can be seen beside it", s.sheet != null and s.sheet.layer > Game.layer and s.sheet.get_child(0).get_global_rect().encloses(get_viewport().get_visible_rect()) and s.sheet.get_child(0).color == Color.BLACK); g.rewarded_ad_showed_full_screen_content.emit(null); g.rewarded_ad_user_earned_reward.emit(null, null); s._process(20.0); ok("a long ad is not cut off", Ads.showing)
	g.rewarded_ad_dismissed_full_screen_content.emit(null); await wait(0.3); ok("and the black is gone after it", s.sheet == null); ok("watched: +40, the next one loads", Save.data.coins == 40 and not Ads.showing and g.n("load") == 3 and named("Ad_shop") == null)
	g.rewarded_ad_loaded.emit(null, null); await wait(0.1); await press(named("Ad_shop")); g.rewarded_ad_showed_full_screen_content.emit(null); g.rewarded_ad_dismissed_full_screen_content.emit(null); await wait(0.2); ok("closed early: nothing", Save.data.coins == 40 and not Ads.showing and not get_tree().paused)
	ok("the button waits for the next ad", named("Ad_shop") == null); g.rewarded_ad_loaded.emit(null, null); await wait(0.1); ok("and comes back", named("Ad_shop") != null)
	await press(named("Ad_shop")); g.rewarded_ad_failed_to_show_full_screen_content.emit(null, null); await wait(0.2); ok("cannot be shown: the game goes on, nothing paid", s.sheet == null and Save.data.coins == 40 and not Ads.showing)
	g.rewarded_ad_loaded.emit(null, null); await wait(0.1); await press(named("Ad_shop")); s._process(9.0); ok("no answer at all: the game goes on", s.sheet == null and not Ads.showing and not get_tree().paused); g.rewarded_ad_user_earned_reward.emit(null, null); g.rewarded_ad_dismissed_full_screen_content.emit(null); ok("a late answer pays nothing", Save.data.coins == 40)
	await wait(0.2); g.rewarded_ad_loaded.emit(null, null); var loads := g.n("load"); s.clock = 3400.0; ok("an old ad is not offered", not Ads.can("shop")); await wait(0.1); ok("but replaced", g.n("load") == loads + 1)
	var bad_numbers := 0; var dirs := ["res://scripts", "res://addons/AdmobPlugin", "res://addons/family_ads"]
	for d in dirs: for f in DirAccess.get_files_at(d): if f.get_extension() in ["gd", "cfg"]: for part in FileAccess.get_file_as_string(d + "/" + f).split("ca-app-pub-").slice(1): if not part.begins_with("3940256099942544"): bad_numbers += 1
	ok("no real ad number anywhere", bad_numbers == 0)
