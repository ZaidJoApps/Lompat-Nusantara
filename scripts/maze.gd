extends Node2D
## The night market maze: find three map pieces on the floors and roofs, reach the gate, do not get caught. Bimo jumps,
## climbs ladders, hides behind things and has a pletokan, the bamboo pop-gun of Indonesian children: a wet paper ball
## makes a villain dizzy, but the pop is loud. Jumping on a head works too.
const ROOF := {"satay": 186.0, "noodle": 166.0}      # height of the stall roofs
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
var continued := false               # once per run, for an ad: then no gold medal
var banked := 0                      # paid out when this run was lost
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
var people: Array = []
var eyes: Node2D
var said := {}
var hint := ""
var hint_time := 0.0

func _ready() -> void:
	if not Worlds.has("maze_" + ride):                               # opened directly without the purchase: never playable
		set_physics_process(false); set_process(false); over = true
		if is_instance_valid(Game.host): Game.show_rides.call_deferred()
		return
	info = MazeData.MAZES[ride]; map = MazeMap.new(info); width = float(info.wide)
	if not map.rows: sky = preload("res://scripts/maze_sky.gd").new(); add_child(sky)
	var night := CanvasModulate.new(); night.color = Color(0.95, 0.94, 0.98) if map.rows else Color(0.80, 0.78, 0.94); add_child(night)
	var scene: Node2D = preload("res://scripts/maze_temple.gd").new() if map.rows else preload("res://scripts/maze_scene.gd").new(); scene.map = map; scene.info = info; scene.z_index = -5; add_child(scene)
	build_solid(); furnish()
	for v in info.villains: var n := preload("res://scripts/maze_villain.gd").new(); n.kind = v[0]; n.route = v[1].map(map.at); n.maze = self; n.map = map; n.z_index = 1; add_child(n); villains.append(n)
	player = preload("res://scripts/maze_player.gd").new(); player.level = self; player.position = map.at(info.start); player.z_index = 2; add_child(player)
	eyes = Node2D.new(); eyes.z_index = 3; eyes.draw.connect(_draw_eyes); add_child(eyes)
	fx = preload("res://scripts/fx.gd").new(); add_child(fx)
	cam = Camera2D.new(); cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE; add_child(cam); cam.make_current()
	if map.rows: whole(); get_viewport().size_changed.connect(whole); var halo := glow(Vector2(0, -52), 130, 0.42); halo.reparent(player, false); halo.z_index = -1      # he is small: a light walks with him
	else: cam.limit_left = 0; cam.limit_right = int(width); cam.limit_bottom = int(MazeMap.BASE) + 170
	put_home(); hud = preload("res://scripts/maze_hud.gd").new(); hud.ride = self; add_child(hud); Sfx.song(info.song); say("m_h1", 6.0)

const VIEW := Rect2(0, -20, 3048, 1720)      # a maze of rows is shown whole, on every screen
func whole() -> void: var v := get_viewport_rect().size; cam.zoom = Vector2.ONE * minf(v.x / VIEW.size.x, v.y / VIEW.size.y); cam.position = VIEW.get_center()
func block(r: Rect2, thin := false) -> void:
	var b := StaticBody2D.new(); b.collision_layer = 4 if thin else 1; b.collision_mask = 0; var c := CollisionShape2D.new(); var q := RectangleShape2D.new(); q.size = r.size; c.shape = q; c.position = r.get_center(); c.one_way_collision = thin; c.one_way_collision_margin = 6.0; b.add_child(c); add_child(b)
func build_solid() -> void:
	for w in map.walls: block(w)
	if map.rows: block(Rect2(-900, 100, 5000, 60))
	for s in map.segs:
		if map.rows: block(Rect2(s.a, s.y, s.b - s.a, 32))
		elif s.y == MazeMap.BASE: block(Rect2(s.a - 200, s.y, s.b - s.a + 400, 300))
		else: block(Rect2(s.a, s.y, s.b - s.a, 16), true)
	for c in map.crates: block(c); pic("world/crate", Vector2(c.get_center().x, c.end.y + 1), c.size.x / 161.0)
func pic(n: String, at: Vector2, k := 0.5, z := 0) -> Sprite2D:            # stands with its lower edge at `at`
	var s := Sprite2D.new(); s.texture = load("res://assets/%s.png" % n); s.scale = Vector2.ONE * k; s.position = at; s.offset.y = -s.texture.get_height() / 2.0; s.z_index = z; add_child(s); return s
func glow(at: Vector2, px: float, a := 0.55) -> Sprite2D:
	if glow_tex == null:
		var g := GradientTexture2D.new(); g.width = 128; g.height = 128; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5); var c := Gradient.new(); c.set_color(0, Color(1, 0.80, 0.46, 1)); c.set_color(1, Color(1, 0.62, 0.28, 0)); g.gradient = c; glow_tex = g
	var s := Sprite2D.new(); s.texture = glow_tex; s.scale = Vector2.ONE * px / 64.0; s.position = at; s.modulate.a = a; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; s.material = m; s.z_index = 3; add_child(s); return s

const TALL := {"world/jar": 116.0, "world/bush": 112.0, "world/hibiscus": 112.0}
func thing(n: String, p: Array, z: int) -> Sprite2D:
	if TALL.has(n): var s := pic(n, map.at(p) + Vector2(0, 5), 1.0, z); s.scale = Vector2.ONE * TALL[n] / s.texture.get_height(); return s
	return pic("maze/" + n, map.at(p) + Vector2(0, 5), 0.625, z)      # these pictures are 1.6 times as big as shown
func furnish() -> void:
	var busy: Array = []                                                # [x, y, half width]: no coins there
	for h in map.houses: for l in MazeData.HOUSE[h.name].lamps: glow(h.at + Vector2(l[0], l[1]) * h.scale, 130, 0.30)
	for g in info.goods: thing(g[0], [g[1], g[2]], -2)
	for g in info.people: var q := thing(g[0], [g[1], g[2]], -2); q.modulate = Color(0.93, 0.92, 0.97); people.append(q); busy.append([g[1], q.position.y, 60.0])
	for g in info.tall:
		var h: float = g[2]; var t: Texture2D = load("res://assets/maze/%s.png" % g[0]); pic("maze/" + g[0], Vector2(g[1], MazeMap.BASE + 4), h / t.get_height(), -3); if g[0] == "lamp": glow(Vector2(g[1] - t.get_width() * h / t.get_height() * 0.36, MazeMap.BASE - h * 0.77), 170, 0.5)
	for g in info.lines: var w: float = g[1] - g[0]; pic("maze/lanterns", Vector2((g[0] + g[1]) / 2.0, MazeMap.BASE - g[2] + 60), w / 1185.0, -3); glow(Vector2((g[0] + g[1]) / 2.0, MazeMap.BASE - g[2] + 30), 130, 0.28)
	for q in info.stalls:
		var p := map.at([q[1], q[2]]); thing(q[0], [q[1], q[2]], -1); block(Rect2(p.x - 74, p.y - ROOF[q[0]], 148, 12), true); glow(p + Vector2(0, -96), 120, 0.25); busy.append([p.x, p.y, 110.0])
		for i in 3: item("coin", p + Vector2(i * 46 - 46, -ROOF[q[0]] - 34), 0)
	for h in info.hides: var s := thing(h[0], [h[1], h[2]], 0); hides.append({"pos": map.at([h[1], h[2]]), "node": s, "scale": s.scale.x}); busy.append([h[1], s.position.y - 5, 70.0])
	for g in info.gongs: gongs.append(thing("gong", g, -1)); busy.append([g[0], gongs[-1].position.y - 5, 60.0])
	for p in info.puddles: puddles.append(map.at(p)); pic("maze/puddle", map.at(p) + Vector2(0, 13), 0.34, 1)
	for c in info.cats: thing("cat", c, -1)
	for d in info.get("deco", []): var s := pic("world/" + d[0], map.at([d[1], d[2]]) + Vector2(0, 6), 1.0, -3); s.scale = Vector2.ONE * d[3] / s.texture.get_height(); s.modulate = Color(0.55, 0.60, 0.60) if d[0] == "guardian" else Color(0.74, 0.77, 0.77); if d[0] == "crystals": glow(s.position + Vector2(0, -40), 100, 0.3)
	for d in info.get("drips", []): var s := pic("world/stalactite", map.at([d[0], d[1]]) + Vector2(0, -(150 if d[1] < 5 else 180)), 0.26, -3); s.modulate = Color(0.8, 0.82, 0.8)
	for d in info.get("torches", []): var s := pic("world/torch", map.at(d) + Vector2(0, 5), 0.46, -2); glow(s.position + Vector2(0, -118), 190, 0.42)
	for c in map.crates: busy.append([c.get_center().x, c.end.y, 70.0])
	for s in map.segs:                                                   # coins in groups of three on every floor
		var x: float = s.a + 90.0; var n := 0
		while x < s.b - 60.0:
			if n % 6 < 3 and not busy.any(func(q): return absf(q[1] - s.y) < 8.0 and absf(q[0] - x) < q[2]): item("coin", Vector2(x, s.y - 44), 0)
			x += 58.0; n += 1
	for g in info.lines: for q in 3: item("coin", Vector2(lerpf(g[0], g[1], 0.3 + q * 0.2), MazeMap.BASE - (288 if g[2] < 710 else 590) - 100 - (30 if q == 1 else 0)), 0)
	gate_at = map.at(info.gate); gate = pic("maze/gate", gate_at + Vector2(0, 5), 0.62, -1); glow(gate_at + Vector2(0, -90), 190, 0.35)
	for k in info.pieces.size(): item("map", map.at(info.pieces[k]) + Vector2(0, -10), k)
	for p in info.tubes: item("tube", map.at(p) + Vector2(0, -8), 0)
func item(kind: String, at: Vector2, n: int) -> void:
	var s: Sprite2D; var g: Sprite2D = null
	if kind == "coin": s = Sprite2D.new(); s.texture = load("res://assets/ui/coin.png"); s.scale = Vector2.ONE * 0.32; s.position = at; add_child(s)
	else: s = pic("maze/" + kind, at, 0.5 if kind == "tube" else 0.62); g = glow(at + Vector2(0, -30), 60 if kind == "tube" else 95, (0.4 if kind == "tube" else 0.5) * (0.45 if map.rows else 1.0))
	s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; items.append({"kind": kind, "pos": at + (Vector2.ZERO if kind == "coin" else Vector2(0, -34)), "node": s, "n": n, "glow": g})

func put_home() -> void:
	ammo = maxi(ammo, 3)                                                # after a catch he is never without paper balls
	tucked = false; hide_known = false; safe = 2.0; down = 0.0; player.visible = true; player.ladder = -1; player.set_mode("play"); player.facing = 1.0; player.place(map.at(info.start)); cam.position = look_at_point()
	for v in villains: v.home()
func say(key: String, t := 5.0, once := true) -> void:
	if once and said.has(key): return
	said[key] = true; hint = key; hint_time = t
func shocked() -> bool: return villains.any(func(v): return v.state == "alarm" and v.time < 0.5)

# what Player asks of a level
func safe_ground(_p: Vector2) -> bool: return true
func fell() -> void: player.place(map.at(info.start))
func shake_camera(_n: float) -> void: pass
func hud_dirty() -> void: hud.refresh()

func heading() -> Vector2:                                              # where a hunter runs to: on a ladder, the end Bimo climbs to
	if player.ladder < 0: return bimo
	var l: Dictionary = map.ladders[player.ladder]; return Vector2(l.x, l.low if Input.is_action_pressed("go_down") else l.high)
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
		if down <= 0.0: put_home(); hud.refresh()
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
		var s: Vector2 = b[1] * 760.0 * delta; var hit := map.ray(b[0].position, b[1], s.length(), map.segs, map.boxes) < s.length(); b[0].position += s; b[0].rotation += delta * 14.0; b[2] -= s.length(); var at: Vector2 = b[0].position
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
				"coin": coins += 1; Daily.note("coins"); score += 10; Sfx.play("coin", 1.0 + 0.03 * (coins % 8))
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
	if hearts <= 0: over = true; Sfx.play("ko"); banked += Save.bank_ride(ride, coins)
	else: Sfx.play("hurt"); say("m_h7", 6.0)
func go_on() -> void:                                                 # one more heart, from the entrance; the map pieces stay
	if continued or not over or won: return
	continued = true; over = false; shown = false; end_time = 0.0; hearts = 1; put_home(); Sfx.play("heart"); hud.refresh()
func finish() -> void:
	over = true; won = true; player.set_mode("win"); score += hearts * 500 + maxi(0, int(info.time - time)) * 10 + (1000 if alarms == 0 else 0); medal = 3 if score >= info.gold else (2 if score >= info.silver else 1)
	if continued: medal = mini(medal, 2)
	earned = Save.finish_ride(ride, coins, treasures, score, medal, banked); Sfx.play("win"); hud.refresh()
	for i in 26: fx.add(bimo + Vector2(randf_range(-200, 200), randf_range(-260, -90)), Vector2(randf_range(-60, 60), randf_range(20, 90)), randf_range(0.8, 1.4), [Color("ff5a48"), Color("ffd83d"), Color("4fc3f7"), Color("7ed957")][i % 4], 9, 1)

func look_at_point() -> Vector2: return VIEW.get_center() if map.rows else Vector2(clampf(bimo.x + player.facing * 70.0, 640.0, width - 640.0), minf(bimo.y - 70.0, MazeMap.BASE + 170 - 360))
func _process(delta: float) -> void:
	var to := look_at_point(); if not map.rows: cam.position = Vector2(lerpf(cam.position.x, to.x, minf(1.0, delta * 5.0)), lerpf(cam.position.y, to.y, minf(1.0, delta * 6.0))); if sky != null: sky.follow(cam.position)
	for h in hides: h.node.self_modulate = Color(1.35, 1.3, 1.1) if not over and not tucked and absf(h.pos.x - bimo.x) < 56.0 and absf(h.pos.y - bimo.y) < 8.0 else Color.WHITE
	if tucked or eyes.visible: eyes.visible = tucked; eyes.queue_redraw()
	for i in items:
		if not i.node.visible or not map.rows and (absf(i.pos.x - cam.position.x) > 760.0 or absf(i.pos.y - cam.position.y) > 460.0): continue
		if i.kind == "coin": i.node.scale.x = 0.32 * cos(clock * 3.2 + i.pos.x * 0.01)
		elif i.kind == "map": i.node.offset.y = -80.0 + sin(clock * 3.0) * 10.0
	for q in people: if absf(q.position.x - cam.position.x) < 760.0: q.scale.y = 0.625 * (1.0 + sin(clock * 2.0 + q.position.x) * 0.012)      # they breathe
func go_back() -> void: hud.toggle_pause()
