extends Node
## The mazes: every floor has at least two ways, places are free, hiding works, villains see / lose / climb / get dizzy, and
## bots with real keys bring the map to the gate. Godot --headless --fixed-fps 60 --path . res://tests/maze_check.tscn -- --no-save
var bad := 0
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)
func _ready() -> void:
	Save.enabled = false; Game.host = self
	for id in MazeData.MAZES:
		places(id); await rules(id)
		for skill in [1, 2]: await bot(id, skill)
	print("MAZE CHECK: ", bad, " failures"); Game.quit(bad)
func places(id: String) -> void:
	var info: Dictionary = MazeData.MAZES[id]; var m := MazeMap.new(info); var start := m.at(info.start)
	for l in m.ladders:
		var a: Dictionary = m.segs[m.seg_at(Vector2(l.x, l.low))]; var b: Dictionary = m.segs[m.seg_at(Vector2(l.x, l.high))]
		ok("ladder at %d goes from floor to floor (%d high)" % [l.x, l.low - l.high], a.y == l.low and b.y == l.high and l.low - l.high > 200 and l.x > a.a + 25 and l.x < a.b - 25 and l.x > b.a + 25 and l.x < b.b - 25)
	for i in m.segs.size():
		var s: Dictionary = m.segs[i]; if s.y == MazeMap.BASE: continue
		var ways: int = m.on[i].size(); for q in m.segs: if q != s and absf(q.y - s.y) < 130.0 and (absf(q.a - s.b) < 200.0 or absf(s.a - q.b) < 200.0): ways += 1       # a gap to jump over
		ok("floor %d..%d at height %d: %d ways" % [s.a, s.b, MazeMap.BASE - s.y, ways], ways >= 2 and not m.way(start, Vector2((s.a + s.b) / 2, s.y)).is_empty())
	var things: Array = []                                             # [place, half width, name]
	for l in m.ladders: things.append([Vector2(l.x, l.low), 26, "ladder"]); things.append([Vector2(l.x, l.high), 26, "ladder"])
	var add := func(list: String, first: int, half: float): for c in info[list]: var q: Array = c.slice(first); things.append([m.at(q), half, c[0] if first == 1 else list]); ok("%s %s has such a floor" % [list, c], m.at(q) != m.at([q[0], q[1] - 1]) or q[1] == 0)
	add.call("crates", 0, 34); add.call("hides", 1, 48); add.call("gongs", 0, 45); add.call("people", 1, 40); add.call("goods", 1, 50); add.call("stalls", 1, 80); add.call("tubes", 0, 15); add.call("pieces", 0, 15)
	for a in things.size(): for b in a: var p: Array = things[a]; var q: Array = things[b]; if p[0].y == q[0].y and absf(p[0].x - q[0].x) < p[1] + q[1]: ok("%s and %s stand apart at %d, height %d" % [p[2], q[2], p[0].x, MazeMap.BASE - p[0].y], false)
	for t in things: var s: Dictionary = m.segs[m.seg_at(t[0])]; if s.y != t[0].y or t[0].x < s.a + 20 or t[0].x > s.b - 20: ok("%s at %s stands on a floor" % [t[2], t[0]], false)
	for v in info.villains: ok("%s starts far away, his round is on floors" % v[0], m.at(v[1][0]).distance_to(start) > 900.0 and v[1].all(func(p): var g := m.at(p); return m.ground(g) == g and (p[1] == 0 or g != m.at([p[0], p[1] - 1]))))
func open(id: String) -> Node:
	while Game.busy: await get_tree().process_frame
	var before: Node = Game.page; Game.play_maze(id)
	while Game.busy or is_same(before, Game.page) or not is_instance_valid(Game.page): await get_tree().process_frame
	return Game.page
func steps(n: int) -> void: for i in n: await get_tree().physics_frame
func tap(a: String, n := 2) -> void: Input.action_press(a); await steps(n); Input.action_release(a); await steps(1)

func rules(id: String) -> void:
	var m = await open(id); var v = m.villains[0]; var p = m.player; var A := func(x: float, f: int) -> Vector2: return m.map.at([x, f])
	ok("the camera shows Bimo", m.cam.is_inside_tree() and m.cam.is_current())
	for q in m.villains: if q != v: q.queue_free()
	m.villains = [v]
	var set_up := func(bx: float, bf: int, vx: float, vf: int, dir: float):
		v.become("calm"); v.notice = 0.0; v.position = A.call(vx, vf); v.route = [v.position, v.position]; v.goal_at = 0; v.path = []; v.time = -99.0; v.face = dir; v.ladder = -1; v.sees = false
		m.hearts = 3; m.down = 0.0; m.safe = 0.0; m.tucked = false; m.hide_known = false; p.visible = true; p.ladder = -1; p.set_mode("play"); p.place(A.call(bx, bf)); await steps(2)
	await set_up.call(540, 0, 3000, 0, 1.0); await tap("jump", 20); ok("he jumps", p.position.y < A.call(540, 0).y - 100); await steps(60)
	p.place(A.call(335, 0)); await tap("go_up", 100); await steps(5); ok("he climbs the ladder to the first floor", absf(p.position.y - A.call(335, 1).y) < 3.0 and p.ladder < 0)
	await tap("go_down", 30); ok("and down again", p.position.y > A.call(335, 1).y + 60); await tap("go_down", 80)
	p.place(A.call(570, 1)); await steps(3); await tap("go_down"); await steps(50); ok("he drops through the thin floor", absf(p.position.y - A.call(570, 0).y) < 3.0)
	p.place(A.call(1050, 0)); await steps(3); await tap("jump", 40); await steps(40); ok("he jumps onto the satay cart", p.position.y < A.call(1050, 0).y - 150 and p.is_on_floor())
	await tap("jump", 40); await steps(40); ok("and from there to the next floor", absf(p.position.y - A.call(1050, 1).y) < 3.0)
	p.place(A.call(1190, 1)); Input.action_press("right"); await steps(12); await tap("jump", 40); await steps(20); Input.action_release("right"); ok("he jumps over the alley", p.position.x > 1409 and absf(p.position.y - A.call(1450, 1).y) < 70.0); await steps(30)
	p.place(A.call(3230, 1)); Input.action_press("right"); await steps(80); Input.action_release("right"); ok("he walks over the bamboo bridge", p.position.x > 3580 and absf(p.position.y - A.call(3610, 1).y) < 3.0); await steps(20)
	p.place(A.call(2060, 2)); Input.action_press("right"); await steps(140); Input.action_release("right"); ok("and over the rope bridge", p.position.x > 2690 and absf(p.position.y - A.call(2720, 2).y) < 3.0); await steps(20)
	await set_up.call(2300, 0, 2620, 0, 1.0); await steps(20); ok("behind his back Bimo is not seen", v.state == "calm")
	await set_up.call(560, 1, 700, 0, -1.0); await steps(30); ok("nobody sees through a floor", v.state == "calm")
	await set_up.call(2320, 0, 2620, 0, -1.0); await steps(12); ok("first he only wonders", v.state == "look" and v.notice > 0.0)
	await steps(50); ok("then he runs after Bimo", v.state == "alarm")
	for i in 200: if m.hearts == 3: await steps(1)
	ok("and catches him if he stands still", m.hearts == 2 and v.state == "laugh"); await steps(100); ok("Bimo starts again at the entrance, safe for a moment", bimo_home(m) and m.safe > 0.0)
	await set_up.call(2280, 0, 2560, 0, -1.0); v.become("alarm"); v.last = p.position; await tap("go_up", 100); await steps(140); ok("he follows up the ladder", v.position.y < A.call(2280, 0).y - 100 or m.hearts < 3); await steps(100)
	await set_up.call(640, 0, 1000, 0, 1.0); m.villains = []; await tap("go_down"); ok("Bimo hides", m.tucked and not m.hide_known); m.villains = [v]; v.position = A.call(740, 0); v.face = -1.0; await steps(60); ok("a villain beside him sees nothing", m.hearts == 3 and v.state == "calm")
	await tap("hide"); ok("and comes out again", not m.tucked)
	await set_up.call(640, 0, 860, 0, -1.0); v.become("alarm"); await steps(4); await tap("hide"); await steps(160); ok("hiding while he looks does not help", m.hearts == 2); await steps(100)
	await set_up.call(2540, 0, 2860, 0, -1.0); p.facing = 1.0; var n: int = m.ammo; await tap("special"); await steps(40); ok("a paper ball makes him dizzy", v.state == "dizzy" and m.ammo == n - 1)
	p.place(A.call(130, 0)); await steps(170); ok("only for three seconds", v.state != "dizzy")
	await set_up.call(2400, 0, 2400, 0, 1.0); p.place(A.call(2400, 0) - Vector2(0, 190)); await steps(16); ok("a jump on his head works too", v.state == "dizzy" and p.velocity.y < 0.0 and m.hearts == 3)
	await set_up.call(130, 0, 2700, 0, 1.0); m.noise(A.call(2400, 0), 430.0); ok("a noise makes him look", v.state == "search"); await steps(60); ok("and he goes there", v.position.x < 2650)
	await set_up.call(2340, 0, 3050, 0, 1.0); p.facing = 1.0; await tap("special"); await steps(20); ok("a gong calls from far away", v.state == "search")
	await set_up.call(6235, 0, 3000, 0, -1.0); await steps(5); ok("the gate stays shut without the map", not m.over)
	await set_up.call(1590, 3, 3000, 0, 1.0); await steps(20); ok("the map piece on the scaffolding can be taken", m.found() == 1)
func bimo_home(m) -> bool: return m.bimo.distance_to(m.map.at(m.info.start)) < 5.0

## 1 = hides and shoots, 2 = never looks out for villains
func bot(id: String, skill: int) -> void:
	seed(5); var m = await open(id); var p = m.player; var log := ""; var old := 3; var t := 0.0; var hid := 0.0; var hides := 0; var shots := 0; var jump := 0; var wait := 0.0; var lost := Vector2.ZERO; var calm := 0.0
	while not m.over and t < 240.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0; calm -= 1.0 / 60.0; var here: Vector2 = m.bimo; var keys := {}; jump -= 1
		if m.hearts < old: log += " %.0fs (%d, %d high)" % [m.time, lost.x, MazeMap.BASE - lost.y]
		old = m.hearts; if m.down <= 0.0: lost = here
		var near = null
		for v in m.villains: if v.state != "dizzy" and absf(v.position.y - here.y) < 120.0 and absf(v.position.x - here.x) < 620.0 and (near == null or absf(v.position.x - here.x) < absf(near.position.x - here.x)): near = v
		if m.tucked:
			hid += 1.0 / 60.0; if (hid > 0.8 and (near == null or signf(near.position.x - here.x) == near.face and absf(near.position.x - here.x) > 190.0)) or hid > 15.0: keys["hide"] = true; calm = 2.5
			press(keys); continue
		hid = 0.0
		if skill < 2 and near != null and p.ladder < 0 and p.is_on_floor():
			var d: float = absf(near.position.x - here.x); var facing_me: bool = signf(here.x - near.position.x) == near.face
			if facing_me and calm <= 0.0 and not m.villains.any(func(v): return v.sees):
				var h = null
				for q in m.hides: if absf(q.pos.y - here.y) < 8.0 and absf(q.pos.x - here.x) < 260.0 and absf(q.pos.x - near.position.x) > 200.0 and (h == null or absf(q.pos.x - here.x) < absf(h.pos.x - here.x)): h = q
				if h != null:
					if absf(h.pos.x - here.x) < 30.0: keys["hide"] = true; hides += 1
					else: keys["right" if h.pos.x > here.x else "left"] = true
					press(keys); continue
			if d < 420.0 and m.ammo > 0 and m.pose <= 0.0 and (near.sees or near.state == "alarm" or d < 300.0):
				if signf(near.position.x - here.x) == p.facing: keys["special"] = true; shots += 1
				else: keys["right" if near.position.x > here.x else "left"] = true
				press(keys); continue
		var goal: Vector2 = m.gate_at; var best := INF
		for i in m.items:
			if i.kind == "map" and i.node.visible and here.distance_to(i.pos) < best: best = here.distance_to(i.pos); goal = i.pos + Vector2(0, 34)
		var way: Array = m.map.way(here, goal, p.ladder)
		while way.size() > 0 and way[0].distance_to(here) < 7.0: way.pop_front()
		if not way.is_empty():
			var to: Vector2 = way[0]; var up: bool = absf(to.y - here.y) > 8.0 and p.is_on_floor() or p.ladder >= 0
			if up and (p.ladder >= 0 or absf(to.x - here.x) < 9.0): keys["go_up" if to.y < here.y else "go_down"] = true
			elif absf(to.x - here.x) > 5.0: keys["right" if to.x > here.x else "left"] = true
			for c in m.map.crates: if absf(c.end.y - here.y) < 8.0 and signf(to.x - here.x) == signf(c.get_center().x - here.x) and absf(c.get_center().x - here.x) < 105.0 and p.ladder < 0: jump = 16
		if goal.y < here.y - 60.0 and goal.y > here.y - 220.0 and absf(goal.x - here.x) < 30.0 and p.ladder < 0 and p.is_on_floor(): jump = 24
		if skill < 2 and near != null and p.ladder >= 0 and near.state != "alarm" and absf(near.position.x - here.x) < 380.0 and signf(here.x - near.position.x) == near.face and m.map.ladders[p.ladder].high + 130.0 < here.y and wait < 6.0: wait += 1.0 / 60.0; keys = {}     # lets him pass above
		else: wait = maxf(0.0, wait - 0.005)
		if jump > 0: keys["jump"] = true
		press(keys)
	press({})
	print("BOT %d: %s after %.0f s, pieces %d, hearts %d, alarms %d, coins %d, balls %d, score %d, medal %d, hides %d, shots %d, caught at%s, last (%.0f, %.0f high)" % [skill, "escaped" if m.won else "out", m.time, m.found(), m.hearts, m.alarms, m.coins, m.ammo, m.score, m.medal, hides, shots, log, m.bimo.x, MazeMap.BASE - m.bimo.y])
	if skill < 2: ok("bot %d escapes" % skill, m.won)
	await steps(120); ok("the end board is shown", m.shown)
func press(keys: Dictionary) -> void:
	for a in ["left", "right", "go_up", "go_down", "jump", "hide", "special"]:
		if keys.has(a) and not Input.is_action_pressed(a): Input.action_press(a)
		elif not keys.has(a) and Input.is_action_pressed(a): Input.action_release(a)
