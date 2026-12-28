extends Node
## An automatic player that finishes a level with real key presses and real physics (no cheats, no teleporting).
## Godot --headless --fixed-fps 60 --path . res://tests/bot.tscn -- --no-save --world=kampung
var level: Node
var held := 0                     # frames the jump key was wanted on the floor (let go for a moment every sixth)
var world := "kampung"
var number := 1
var limit := 200.0
var t := 0.0
var jumping := 0.0
var goal: Array = []
var hits := 0
var falls := 0
var last_hearts := 3
var last_lives := 3
var best := 0.0
var best_t := 0.0
var fight_from := 0.0
var back := 0.0
var escape := 0.0
var react := 135.0
var tries := 0

func _ready() -> void:
	process_physics_priority = -10
	for a in OS.get_cmdline_user_args(): if a.begins_with("--world="): number = int(a.right(1)); world = a.substr(8, a.length() - 9)
	seed(5)
	Save.enabled = false
	all_done()
	Game.host = self
	begin()

func begin() -> void:                                                # each try reacts a little earlier or later
	for a in ["left", "right", "jump"]: press(a, false)
	if level != null: level.queue_free()
	level = Game.LEVEL.instantiate(); level.world = world; level.number = number; react = [135.0, 118.0, 150.0, 126.0][tries]; tries += 1
	t = 0.0; best = 0.0; best_t = 0.0; hits = 0; falls = 0; last_hearts = 3; last_lives = 3; back = 0.0; escape = 0.0; goal = []
	add_child(level)

static func all_done() -> void:
	Worlds._on_verified(PackedStringArray([Worlds.BUNDLE]))              # this test only: premium levels must be playable
	for w in ["kampung", "pasar", "hutan", "pulau", "gunung"]: Save.data.worlds[w] = {"levels": {"1": {"done": true, "treasures": 0, "coins": 0}, "2": {"done": true, "treasures": 0, "coins": 0}, "3": {"done": true, "treasures": 0, "coins": 0}, "4": {"done": true, "treasures": 0, "coins": 0}}}

func press(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a): Input.action_press(a)
	elif not on and Input.is_action_pressed(a): Input.action_release(a)

func press_jump(p: Player, want: bool) -> void:                      # on the floor: a fresh press again and again
	held = held + 1 if p.is_on_floor() and want else 0
	if p.is_on_floor(): press("jump", want and held % 6 != 5)
	else: press("jump", p.velocity.y < 0)

func surfaces(soon := 0.0) -> Array:                                            # [x0, x1, y, solid]
	var out: Array = []
	for r in level.solids: out.append([r.position.x, r.end.x, r.position.y, true])
	for q in level.get_children():
		if q is PhysicsBody2D and q.get_child_count() == 2 and q.get_child(1) is Sprite2D and not q.get_child(0).disabled:
			var w: float = q.get_child(0).shape.size.x
			var c: Vector2 = q.position
			if soon > 0.0:
				for m in level.floats: if m.body == q: c.y += lerpf(576 - level.d.tide[0] * 64, 576 - level.d.tide[1] * 64, level.tide_at(level.clock + soon)) - level.sea
				var drowned := false
				for m in level.reefs: if m.body == q: for a in [0.5, 0.9, 1.3, 1.7]: if level.tide_at(level.clock + a) > 0.15: drowned = true
				if drowned: c.x += 90000.0
				for m in level.movers: if m.body == q: c = m.from + m.move * (0.5 - 0.5 * cos(TAU * (level.clock + soon) / m.time))
			out.append([c.x - w / 2, c.x + w / 2, c.y, false])
	return out

func done(ok: bool, why: String) -> void:
	print("BOT %s%d %s: %s | try %d, %.0f s, hits %d, falls/lives lost %d, coins %d, treasures %d, x %.0f of %.0f" % [world, number, "PASS" if ok else ("FAIL" if tries == 4 else "again"), why, tries, t, hits, falls, level.coins, Save.count_bits(level.treasures), level.player.position.x / 64, level.width / 64])
	if not ok and tries < 4: begin(); return
	set_physics_process(false)
	Game.quit(0 if ok else 1)

func _physics_process(delta: float) -> void:
	t += delta
	var p: Player = level.player
	if p.hearts < last_hearts: 
		hits += 1; print("  hit at tile %.1f h %.1f t %.0f" % [p.position.x / 64, (576 - p.position.y) / 64, t], "" if level.boss == null or level.boss.state == "sleep" else " boss hp %d %s at %.1f waves %s durians %s" % [level.boss.hp, level.boss.state, level.boss.position.x / 64, level.boss.waves.map(func(w): return snappedf(w.x / 64, 0.1)), level.enemies.filter(func(e): return e.one_way).map(func(e): return snappedf(e.position.x / 64, 0.1))])
	last_hearts = p.hearts
	if level.lives < last_lives: falls += 1; best = 0.0; best_t = t        # starts again from the last flag
	last_lives = level.lives
	if level.over:
		if level.lives <= 0: done(false, "game over")
		else: done(true, "finished")
		return
	if p.position.x > best + 32: best = p.position.x; best_t = t
	if t > limit: done(false, "too slow"); return
	if t - best_t > 35 and (level.boss == null or level.boss.state == "sleep"): done(false, "stuck"); return
	if not p.alive(): press("right", false); press("left", false); press("jump", false); return
	if level.boss != null and level.boss.state != "sleep": boss(p); return
	travel(p)

func travel(p: Player) -> void:
	var x := p.position.x; var y := p.position.y
	var s := surfaces()
	var go := 1
	var jump := false
	if p.is_on_floor():
		goal = []
		var here: Array = []
		for q in s: if x > q[0] - 20 and x < q[1] + 20 and absf(q[2] - y) < 6 and (here.is_empty() or q[1] > here[1]): here = q
		for q in s: if q[3] and q[0] > x and q[0] < x + 75 and q[2] < y - 6 and q[2] > y - 200: jump = true
		if not here.is_empty() and here[1] - x < 34:
			var below := false; var next := false
			var later := surfaces(0.7)
			for i in s.size():
				var q: Array = s[i]
				if q == here: continue
				if q[2] >= y - 6 and q[0] < here[1] + 30 and q[1] > here[1] + 60 and q[3]: below = true
				if q[2] > y - 185 and q[2] < y + 250 and q[0] < x + 265 + (q[2] - y) * 0.2 and q[1] > x + 90 and later[i][0] < x + 235 and later[i][1] > x + 110: next = true; goal = later[i]
			if not below:
				if next: jump = true
				else: go = 0                                              # wait for the moving platform
		for e in level.enemies:
			if is_instance_valid(e) and not e.dead and absf(e.position.y - y) < 40 and e.position.x > x and e.position.x - x < react + (60 if e.kind != "chicken" else 0): jump = true; goal = []
		for q in level.shots: if q.kind == "fire" and absf(q.pos.y - 40 - y) < 70 and absf(q.pos.x - x) < 150 and signf(x - q.pos.x) == signf(q.vel.x): jump = true; goal = []
		for g in level.geysers:                                              # would the lava be up when Bimo passes?
			var far: float = g.x - x
			if far < 58 or far > 330: continue
			for c in [0.0, g.every + 1.0]:
				if (far - 75) / 340.0 < g.every + 1.1 - g.t + c and (far + 75) / 340.0 > g.every - 0.05 - g.t + c: go = 0; jump = false
		for k in level.spikes: if absf(k.end.y - y) < 10 and k.position.x > x and k.position.x - x < 60: jump = true
	elif not goal.is_empty() and p.velocity.y > -100 and not goal[3]:
		for q in s: if q[3] == false and absf(q[2] - goal[2]) < 90 and absf(q[0] - goal[0]) < 150: goal = q
		if x > (goal[0] + goal[1]) / 2: go = -1 if x > goal[1] - 24 else 0
	for m in level.mushrooms:                                            # a wall too high to jump: walk back onto the mushroom
		if x > m.pos.x + 20 and x - m.pos.x < 260 and y > m.pos.y - 6 and p.is_on_floor(): back = 0.6
	for q in level.secrets:                                              # a dead end: out again
		if q.room.has_point(p.position - Vector2(0, 20)) and x > q.room.end.x - 34: back = 1.3
	if back > 0.0: back -= get_physics_process_delta_time(); go = -1; jump = false
	press_jump(p, jump)
	press("right", go > 0); press("left", go < 0)

func boss(p: Player) -> void:
	var b: Boss = level.boss
	var x := p.position.x; var go := 0.0; var jump := false
	if b.state == "beaten": go = signf(level.gem_at.x - x)
	elif b.state == "dizzy":
		var gap := b.position.x - x
		go = signf(gap) if absf(gap) > 14 else 0.0
		if p.is_on_floor() and absf(gap) < 235: jump = true
		for w in b.waves: if absf(w.x - x) < 100 and signf(x - w.x) == w.dir: jump = true
	elif b.state == "leap":                                                  # away from the place where he will land
		var land := clampf(b.position.x + b.vel.x * maxf(0.0, 0.86 - b.time), b.left + 90, b.right - 90)
		go = signf(x - land) if x != land else 1.0
		if go < 0 and land - b.left < 330: go = 1.0
		elif go > 0 and b.right - land < 330: go = -1.0
	else:
		var gap := x - b.position.x
		if absf(gap) < 330: go = signf(gap)
		if escape != 0.0:                                                  # out of the corner: hop over him, or run under his leap
			go = escape
			if p.is_on_floor() and absf(gap) < 210 and b.state != "leap": jump = true
			if signf(gap) == escape and absf(gap) > 160: escape = 0.0
		elif absf(gap) < 300 and ((x < b.left + 160 and gap < 0) or (x > b.right - 160 and gap > 0)): escape = -signf(gap)
		for w in b.waves: if absf(w.x - x) < 105 and signf(x - w.x) == w.dir: jump = true
		for e in level.enemies: if is_instance_valid(e) and not e.dead and absf(e.position.x - x) < 130: jump = true
	for q in level.shots:                                                    # step out of the shadow of a falling rock or coconut
		var land: float = q.pos.x + q.vel.x * maxf(0.0, q.life - 0.2)
		if q.land != INF and q.life < 1.1 and absf(land - x) < 95:
			go = signf(x - land) if x != land else 1.0
			if go < 0 and x - b.left < 60: go = 1.0
			elif go > 0 and b.right - x < 60: go = -1.0
	press_jump(p, jump)
	press("right", go > 0); press("left", go < 0)
