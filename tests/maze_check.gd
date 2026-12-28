extends Node
## The mazes: everything can be reached on two ways, hiding places work, villains see / lose / get dizzy, and a bot with
## real keys brings the map to the gate. Godot --headless --fixed-fps 60 --path . res://tests/maze_check.tscn -- --no-save
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func _ready() -> void:
	Save.enabled = false; Game.host = self
	for id in MazeData.MAZES:
		var info: Dictionary = MazeData.MAZES[id]; var g := MazeGrid.new(info); var floor_tiles: Array = []; var narrow := 0
		for x in g.size.x: for y in g.size.y: if not g.solid(Vector2i(x, y)): floor_tiles.append(Vector2i(x, y))
		for t in floor_tiles: if [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].filter(func(d): return not g.solid(t + d)).size() < 2: narrow += 1
		ok("no dead ends", narrow == 0); ok("every floor tile can be reached (%d)" % floor_tiles.size(), floor_tiles.all(func(t): return not g.way(info.start, t).is_empty()))
		for goal in info.pieces + [info.gate]:                          # close any tile of the way: another way is left
			var two := true
			for t in g.way(info.start, goal): if t != info.start and t != goal: g.star.set_point_solid(t, true); two = two and not g.star.get_id_path(info.start, goal).is_empty(); g.star.set_point_solid(t, false)
			ok("two ways to %s" % goal, two)
		for h in info.hides: ok("hiding place %s is part of a platform with floor beside it" % h, g.solid(h) and g.free_beside(h, MazeGrid.mid(h)).x >= 0)
		for t in info.gongs: ok("gong %s can be hit" % t, g.solid(t) and g.free_beside(t, MazeGrid.mid(t)).x >= 0)
		for t in info.puddles + info.tubes + info.pieces: ok("%s lies on the floor" % t, not g.solid(t))
		for v in info.villains: ok("%s starts far away and his round is free" % v.kind, Vector2(v.route[0] - info.start).length() >= 8.0 and v.route.all(func(t): return not g.solid(t) and t != info.gate and Vector2(t - info.start).length() > 6.0))
		await rules(id)
		for skill in 3: await bot(id, skill)
	print("MAZE CHECK: ", bad, " failures"); Game.quit(bad)
func open(id: String) -> Node:
	while Game.busy: await get_tree().process_frame
	var before: Node = Game.page; Game.play_maze(id)
	while Game.busy or is_same(before, Game.page) or not is_instance_valid(Game.page): await get_tree().process_frame
	return Game.page
func steps(n: int) -> void: for i in n: await get_tree().physics_frame
func tap(a: String) -> void: Input.action_press(a); await steps(2); Input.action_release(a); await steps(1)

func rules(id: String) -> void:
	var m = await open(id); var v = m.villains[0]
	ok("the camera shows Bimo", m.cam.is_inside_tree() and m.cam.is_current())
	for q in m.villains: if q != v: q.position = MazeGrid.mid(Vector2i(23, 1)); q.set_script(null)
	m.villains = [v]; m.safe = 0.0
	var set_up := func(state := "calm"): v.become("calm"); v.notice = 0.0; v.position = MazeGrid.mid(Vector2i(12, 4)); v.path = []; v.face = 0.0; m.hearts = 3; m.down = 0.0; m.safe = 0.0; m.tucked = false; m.hide_known = false; m.over = false; v.become(state)
	set_up.call(); m.bimo = MazeGrid.mid(Vector2i(10, 4)); await steps(20); ok("behind his back Bimo is not seen", v.state == "calm")
	set_up.call(); v.route = [Vector2i(12, 4), Vector2i(12, 4)]; v.goal = Vector2i(12, 4); m.bimo = MazeGrid.mid(Vector2i(13, 5)); v.face = PI; await steps(3); ok("not from the side either", not v.sees)
	set_up.call(); v.face = PI; m.bimo = MazeGrid.mid(Vector2i(9, 4)); await steps(12); ok("first he only wonders", v.state == "look" and v.notice > 0.0)
	await steps(50); ok("then he runs after Bimo", v.state == "alarm")
	for i in 200: if m.hearts == 3: await steps(1)
	ok("and catches him if he stands still", m.hearts == 2 and v.state == "laugh"); await steps(100); ok("Bimo starts again at the entrance, safe for a moment", MazeGrid.tile(m.bimo) == m.info.start and m.safe > 0.0 and v.state == "calm")
	set_up.call(); m.bimo = MazeGrid.mid(Vector2i(4, 4)); await tap("hide"); ok("Bimo hides", m.tucked and not m.hide_known); v.position = MazeGrid.mid(Vector2i(5, 4)); v.face = PI; await steps(60); ok("a villain beside him sees nothing", m.hearts == 3 and v.state == "calm")
	await tap("hide"); ok("and comes out again", not m.tucked)
	set_up.call(); m.bimo = MazeGrid.mid(Vector2i(9, 4)); v.position = MazeGrid.mid(Vector2i(13, 4)); v.face = PI; v.become("alarm"); await steps(4); await tap("hide"); await steps(200); ok("hiding while he looks does not help", m.hearts == 2)
	await steps(100); set_up.call(); m.bimo = MazeGrid.mid(Vector2i(9, 4)); m.look = Vector2.RIGHT; v.position = MazeGrid.mid(Vector2i(12, 4)); v.face = PI; var n: int = m.ammo; await tap("special"); await steps(40); ok("a paper ball makes him dizzy", v.state == "dizzy" and m.ammo == n - 1)
	m.bimo = MazeGrid.mid(Vector2i(1, 15)); await steps(170); ok("only for three seconds", v.state != "dizzy")
	set_up.call(); v.position = MazeGrid.mid(Vector2i(11, 7)); m.noise(MazeGrid.mid(Vector2i(8, 7)), 5.0); ok("a noise makes him look", v.state == "search"); await steps(60); ok("and he goes there", v.position.x < 11 * MazeGrid.T)
	set_up.call(); m.bimo = MazeGrid.mid(m.info.gate); await steps(5); ok("the gate stays shut without the map", not m.over)

## 0 = careful, 1 = hurries, 2 = never looks out for villains
func bot(id: String, skill: int) -> void:
	seed(5); var m = await open(id); var g: MazeGrid = m.grid; var way: Array = []; var plan := 0.0; var log := ""; var old := 3; var t := 0.0; var hid := 0.0; var hides := 0; var shots := 0
	while not m.over and t < 420.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0; plan -= 1.0 / 60.0; var here := MazeGrid.tile(m.bimo); var go := Vector2.ZERO
		if m.hearts < old: log += " %.0fs %s" % [m.time, here]
		old = m.hearts
		for a in ["hide", "special"]: Input.action_release(a)
		if m.tucked:
			hid += 1.0 / 60.0
			if hid > 1.0 and not m.villains.any(func(v): return v.position.distance_to(m.bimo) < 460.0 and v.state != "dizzy") or hid > 14.0: Input.action_press("hide"); hid = 0.0
			continue
		var danger = null
		for v in m.villains: if v.state != "dizzy" and v.position.distance_to(m.bimo) < (430.0 if skill == 0 else 300.0) and (danger == null or v.position.distance_to(m.bimo) < danger.position.distance_to(m.bimo)): danger = v
		if skill < 2 and danger != null:
			if m.can_hide() and not m.villains.any(func(v): return v.sees) and danger.position.distance_to(m.bimo) < 400.0 and hid == 0.0: Input.action_press("hide"); hid = 0.01; hides += 1; continue
			if (danger.state in ["alarm", "look"]) and m.ammo > 0 and g.clear(m.bimo, danger.position) and danger.position.distance_to(m.bimo) < 380.0 and m.pose <= 0.0: m.look = (danger.position - m.bimo).normalized(); Input.action_press("special"); shots += 1
		if m.villains.all(func(v): return v.position.distance_to(m.bimo) > 480.0): hid = 0.0
		if plan <= 0.0:
			plan = 0.25; var goals: Array = m.items.filter(func(i): return i.kind == "map" and i.node.visible).map(func(i): return i.tile); if goals.is_empty(): goals = [m.info.gate]
			for x in g.size.x: for y in g.size.y:
				var q := MazeGrid.mid(Vector2i(x, y)); var w := 1.0
				if skill < 2: for v in m.villains: if v.state != "dizzy": var d: float = v.position.distance_to(q) / MazeGrid.T; w += maxf(0.0, 6.5 - d) * (3.0 if skill == 0 else 1.2) + (12.0 if d < 5.2 and absf(angle_difference(v.face, (q - v.position).angle())) < 0.8 else 0.0)
				g.star.set_point_weight_scale(Vector2i(x, y), w)
			way = []; var best := INF
			for goal in goals: var p := g.way(here, goal); var c: float = p.reduce(func(s, q): return s + g.star.get_point_weight_scale(q), 0.0); if c < best: best = c; way = p
			for x in g.size.x: for y in g.size.y: g.star.set_point_weight_scale(Vector2i(x, y), 1.0)
			if way.size() > 1: way.pop_front()
		if not way.is_empty():
			go = MazeGrid.mid(way[0]) - m.bimo
			if go.length() < 14.0 and way.size() > 1: way.pop_front(); go = MazeGrid.mid(way[0]) - m.bimo
		for a in [["left", go.x < -8], ["right", go.x > 8], ["go_up", go.y < -8], ["go_down", go.y > 8]]:
			if a[1]: Input.action_press(a[0])
			else: Input.action_release(a[0])
	for a in ["left", "right", "go_up", "go_down", "hide", "special"]: Input.action_release(a)
	print("BOT %d: %s after %.0f s, pieces %d, hearts %d, alarms %d, coins %d, balls %d, score %d, medal %d, hides %d, shots %d, caught at%s" % [skill, "escaped" if m.won else "out", m.time, m.found(), m.hearts, m.alarms, m.coins, m.ammo, m.score, m.medal, hides, shots, log])
	if skill < 2: ok("bot %d escapes" % skill, m.won)
	await steps(120); ok("the end board is shown", m.shown)
