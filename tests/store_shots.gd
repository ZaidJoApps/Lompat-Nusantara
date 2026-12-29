extends Node
## Moments for the Google Play page: Godot --path . --resolution 1920x1080 res://tests/store_shots.tscn -- --no-save --out=<folder> --only=a,b
var out := ""
var only: PackedStringArray = []
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
		if a.begins_with("--lang="): Save.data.settings.lang = a.substr(7)
	get_window().borderless = true; get_window().size = Vector2i(1920, 1080); get_window().position = Vector2i.ZERO      # the full 16:9, without the desktop bar
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply()
	preload("res://tests/bot.gd").all_done(); Save.data.waiting.clear(); Save.data.outfits = ["merah"]; Save.data.wear = "merah"; Save.data.skin = ""; Save.data.hat = ""; Save.data.coins = 160
	Save.data.seen = Save.data.outfits + Worlds.WORLDS.map(func(w): return w.id)
	Game.host = self
	for s in [["village", "kampung", 1, 22, 0], ["village2", "kampung", 3, 12, 0], ["village3", "kampung", 1, 54, 0], ["market", "pasar", 1, 33, 0], ["market2", "pasar", 2, 40, 1], ["jungle", "hutan", 3, 40, 3], ["jungle2", "hutan", 1, 30, 0], ["jungle3", "hutan", 2, 50, 0], ["beach", "pulau", 1, 18, 0], ["beach2", "pulau", 2, 24, 2], ["reef", "pulau", 3, 44, 4], ["volcano", "gunung", 2, 30, 2], ["volcano2", "gunung", 1, 30, 1]]:
		if not s[0] in only: continue
		Game.play(s[1], s[2]); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(s[3], s[4]) - Vector2(0, 3)); await wait(0.7); l.player.safe = 0.0
		if s[0] == "volcano": for g in l.geysers: g.t = 3.4
		Input.action_press("right")
		for i in 6:
			if i % 3 == 0: Input.action_press("jump")
			await snap("%s_%d" % [s[0], i], 0.24)
			if i % 3 == 2: Input.action_release("jump")
		Input.action_release("right"); Input.action_release("jump")
	if "boss" in only:
		Game.play("hutan", 3); await wait(0.6)
		var l = Game.page; l.player.place(l.at(149, 1) - Vector2(0, 3)); l.player.safe = 99.0; await wait(1.9); l.player.safe = 0.0
		for i in 9:
			if i % 3 == 0: Input.action_press("jump")
			await snap("boss_%d" % i, 0.35); l.player.safe = 0.0; l.player.hearts = 3
			if i % 3 == 1: Input.action_release("jump")
	if "ride" in only:
		Game.play_ride("teh"); await wait(0.6); var l = Game.page
		for k in ["first_jump", "bigramp", "roller", "geese"]:
			var x := 0.0
			for n in l.info.pieces:
				if n == k: break
				for q in RideData.PIECES[n].k: x += q[0]
			l.rider = RideRider.new(l.track, x + {"bigramp": 420}.get(k, 250)); l.rider.vel = Vector2(620, 0); l.prev = l.rider.pos; l.safe = 0.0; l.hearts = 3; l.first = 0; l.cam_at.y = l.rider.pos.y
			await wait(0.5); Input.action_press("jump")
			for i in 5: await snap("ride_%s_%d" % [k, i], 0.2)
			Input.action_release("jump")
	if "maze" in only:
		Game.play_maze("malam"); await wait(0.9); var m = Game.page; m.safe = 99.0
		var put := func(x: float, f: int, dir: float): m.player.place(m.map.at([x, f])); m.player.facing = dir; m.cam.position = m.look_at_point(); m.down = 0.0
		var foe := func(i: int, x: float, f: int, dir: float): var v = m.villains[i]; v.position = m.map.at([x, f]); v.face = dir; v.path = []; v.ladder = -1; v.time = 0.0; v.reset_physics_interpolation()
		put.call(3560, 1, 1.0); foe.call(4, 3960, 1, -1.0); await snap("maze_a", 0.4)
		put.call(2700, 1, 1.0); foe.call(3, 3010, 1, 1.0); await snap("maze_b", 0.4)
		put.call(5480, 3, 1.0); foe.call(6, 5800, 3, -1.0); Input.action_press("special"); await wait(0.1); Input.action_release("special"); await snap("maze_c", 0.05)
		put.call(1700, 2, 1.0); Input.action_press("right"); await snap("maze_d", 0.35); Input.action_press("jump"); await snap("maze_e", 0.3); Input.action_release("jump"); Input.action_release("right")
	if "shoot" in only:                                                    # the bamboo popper: the ball flies, then the villain is dizzy
		Game.play_maze("malam"); await wait(0.9); var m = Game.page; m.safe = 99.0; var n := 0
		for q in [[3560, 1, 4, 3880], [5480, 3, 6, 5780], [2640, 1, 3, 2960], [1660, 2, 2, 1980]]:
			m.player.place(m.map.at([q[0], q[1]])); m.player.facing = 1.0; m.cam.position = m.look_at_point(); m.down = 0.0; m.ammo = 5; m.hint_time = 0.0
			var v = m.villains[q[2]]; v.position = m.map.at([q[3], q[1]]); v.face = -1.0; v.path = []; v.ladder = -1; v.time = 0.0; v.reset_physics_interpolation(); await wait(0.25)
			Input.action_press("special"); await wait(0.05); Input.action_release("special"); m.hint_time = 0.0
			for i in 7: await snap("shoot%d_%d" % [n, i], 0.05)
			n += 1
	for s in [["sambal1", "kampung", 1, 114.6, 0], ["sambal2", "pasar", 1, 119.8, 1], ["sambal3", "hutan", 2, 50, 0], ["spring1", "kampung", 1, 61.8, 0]]:
		if not s[0] in only: continue
		Game.play(s[1], s[2]); await wait(0.6)
		var l = Game.page; l.player.safe = 99.0; l.player.place(l.at(s[3], s[4]) - Vector2(0, 3)); await wait(0.7); l.player.safe = 0.0
		if not s[0] in ["sambal1", "spring1"]: l.player.give_power("sambal")
		Input.action_press("right")
		for i in 14:
			if i in [4, 9]: Input.action_press("jump")
			await snap("%s_%02d" % [s[0], i], 0.09)
			if i in [7, 12]: Input.action_release("jump")
		Input.action_release("right"); Input.action_release("jump")
	if "temple" in only:
		Game.play_maze("candi"); await wait(0.9); var m = Game.page; m.safe = 99.0; m.hint_time = 0.0; await snap("temple_a", 0.3)
		m.player.place(m.map.at([1200, 3])); m.down = 0.0; await snap("temple_b", 0.4)
	if "map" in only: Game.show_map("kampung"); await snap("map_a")
	Game.quit()
func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout
func snap(n: String, after := 0.8) -> void:
	await wait(after); await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image(); m.convert(Image.FORMAT_RGB8); m.save_png(out + "/" + n + ".png")
