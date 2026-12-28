extends Node2D
## The night market maze: find three map pieces on the floors and roofs, reach the gate, do not get caught. Bimo jumps,
## climbs ladders, hides behind things and has a pletokan, the bamboo pop-gun of Indonesian children: a wet paper ball
## makes a villain dizzy, but the pop is loud. Jumping on a head works too.
const ROOF := {"fruit": 172.0, "satay": 168.0, "batik": 170.0, "noodle": 176.0}      # height of the stall roofs
var ride := "malam"                 # the same name as in the slides: save and end board are shared
var info: Dictionary
var map: MazeMap
var player: Player
var bimo: Vector2:
	get: return player.position
var width := 0.0
var tucked := false                 # behind a hiding place
var hide_known := false             # a villain saw him go in
var hide_at := {}
var hid_at := 0.0
var safe := 2.0
var down := 0.0
var hearts := 3
var coins := 0
var score := 0
var treasures := 0                  # bits of the map pieces
var ammo := 5
var alarms := 0
var time := 0.0
var pose := 0.0                     # time left of the shooting picture
var happy := 0.0
var over := false
var won := false
var end_time := 0.0
var shown := false
var earned := 0
var medal := 0
var clock := 0.0
var balls: Array = []               # [node, direction, distance left]
var items: Array = []               # {kind, pos, node, n, glow}
var villains: Array = []
var hides: Array = []               # {pos, node, scale}
var gongs: Array = []
var puddles: Array = []
var wet := -1
var gate: Sprite2D
var gate_at: Vector2
var cam: Camera2D
var sky: CanvasLayer
var fx: Node2D
var hud: CanvasLayer
var glow_tex: Texture2D
var lamps: Array = []
var eyes: Node2D
var said := {}
var hint := ""
var hint_time := 0.0

func _ready() -> void:
	info = MazeData.MAZES[ride]; map = MazeMap.new(info); width = info.wide * MazeMap.T
	sky = preload("res://scripts/maze_sky.gd").new(); add_child(sky)
	var night := CanvasModulate.new(); night.color = Color(0.86, 0.85, 0.98); add_child(night)
	for p in 2: var s := preload("res://scripts/maze_scene.gd").new(); s.map = map; s.part = p; s.z_index = -6 + p; add_child(s)
	build_solid(); furnish()
	for v in info.villains: var n := preload("res://scripts/maze_villain.gd").new(); n.kind = v[0]; n.route = v[1].map(MazeMap.at); n.maze = self; n.map = map; n.z_index = 1; add_child(n); villains.append(n)
	player = preload("res://scripts/maze_player.gd").new(); player.level = self; player.position = MazeMap.at(info.start); player.z_index = 2; add_child(player)
	eyes = Node2D.new(); eyes.z_index = 3; eyes.draw.connect(_draw_eyes); add_child(eyes)
	fx = preload("res://scripts/fx.gd").new(); add_child(fx)
	cam = Camera2D.new(); cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE; cam.limit_left = 0; cam.limit_right = int(width); cam.limit_bottom = int(MazeMap.BASE) + 170; add_child(cam); cam.make_current()
	put_home(); hud = preload("res://scripts/maze_hud.gd").new(); hud.ride = self; add_child(hud); Sfx.song(info.song); say("m_h1", 6.0)

func block(r: Rect2, thin := false) -> void:
	var b := StaticBody2D.new(); b.collision_layer = 4 if thin else 1; b.collision_mask = 0; var c := CollisionShape2D.new(); var q := RectangleShape2D.new(); q.size = r.size; c.shape = q; c.position = r.get_center(); c.one_way_collision = thin; c.one_way_collision_margin = 6.0; b.add_child(c); add_child(b)
func build_solid() -> void:
	for s in map.segs:
		if s.floor == 0: block(Rect2(s.a - 200, s.y, s.b - s.a + 400, 300))
		else: block(Rect2(s.a, s.y, s.b - s.a, 16), true)
	for c in map.crates: block(c); pic("world/crate", Vector2(c.get_center().x, c.end.y + 1), c.size.x / 161.0)
func pic(n: String, at: Vector2, k := 0.5, z := 0) -> Sprite2D:            # stands with its lower edge at `at`
	var s := Sprite2D.new(); s.texture = load("res://assets/%s.png" % n); s.scale = Vector2.ONE * k; s.position = at; s.offset.y = -s.texture.get_height() / 2.0; s.z_index = z; add_child(s); return s
func glow(at: Vector2, px: float, a := 0.55) -> Sprite2D:
	if glow_tex == null:
		var g := GradientTexture2D.new(); g.width = 128; g.height = 128; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5); var c := Gradient.new(); c.set_color(0, Color(1, 0.80, 0.46, 1)); c.set_color(1, Color(1, 0.62, 0.28, 0)); g.gradient = c; glow_tex = g
	var s := Sprite2D.new(); s.texture = glow_tex; s.scale = Vector2.ONE * px / 64.0; s.position = at; s.modulate.a = a; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; s.material = m; s.z_index = 3; add_child(s); return s

func furnish() -> void:
	var t := MazeMap.T; var busy := {}
	for list in ["stalls", "hides"]: for h in info[list]: for q in range(-1, 2): busy[Vector2i(int(h[1]) + q, h[2])] = list
	for q in info.stalls:
		var p := MazeMap.at([q[1], q[2]]); pic("maze/" + q[0], p + Vector2(0, 5), 0.5, -1); block(Rect2(p.x - 66, p.y - ROOF[q[0]], 132, 12), true); glow(p + Vector2(0, -96), 130, 0.26)
		for i in 2: item("coin", p + Vector2(i * 46 - 23, -ROOF[q[0]] - 34), 0)
	for h in info.hides: var k: float = {"table": 0.40, "barrel": 0.50, "laundry": 0.46}[h[0]]; var p := MazeMap.at([h[1], h[2]]); hides.append({"pos": p, "node": pic("maze/" + h[0], p + Vector2(0, 5), k), "scale": k})
	for g in info.gongs: var p := MazeMap.at(g); gongs.append(pic("maze/gong", p + Vector2(0, 4), 0.46, -1))
	for p in info.puddles: puddles.append(MazeMap.at(p)); pic("maze/puddle", MazeMap.at(p) + Vector2(0, 13), 0.34, 1)
	# small goods between the big things, always the same
	var goods := [["maze/pots", 0.36], ["maze/sacks", 0.36], ["world/fruit", 0.34], ["maze/clay", 0.36], ["maze/crates", 0.36], ["world/hibiscus", 0.40], ["maze/cat", 0.40], ["world/banana", 0.62], ["world/waterjar", 0.36], ["world/stool", 0.34], ["maze/bricks", 0.34]]; var i := 0
	for s in map.segs:
		var x: int = int(s.a / t) + 1
		while x < s.b / t - 1:
			var free := not busy.has(Vector2i(x, s.floor)) and not map.ladders.any(func(l): return absf(l.x - x * t) < 90.0 and s.y >= l.high - 4 and s.y <= l.low + 4)
			for c in map.crates + gongs.map(func(g): return Rect2(g.position - Vector2(30, 60), Vector2(60, 60))): free = free and not (absf(c.end.y - s.y) < 12 and absf(c.get_center().x - x * t) < 84.0)
			if free and absf(x * t - MazeMap.at(info.start).x) > 90 and absf(x * t - MazeMap.at(info.gate).x) > 170:
				var q: Array = goods[i % goods.size()]; if s.floor < 4 or q[0] != "world/banana": pic(q[0], Vector2(x * t, s.y + 4), q[1], -2).modulate = Color(0.80, 0.78, 0.86)
				i += 1; x += 2
			x += 1
		if s.floor > 0:                                                  # lanterns under the floor, flags over the gaps
			for n in maxi(2, int((s.b - s.a) / 300.0)): var lx: float = lerpf(s.a + 90, s.b - 90, float(n) / (maxi(2, int((s.b - s.a) / 300.0)) - 1)); lamp(Vector2(lx, s.y + 16))
		x = int(s.a / t) + 1
		while x < s.b / t:
			if not map.crates.any(func(c): return absf(c.end.y - s.y) < 4 and absf(c.get_center().x - x * t - 20) < 70.0) and not busy.has(Vector2i(x, s.floor)) and x % 5 < 3: item("coin", Vector2(x * t + 20, s.y - 44), 0)
			x += 1
	for f in info.floors.size():
		for j in info.floors[f].size() - 1:
			var a: float = info.floors[f][j][1] * t; var b: float = info.floors[f][j + 1][0] * t; var y: float = MazeMap.BASE - f * MazeMap.UP
			for q in 3: item("coin", Vector2(lerpf(a, b, (q + 0.5) / 3.0), y - 100 - (34 if q == 1 else 0)), 0)
			if f < 4: var fl := pic("world/flags", Vector2((a + b) / 2, y - 150), 0.75, -3); fl.modulate = Color(0.9, 0.88, 0.95)
	gate_at = MazeMap.at(info.gate); gate = pic("maze/gate", gate_at + Vector2(0, 5), 0.62, -1); glow(gate_at + Vector2(0, -90), 190, 0.35)
	for k in info.pieces.size(): item("map", MazeMap.at(info.pieces[k]) + Vector2(0, -10), k)
	for p in info.tubes: item("tube", MazeMap.at(p) + Vector2(0, -8), 0)
func lamp(at: Vector2) -> void:
	var s := Sprite2D.new(); s.texture = load("res://assets/world/lantern.png"); s.scale = Vector2.ONE * 0.27; s.offset.y = 100; s.position = at; s.z_index = -2; s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(s); lamps.append(s); glow(at + Vector2(0, 32), 140, 0.42)
func item(kind: String, at: Vector2, n: int) -> void:
	var s: Sprite2D; var g: Sprite2D = null
	if kind == "coin": s = Sprite2D.new(); s.texture = load("res://assets/ui/coin.png"); s.scale = Vector2.ONE * 0.32; s.position = at; add_child(s)
	else: s = pic("maze/" + kind, at, 0.5 if kind == "tube" else 0.62); g = glow(at + Vector2(0, -30), 60 if kind == "tube" else 95, 0.4 if kind == "tube" else 0.5)
	s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; items.append({"kind": kind, "pos": at + (Vector2.ZERO if kind == "coin" else Vector2(0, -34)), "node": s, "n": n, "glow": g})

func put_home() -> void:
	tucked = false; hide_known = false; safe = 2.0; down = 0.0; player.visible = true; player.ladder = -1; player.set_mode("play"); player.facing = 1.0; player.place(MazeMap.at(info.start)); cam.position = look_at_point()
	for v in villains: v.home()
func say(key: String, t := 5.0, once := true) -> void:
	if once and said.has(key): return
	said[key] = true; hint = key; hint_time = t
func shocked() -> bool: return villains.any(func(v): return v.state == "alarm" and v.time < 0.5)

# what Player asks of a level
func safe_ground(_p: Vector2) -> bool: return true
func fell() -> void: player.place(MazeMap.at(info.start))
func shake_camera(_n: float) -> void: pass
func hud_dirty() -> void: hud.refresh()

func near_hide() -> int:
	for i in hides.size(): if absf(hides[i].pos.x - bimo.x) < 56.0 and absf(hides[i].pos.y - bimo.y) < 8.0: return i
	return -1
func can_hide() -> bool: return not over and down <= 0.0 and player.ladder < 0 and player.is_on_floor() and near_hide() >= 0
func noise(at: Vector2, far: float) -> void: for v in villains: v.hear(at, far)

func _physics_process(delta: float) -> void:
	clock += delta; pose = maxf(0, pose - delta); happy = maxf(0, happy - delta); hint_time -= delta
	if hint_time <= 0.0: hint = ""
	if over:
		end_time += delta
		if end_time > 1.6 and not shown: shown = true; hud.show_end()
		return
	time += delta
	if down > 0.0:
		down -= delta
		if down <= 0.0: put_home()
		return
	safe = maxf(0, safe - delta)
	if tucked:
		if clock - hid_at > 0.3 and (Input.is_action_just_pressed("hide") or Input.is_action_just_pressed("jump") or absf(Input.get_axis("left", "right")) > 0.6): leave_hide()
	elif (Input.is_action_just_pressed("hide") or Input.is_action_just_pressed("go_down")) and can_hide(): enter_hide()
	for v in villains: v.step(delta)
	if down > 0.0 or over: return
	stomp(); fly(delta); touch_things()

func enter_hide() -> void:
	hide_at = hides[near_hide()]; hide_known = villains.any(func(v): return v.sees); tucked = true; hid_at = clock; player.visible = false; player.place(hide_at.pos)
	wobble(); Sfx.play("land"); fx.dust(hide_at.pos, 6); say("m_h3", 4.0)
func leave_hide() -> void:
	if not tucked: return
	tucked = false; hide_known = false; player.visible = true; wobble(); Sfx.play("land")
func wobble() -> void: var s: Node2D = hide_at.node; var k: float = hide_at.scale; var tw := s.create_tween(); tw.tween_property(s, "scale", Vector2(k * 1.12, k * 0.90), 0.08); tw.tween_property(s, "scale", Vector2(k, k), 0.22).set_trans(Tween.TRANS_BACK)
func _draw_eyes() -> void:                                              # two eyes look out of the hiding place
	if not tucked or fmod(clock, 2.6) > 2.45: return
	var look: float = signf(sin(clock * 1.7)) * 2.5
	for x in [-10, 10]: eyes.draw_circle(hide_at.pos + Vector2(x, -52), 8.5, Color("2a160c")); eyes.draw_circle(hide_at.pos + Vector2(x, -52), 6.5, Color.WHITE); eyes.draw_circle(hide_at.pos + Vector2(x + look, -52), 3.4, Color("2a160c"))

func stomp() -> void:
	if player.velocity.y < 100.0 or player.ladder >= 0: return
	for v in villains:
		var h: float = v.position.y - bimo.y
		if v.state != "dizzy" and v.state != "laugh" and v.ladder < 0 and absf(v.position.x - bimo.x) < 46.0 and h > 52.0 and h < 112.0: v.hit(); player.bounce(640.0); score += 100; Sfx.play("stomp"); fx.burst(v.position + Vector2(0, -100), Color("ffe27a"), 8); return
func shoot() -> void:
	if tucked or over or down > 0.0 or pose > 0.15: return
	if ammo <= 0: Sfx.play("click"); fx.text(bimo + Vector2(0, -120), Loc.t("m_empty")); return
	var from := bimo + Vector2(player.facing * 34.0, -54); var aim := Vector2(player.facing, 0); var best := 620.0
	for v in villains:                                                 # helps a thumb: the ball flies to the nearest villain in front
		var to: Vector2 = v.position + Vector2(0, -52) - from; if v.state != "dizzy" and signf(to.x) == player.facing and absf(to.y) < 90.0 and to.length() < best and map.clear(from, from + to): best = to.length(); aim = to.normalized()
	ammo -= 1; pose = 0.35; Sfx.play("pop"); var s := Sprite2D.new(); s.texture = ball_tex(); s.position = from; s.z_index = 10; add_child(s); balls.append([s, aim, 620.0]); fx.dust(from, 3); noise(bimo, 430.0); hud.refresh()
static var _ball: Texture2D
static func ball_tex() -> Texture2D:
	if _ball == null:
		var im := Image.create(20, 20, false, Image.FORMAT_RGBA8)
		for y in 20: for x in 20: var d := Vector2(x - 9.5, y - 9.5).length(); if d < 9.5: im.set_pixel(x, y, Color("4a3a34") if d > 7.6 else (Color("ffffff") if x + y < 19 else Color("ccd6de")))
		_ball = ImageTexture.create_from_image(im)
	return _ball
func fly(delta: float) -> void:
	for b in balls:
		var s: Vector2 = b[1] * 760.0 * delta; var hit := map.ray(b[0].position, b[1], s.length(), map.segs, map.crates) < s.length(); b[0].position += s; b[0].rotation += delta * 14.0; b[2] -= s.length(); var at: Vector2 = b[0].position
		if hit: fx.burst(at, Color("e8f4ff"), 5)
		for v in villains: if not hit and v.state != "dizzy" and absf(v.position.x - at.x) < 34.0 and at.y < v.position.y and at.y > v.position.y - 112.0: v.hit(); hit = true; Sfx.play("splash", 1.5); fx.burst(at, Color("e8f4ff"), 9); score += 100
		for g in gongs: if not hit and at.distance_to(g.position + Vector2(0, -52)) < 36.0: hit = true; Sfx.play("gong"); noise(g.position, 860.0); fx.ring(g.position + Vector2(0, -50)); swing(g)
		if hit or b[2] <= 0.0: b[0].queue_free(); b[2] = -1.0
	balls = balls.filter(func(b): return b[2] > 0.0)
func swing(s: Node2D) -> void: var tw := s.create_tween(); for a in [0.10, -0.08, 0.05, 0.0]: tw.tween_property(s, "rotation", a, 0.09)

func touch_things() -> void:
	if tucked: return
	var mid := bimo + Vector2(0, -48)
	for i in items:
		if i.node.visible and absf(i.pos.x - mid.x) < 40.0 and absf(i.pos.y - mid.y) < 66.0:
			i.node.visible = false; fx.burst(i.pos, Color("ffe27a"), 5 if i.kind == "coin" else 12); if i.glow != null: i.glow.visible = false
			match i.kind:
				"coin": coins += 1; score += 10; Sfx.play("coin", 1.0 + 0.03 * (coins % 8))
				"tube": ammo += 3; Sfx.play("ready"); fx.text(bimo + Vector2(0, -120), Loc.t("m_balls"))
				"map": treasures |= 1 << i.n; score += 500; Sfx.play("chest"); happy = 0.9; fx.text(bimo + Vector2(0, -130), "%d / 3" % found()); if found() == 3: open_gate()
			hud.refresh()
	var now := -1
	for k in puddles.size(): if player.is_on_floor() and absf(puddles[k].x - bimo.x) < 40.0 and absf(puddles[k].y - bimo.y) < 6.0: now = k
	if now >= 0 and now != wet: Sfx.play("splash"); fx.burst(bimo, Color("7cc7ee"), 8); noise(bimo, 420.0); say("m_h4", 4.0)
	wet = now
	if can_hide(): say("m_h2", 5.0)
	elif map.ladders.any(func(l): return absf(l.x - bimo.x) < 90.0 and absf(l.low - bimo.y) < 8.0): say("m_h8", 5.0)
	if mid.distance_to(gate_at + Vector2(0, -48)) < 50.0:
		if treasures == 7: finish()
		else: say("m_h6", 4.0)
func found() -> int: return (treasures & 1) + ((treasures >> 1) & 1) + ((treasures >> 2) & 1)
func open_gate() -> void: gate.texture = load("res://assets/maze/gate_open.png"); gate.offset.y = -gate.texture.get_height() / 2.0; Sfx.play("checkpoint"); say("m_h5", 6.0)

func caught(v: Node) -> void:
	if safe > 0.0 or down > 0.0 or over: return
	hearts -= 1; tucked = false; hide_known = false; player.visible = true; player.ladder = -1; player.set_mode("ko"); down = 1.5; v.become("laugh"); fx.burst(bimo + Vector2(0, -60), Color("ff5a48"), 10); hud.refresh()
	for b in balls: b[0].queue_free()
	balls.clear()
	if hearts <= 0: over = true; Sfx.play("ko"); Save.bank_ride(ride, coins)
	else: Sfx.play("hurt"); say("m_h7", 6.0)
func finish() -> void:
	over = true; won = true; player.set_mode("win"); score += hearts * 500 + maxi(0, int(info.time - time)) * 10 + (1000 if alarms == 0 else 0); medal = 3 if score >= info.gold else (2 if score >= info.silver else 1)
	earned = Save.finish_ride(ride, coins, treasures, score, medal); Sfx.play("win"); hud.refresh()
	for i in 26: fx.add(bimo + Vector2(randf_range(-200, 200), randf_range(-260, -90)), Vector2(randf_range(-60, 60), randf_range(20, 90)), randf_range(0.8, 1.4), [Color("ff5a48"), Color("ffd83d"), Color("4fc3f7"), Color("7ed957")][i % 4], 9, 1)

func look_at_point() -> Vector2: return Vector2(clampf(bimo.x + player.facing * 70.0, 640.0, width - 640.0), minf(bimo.y - 70.0, MazeMap.BASE + 170 - 360))
func _process(delta: float) -> void:
	var to := look_at_point(); cam.position = Vector2(lerpf(cam.position.x, to.x, minf(1.0, delta * 5.0)), lerpf(cam.position.y, to.y, minf(1.0, delta * 6.0))); sky.follow(cam.position)
	for h in hides: h.node.self_modulate = Color(1.35, 1.3, 1.1) if not over and not tucked and absf(h.pos.x - bimo.x) < 56.0 and absf(h.pos.y - bimo.y) < 8.0 else Color.WHITE
	if tucked or eyes.visible: eyes.visible = tucked; eyes.queue_redraw()
	for i in items:
		if not i.node.visible or absf(i.pos.x - cam.position.x) > 760.0 or absf(i.pos.y - cam.position.y) > 460.0: continue
		if i.kind == "coin": i.node.scale.x = 0.32 * cos(clock * 3.2 + i.pos.x * 0.01)
		elif i.kind == "map": i.node.offset.y = -80.0 + sin(clock * 3.0) * 10.0
	for l in lamps: if absf(l.position.x - cam.position.x) < 700.0: l.rotation = sin(clock * 1.3 + l.position.x) * 0.06
func go_back() -> void: hud.toggle_pause()
