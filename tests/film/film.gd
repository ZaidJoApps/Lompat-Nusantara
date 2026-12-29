extends Node
## Films real play for the advertising videos: the test player presses real keys, the game runs as always.
## Godot --path . --resolution 1920x1080 --write-movie builds/film/x.avi --fixed-fps 60 res://tests/film/film.tscn -- --no-save --what=kampung1 [--from=<tile>] [--secs=30]
## Beside the film a list: per frame the place of Bimo on the screen (for tall videos), and what happened when.
var what := ""
var from := 0.0
var secs := 200.0
var frames := 0
var at: Array = []
var events: Array = []
var old := {}
var player: Node
var ending := 0
func _ready() -> void:
	process_priority = 1000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--what="): what = a.substr(7)
		if a.begins_with("--from="): from = float(a.substr(7))
		if a.begins_with("--secs="): secs = float(a.substr(7))
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 1.0; Sfx.apply()
	var bot := preload("res://tests/bot.gd"); bot.all_done(); Save.data.waiting.clear(); Save.data.outfits = ["merah"]; Save.data.wear = "merah"; Save.data.skin = ""; Save.data.hat = ""
	Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id)
	get_window().borderless = true; get_window().size = Vector2i(1920, 1080); Game.host = self
	player = load("res://tests/film/play_%s.gd" % (what.get_slice("_", 0) if what.get_slice("_", 0) in ["ride", "maze", "duel"] else "level")).new(); player.film = self; player.what = what; player.from = from; add_child(player)
func note(s: String) -> void: events.append([frames, s])
func change(key: String, v, name_: String) -> void:
	if old.has(key) and old[key] != v: note(name_ + " " + str(v))
	old[key] = v
func _process(_d: float) -> void:
	frames += 1; var p = Game.page; var spot := Vector2(640, 360)
	if is_instance_valid(p) and not p is Splash:
		var k := get_viewport().get_canvas_transform()
		if "rider" in p and p.rider != null: spot = k * p.rider.pos; change("ground", p.rider.ground, "ground"); change("score", p.score, "score")
		elif "villains" in p and p.player != null: spot = k * p.bimo; change("tucked", p.tucked, "hidden"); change("ammo", p.ammo, "balls"); change("alarms", p.alarms, "alarms"); change("found", p.found(), "pieces")
		elif "player" in p and p.player != null and p.player.is_inside_tree():
			spot = k * p.player.position; change("floor", p.player.is_on_floor(), "floor"); change("power", p.player.power, "power"); change("hearts", p.player.hearts, "hearts")
			if p.boss != null: change("boss", p.boss.state, "boss"); change("hp", p.boss.hp, "hp")
			change("stomps", Save.data.stats.get("stomps", 0), "stomps")
		if "hearts" in p: change("h2", p.hearts, "hearts")
		if "coins" in p: change("coins", p.coins, "coins")
	at.append([snappedf(spot.x, 0.1), snappedf(spot.y, 0.1)])
	if ending > 0:
		ending -= 1
		if ending == 0: finish()
	elif frames > secs * 60: finish()
func stop_soon(n := 90) -> void: if ending == 0: ending = n
func finish() -> void:
	set_process(false); var f := FileAccess.open("res://builds/film/%s.json" % what, FileAccess.WRITE); f.store_string(JSON.stringify({"at": at, "events": events})); f.close()
	print("FILM %s: %d frames" % [what, frames]); Game.quit()
