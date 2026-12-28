extends Node2D
## The night market maze: find three map pieces, reach the gate, do not get caught. Bimo hides behind things and has a
## pletokan, the bamboo pop-gun of Indonesian children: a wet paper ball makes a villain dizzy, but the pop is loud.
const SPEED := 235.0
const BODY := 25.0
var ride := "malam"                 # the same name as in the slides: save and end board are shared
var info: Dictionary
var grid: MazeGrid
var bimo := Vector2.ZERO
var prev := Vector2.ZERO
var look := Vector2.DOWN
var walked := 0.0
var moving := false
var tucked := false
var hide_known := false             # a villain saw him go in
var hide_tile := Vector2i(-1, -1)
var access := Vector2i(-1, -1)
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
var over := false
var won := false
var end_time := 0.0
var shown := false
var earned := 0
var medal := 0
var clock := 0.0
var balls: Array = []               # [node, direction, distance left]
var items: Array = []               # {kind, tile, node}
var villains: Array = []
var hides := {}                     # tile -> sprite
var gongs := {}
var wet := Vector2i(-1, -1)
var world: Node2D
var body: Node2D
var sprite: Sprite2D
var gate: Sprite2D
var cam: Camera2D
var fx: Node2D
var hud: CanvasLayer
var glow_tex: Texture2D
var said := {}
var hint := ""
var hint_time := 0.0

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	info = MazeData.MAZES[ride]; grid = MazeGrid.new(info); RenderingServer.set_default_clear_color(Color("141226"))
	var night := CanvasModulate.new(); night.color = Color(0.80, 0.80, 0.96); add_child(night)
	var floor_node := preload("res://scripts/maze_ground.gd").new(); floor_node.grid = grid; add_child(floor_node)
	var lights := Node2D.new(); add_child(lights)
	world = Node2D.new(); world.y_sort_enabled = true; add_child(world)
	for y in grid.size.y: var g := preload("res://scripts/maze_ground.gd").new(); g.grid = grid; g.row = y; g.position.y = (y + 1) * MazeGrid.T; world.add_child(g)
	furnish()
	for v in info.villains:
		var n := preload("res://scripts/maze_villain.gd").new(); n.kind = v.kind; n.route = v.route; n.maze = self; n.grid = grid; world.add_child(n); lights.add_child(n.cone); villains.append(n)
	body = Node2D.new(); world.add_child(body)
	sprite = Sprite2D.new(); sprite.texture = load("res://assets/maze/bimo.png"); sprite.hframes = 8; sprite.vframes = 3; sprite.offset.y = -116; sprite.scale = Vector2.ONE * 0.5; body.add_child(sprite)
	sprite.material = Outfits.material(Save.data.wear)
	if sprite.material != null: sprite.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png")); sprite.material.set_shader_parameter("head", Vector2(136, 76))
	fx = preload("res://scripts/fx.gd").new(); add_child(fx)
	# the camera may look a little past the walls: room for the thumbs
	cam = Camera2D.new(); cam.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE; cam.limit_left = -190; cam.limit_top = -70; cam.limit_right = int(grid.size.x * MazeGrid.T) + 190; cam.limit_bottom = int(grid.size.y * MazeGrid.T) + 150; add_child(cam); cam.make_current()
	put_home(); cam.position = bimo
	hud = preload("res://scripts/maze_hud.gd").new(); hud.ride = self; add_child(hud)
	Sfx.song(info.song); say("m_h1", 7.0)
func _exit_tree() -> void: RenderingServer.set_default_clear_color(ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color", Color.BLACK))

func pic(n: String, at: Vector2, k := 0.5, rise := 0.0) -> Sprite2D:      # stands with its lower edge at `at`
	var s := Sprite2D.new(); s.texture = load("res://assets/maze/%s.png" % n); s.scale = Vector2.ONE * k; s.position = at; s.offset.y = -s.texture.get_height() / 2.0 - rise / k; world.add_child(s); return s
func glow(at: Vector2, px: float, a := 0.55) -> void:
	if glow_tex == null:
		var g := GradientTexture2D.new(); g.width = 128; g.height = 128; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5); var c := Gradient.new(); c.set_color(0, Color(1, 0.80, 0.46, 1)); c.set_color(1, Color(1, 0.66, 0.30, 0)); g.gradient = c; glow_tex = g
	var s := Sprite2D.new(); s.texture = glow_tex; s.scale = Vector2.ONE * px / 64.0; s.position = at; s.modulate.a = a; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; s.material = m; s.z_index = 1; add_child(s)

## Stalls and goods on the platforms: the same every time. Big stalls need 2 x 2 free tiles.
func furnish() -> void:
	var t := MazeGrid.T; var used := {}
	for h in info.hides: used[h] = true; hides[h] = pic(info.hides[h], Vector2((h.x + 0.5) * t, (h.y + 1) * t + 1), {"table": 0.36, "barrel": 0.48, "laundry": 0.42}[info.hides[h]], 16)
	for g in info.gongs: used[g] = true; gongs[g] = pic("gong", Vector2((g.x + 0.5) * t, (g.y + 1) * t + 1), 0.42, 16)
	var big := ["fruit", "batik", "satay", "noodle"]; var small := ["crates", "sacks", "pots", "clay", "bricks", "crates", "cat", "sacks"]; var i := 0; var j := 0
	for b in info.blocks:
		for y in range(b[1], b[1] + b[3]):
			for x in range(b[0], b[0] + b[2]):
				var q := Vector2i(x, y); if used.has(q): continue
				var four := [q, q + Vector2i(1, 0), q + Vector2i(0, 1), q + Vector2i(1, 1)]
				if four.all(func(p): return p.x < b[0] + b[2] and p.y < b[1] + b[3] and not used.has(p)):
					for p in four: used[p] = true
					pic(big[i % 4], Vector2((x + 1) * t, (y + 2) * t + 1), 0.46, 28); i += 1
				else: used[q] = true; pic(small[j % 8], Vector2((x + 0.5) * t, (y + 1) * t + 1), 0.36 if small[j % 8] != "cat" else 0.42, 28); j += 1
	for x in range(4, grid.size.x - 4, 6): lamp(Vector2((x + 0.5) * t, t + 1)); lamp(Vector2((x + 0.5) * t, (grid.size.y - 1) * t + 40))
	for y in [5, 9, 13]: lamp(Vector2(0.55 * t, (y + 0.5) * t)); lamp(Vector2((grid.size.x - 0.45) * t, (y + 0.5) * t))
	gate = pic("gate", Vector2((info.gate.x + 0.5) * t, t + 2), 0.5, 4); glow(gate.position + Vector2(0, -20), 170, 0.35)
	for p in info.puddles: var s := pic("puddle", MazeGrid.mid(p) + Vector2(0, 26), 0.34); s.z_index = -1
	for k in info.pieces.size(): item("map", info.pieces[k], k)
	for p in info.tubes: item("tube", p, 0)
	for y in grid.size.y:
		for x in grid.size.x:
			var q := Vector2i(x, y)
			if (x * 3 + y * 5) % 7 < 2 and not grid.solid(q) and q != info.start and q != info.gate and not q in info.pieces and not q in info.tubes and not q in info.puddles: item("coin", q, 0)
func lamp(at: Vector2) -> void: pic("lantern", at, 0.40, 22); glow(at + Vector2(12, -46), 130, 0.34)
func item(kind: String, at: Vector2i, n: int) -> void:
	var s: Sprite2D
	if kind == "coin": s = Sprite2D.new(); s.texture = load("res://assets/ui/coin.png"); s.scale = Vector2.ONE * 0.30; s.offset.y = -50; s.position = MazeGrid.mid(at) + Vector2(0, 12); world.add_child(s)
	else: s = pic(kind, MazeGrid.mid(at) + Vector2(0, 16), 0.5, 8); glow(s.position + Vector2(0, -30), 80 if kind == "map" else 50, 0.7 if kind == "map" else 0.4)
	items.append({"kind": kind, "tile": at, "node": s, "n": n, "glow": get_child(get_child_count() - 1) if kind != "coin" else null})

func put_home() -> void:
	bimo = MazeGrid.mid(info.start); prev = bimo; look = Vector2.RIGHT; tucked = false; hide_known = false; safe = 2.0; down = 0.0
	for v in villains: v.home()
func say(key: String, t := 5.0, once := true) -> void:
	if once and said.has(key): return
	said[key] = true; hint = key; hint_time = t

func can_hide() -> bool: return near_hide().x >= 0
func near_hide() -> Vector2i:
	var best := Vector2i(-1, -1); var d := MazeGrid.T * 1.12
	for h in hides: var q := bimo.distance_to(MazeGrid.mid(h)); if q < d: d = q; best = h
	return best
func noise(at: Vector2, tiles: float) -> void:
	var t := MazeGrid.tile(at); if grid.solid(t): t = grid.free_beside(t, bimo)
	if t.x >= 0: for v in villains: v.hear(t, tiles)

func _physics_process(delta: float) -> void:
	clock += delta; prev = bimo; moving = false; pose = maxf(0, pose - delta); hint_time -= delta
	if hint_time <= 0.0: hint = ""
	if over:
		end_time += delta
		if end_time > 1.6 and not shown: shown = true; hud.show_end()
		return
	time += delta
	if down > 0.0:
		down -= delta
		if down <= 0.0: put_home(); prev = bimo; cam.position = bimo
		return
	safe = maxf(0, safe - delta)
	if Input.is_action_just_pressed("hide"): toggle_hide()
	if Input.is_action_just_pressed("special"): shoot()
	var go := Input.get_vector("left", "right", "go_up", "go_down")
	if hud != null and hud.touch != null and hud.touch.stick != Vector2.ZERO: go = hud.touch.stick
	if tucked and go.length() > 0.6 and clock - hid_at > 0.35: leave_hide(go)
	if not tucked and go.length() > 0.1:
		look = go.normalized(); var v := look * SPEED * clampf(go.length(), 0.45, 1.0); bimo = grid.push_out(bimo + v * delta, BODY); walked += prev.distance_to(bimo); moving = prev.distance_to(bimo) > 0.5
	for v in villains: v.step(delta)
	if down > 0.0 or over: return
	fly(delta); touch_things()

var hid_at := 0.0
func toggle_hide() -> void:
	if tucked: leave_hide(Vector2.ZERO); return
	var h := near_hide(); if h.x < 0: return
	hide_known = villains.any(func(v): return v.sees); tucked = true; hide_tile = h; access = grid.free_beside(h, bimo); hid_at = clock
	bimo = MazeGrid.mid(access); prev = bimo; wobble(hides[h]); Sfx.play("land"); fx.dust(hides[h].position, 6); say("m_h3", 4.0)
func leave_hide(go: Vector2) -> void: tucked = false; hide_known = false; bimo = MazeGrid.mid(access); prev = bimo; look = go.normalized() if go != Vector2.ZERO else look; wobble(hides[hide_tile]); Sfx.play("land")
func wobble(s: Node2D) -> void: var k := 0.36 if info.hides[hides.find_key(s)] == "table" else s.scale.x; s.scale = Vector2(k, k); var tw := s.create_tween(); tw.tween_property(s, "scale", Vector2(k * 1.12, k * 0.90), 0.08); tw.tween_property(s, "scale", Vector2(k, k), 0.22).set_trans(Tween.TRANS_BACK)

func shoot() -> void:
	if tucked or pose > 0.15: return
	if ammo <= 0: Sfx.play("click"); fx.text(bimo + Vector2(0, -120), Loc.t("m_empty")); return
	var aim := look; var best := 0.70
	for v in villains:                                                 # helps a thumb: the villain nearly in front is the target
		var to: Vector2 = v.position - bimo; var a := absf(look.angle_to(to))
		if v.state != "dizzy" and to.length() < MazeGrid.T * 6.5 and a < best and grid.clear(bimo, v.position): best = a; aim = to.normalized()
	ammo -= 1; look = aim; pose = 0.35; Sfx.play("pop")
	var s := Sprite2D.new(); s.texture = ball_tex(); s.position = bimo + aim * 34.0 + Vector2(0, -44); s.z_index = 10; add_child(s); balls.append([s, aim, MazeGrid.T * 6.5, bimo + aim * 20.0]); fx.dust(s.position, 3); noise(bimo, 4.5); hud.refresh()
static var _ball: Texture2D
static func ball_tex() -> Texture2D:
	if _ball == null:
		var im := Image.create(20, 20, false, Image.FORMAT_RGBA8)
		for y in 20: for x in 20: var d := Vector2(x - 9.5, y - 9.5).length(); if d < 9.5: im.set_pixel(x, y, Color("4a3a34") if d > 7.6 else (Color("ffffff") if x + y < 19 else Color("ccd6de")))
		_ball = ImageTexture.create_from_image(im)
	return _ball
func fly(delta: float) -> void:
	for b in balls:
		var s: Vector2 = b[1] * 680.0 * delta; b[3] += s; b[0].position += s; b[0].rotation += delta * 14.0; b[2] -= s.length(); var hit := false
		for v in villains:
			if not hit and v.state != "dizzy" and v.position.distance_to(b[3]) < 44.0: v.hit(); hit = true; Sfx.play("splash", 1.5); fx.burst(b[0].position, Color("e8f4ff"), 9); score += 100
		var t := MazeGrid.tile(b[3])
		if not hit and grid.solid(t):
			hit = true; fx.burst(b[0].position, Color("e8f4ff"), 5)
			if gongs.has(t): Sfx.play("gong"); noise(b[3], 9.0); fx.ring(gongs[t].position + Vector2(0, -50)); wobble_gong(gongs[t])
		if hit or b[2] <= 0.0: b[0].queue_free(); b[2] = -1.0
	balls = balls.filter(func(b): return b[2] > 0.0)
func wobble_gong(s: Node2D) -> void: var tw := s.create_tween(); for a in [0.10, -0.08, 0.05, 0.0]: tw.tween_property(s, "rotation", a, 0.09)

func touch_things() -> void:
	if tucked: return
	for i in items:
		if i.node.visible and bimo.distance_to(MazeGrid.mid(i.tile)) < 46.0:
			i.node.visible = false; fx.burst(i.node.position + Vector2(0, -20), Color("ffe27a"), 5 if i.kind == "coin" else 12); if i.glow != null: i.glow.visible = false
			match i.kind:
				"coin": coins += 1; score += 20; Sfx.play("coin", 1.0 + 0.03 * (coins % 8))
				"tube": ammo += 3; Sfx.play("ready"); fx.text(bimo + Vector2(0, -120), Loc.t("m_balls"))
				"map": treasures |= 1 << i.n; score += 500; Sfx.play("chest"); pose = 0.0; happy = 0.9; fx.text(bimo + Vector2(0, -120), "%d / 3" % found()); if found() == 3: open_gate()
			hud.refresh()
	var t := MazeGrid.tile(bimo)
	if t in info.puddles and t != wet: if moving: wet = t; Sfx.play("splash"); fx.burst(bimo, Color("7cc7ee"), 8); noise(bimo, 4.0); say("m_h4", 4.0)
	elif not t in info.puddles: wet = Vector2i(-1, -1)
	if can_hide(): say("m_h2", 5.0)
	if treasures == 7 and t == info.gate: finish()
	elif t == info.gate: say("m_h6", 4.0)
var happy := 0.0
func found() -> int: return (treasures & 1) + ((treasures >> 1) & 1) + ((treasures >> 2) & 1)
func open_gate() -> void: gate.texture = load("res://assets/maze/gate_open.png"); Sfx.play("checkpoint"); say("m_h5", 6.0)

func caught(v: Node) -> void:
	if safe > 0.0 or down > 0.0 or over: return
	hearts -= 1; tucked = false; hide_known = false; down = 1.5; v.become("laugh"); fx.burst(bimo + Vector2(0, -60), Color("ff5a48"), 10); hud.refresh()
	for b in balls: b[0].queue_free()
	balls.clear()
	if hearts <= 0: over = true; Sfx.play("ko"); Save.bank_ride(ride, coins)
	else: Sfx.play("hurt"); say("m_h7", 5.0)
func finish() -> void:
	over = true; won = true; score += hearts * 500 + maxi(0, int(info.time - time)) * 10 + (1000 if alarms == 0 else 0); medal = 3 if score >= info.gold else (2 if score >= info.silver else 1)
	earned = Save.finish_ride(ride, coins, treasures, score, medal); Sfx.play("win"); hud.refresh()
	for i in 26: fx.add(bimo + Vector2(randf_range(-200, 200), randf_range(-260, -90)), Vector2(randf_range(-60, 60), randf_range(20, 90)), randf_range(0.8, 1.4), [Color("ff5a48"), Color("ffd83d"), Color("4fc3f7"), Color("7ed957")][i % 4], 9, 1)

func _process(delta: float) -> void:
	var p := prev.lerp(bimo, Engine.get_physics_interpolation_fraction()); body.position = p; happy = maxf(0, happy - delta)
	var f := int(walked / 27.0) % 4 if moving else 0; sprite.flip_h = false; var side := absf(look.x) >= 0.70
	if over and won: sprite.frame = 18
	elif down > 0.0 or over: sprite.frame = 17
	elif happy > 0.0: sprite.frame = 19
	elif pose > 0.0: sprite.frame = (15 if pose > 0.2 else 14) if side else (12 if look.y > 0 else 13); sprite.flip_h = look.x < -0.1
	elif villains.any(func(v): return v.state == "alarm" and v.time < 0.5): sprite.frame = 16
	elif side: sprite.frame = 8 + (f if moving else 1); sprite.flip_h = look.x < 0.0
	else: sprite.frame = (0 if look.y > 0 else 4) + f
	sprite.position.y = -absf(sin(walked / 27.0 * PI)) * 3.0 if moving else 0.0
	sprite.modulate.a = 0.45 if safe > 0.0 and not over and fmod(safe, 0.24) > 0.12 else 1.0
	body.visible = not tucked
	for h in hides: hides[h].self_modulate = Color(1.35, 1.3, 1.1) if not tucked and not over and h == near_hide() else (Color(1.15, 1.15, 1.15) if tucked and h == hide_tile else Color.WHITE)
	cam.position = cam.position.lerp(p + look * 60.0, minf(1.0, delta * 5.0))
	for i in items:
		if not i.node.visible: continue
		if i.kind == "coin": i.node.scale.x = 0.30 * cos(clock * 3.2 + i.tile.x)
		elif i.kind == "map": i.node.offset.y = -80.0 + sin(clock * 3.0) * 10.0
func go_back() -> void: hud.toggle_pause()
