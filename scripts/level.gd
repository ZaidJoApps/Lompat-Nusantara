extends Node2D
## Builds and runs one level from LevelData. All rules that are not Bimo's own live here: pickups, checkpoints,
## lives, the gate, the boss arena, the camera.
const TILE := 64.0
const BASE := 576.0                    # y of floor height 0
const GROUND_TOP := 20.0               # the painted floor line inside the ground pictures
const SCORE_SCRIPT := preload("res://scripts/hud.gd")
var world := "kampung"
var number := 1
var d: Dictionary
var width := 0.0
var player: Player
var fx: Node2D
var hud: CanvasLayer
var cam: Camera2D
var backdrop: CanvasLayer
var coins := 0
var treasures := 0
var lives := 3
var checkpoint := Vector2.ZERO
var items: Array = []                  # {kind, pos, node, ...}
var enemies: Array = []
var movers: Array = []                 # {body, from, move, time}
var sleepers: Array = []               # {body, shape, awake}
var flags: Array = []                  # {pos, sprite, on}
var crumbs: Array = []                # {body, shape, sprite, t}: they fall soon after Bimo steps on them
var drops: Array = []                 # {x, floor, every, t, sprite, shadow}: durians from the trees
var spikes: Array = []                 # Rect2
var mushrooms: Array = []              # {pos, sprite, squash}
var signs: Array = []                  # {pos, text}
var pits: Array = []                   # [x0, x1]
var solids: Array = []                 # Rect2 of ground and crates (used for patrols and safe spots)
var boss: Boss
var gate := Vector2.INF
var gem: Sprite2D
var gem_at := Vector2.INF
var clock := 0.0
var over := false
var earned := 0
var continued := false                 # once per run, for an ad
var banked := 0                        # paid out when this run was lost
var new_goals: Array = []
var shake := 0.0
var cam_at := Vector2.ZERO
var look := 0.0
var bubble: PanelContainer
var bubble_text: Label
var pics := {}
var shots: Array = []                  # {pos, vel, g, land, kind, life, sprite, shadow}: fireballs, coconuts, falling rocks
var bonus := 0                         # first-time treasures and boss: paid when the level is finished
var hearts_lost := 0
var secrets: Array = []               # {room, cover, found}: hidden passages
var floats: Array = []                 # {body, off}: they ride on the tide
var reefs: Array = []                  # {body, shape, sprite}: covered at high water
var geysers: Array = []                # {x, y, every, t}
var sea := 664.0                       # y of the water line
var steam: Node2D
var style: Dictionary                   # colours and pictures of this world
const EDGE := Color("3a1a0c")
const SOIL := Color("2a130a")
const LOOKS := {
	"kampung": {"deep": SOIL, "edge": EDGE, "water": Color("2f9fc4"), "foam": Color("8fe0ee")},
	"pasar": {"deep": Color("2b100c"), "edge": EDGE, "water": Color("2b8f9b"), "foam": Color("9fe3d6")},
	"hutan": {"deep": Color("0d1a14"), "edge": Color("12241a"), "water": Color("1d6f6a"), "foam": Color("7fd6b4"), "boss": "durian"},
	"pulau": {"deep": Color("4a2c12"), "edge": Color("7a4a1e"), "water": Color("18a6b8"), "foam": Color("c8fbf4"), "boss": "crab", "drop": "coconut", "spikes": ["urchin", 0.24, 12.0], "bounce": ["clam", 0.52]},
	"gunung": {"deep": Color("140c0c"), "edge": Color("1c1216"), "water": Color("e0480e"), "foam": Color("ffd23c"), "boss": "giant", "dream": Color(1.3, 1.5, 1.9, 0.6), "spikes": ["lavaspikes", 0.26, 6.0], "crate": "boulder", "drop": "rock"}}

func _ready() -> void:
	if not allowed():                                                   # opened directly, or a locked world: never playable
		set_physics_process(false); set_process(false)
		if is_instance_valid(Game.host): refused.call_deferred()
		return
	d = data(); style = LOOKS[world]
	width = d.length * TILE
	backdrop = preload("res://scripts/backdrop.gd").new()
	add_child(backdrop); backdrop.setup(world, number, d.get("art", ""))
	build_water(); build_scenery(); build_walls(); build_ground(); build_things(); build_tide()
	fx = preload("res://scripts/fx.gd").new()
	player = Player.new(); player.level = self
	player.position = at(d.start[0], d.start[1])
	checkpoint = player.position
	add_child(player)
	for e in d.enemies: spawn(e[0], at(e[1], e[2]))
	add_child(fx)
	if d.has("arena"): build_boss()
	build_bubble()
	cam = Camera2D.new()
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE
	cam.limit_left = 0; cam.limit_right = int(width); cam.limit_bottom = 720
	add_child(cam); cam.make_current()
	cam_at = Vector2(player.position.x, 360)
	hud = new_hud(); hud.level = self
	add_child(hud)
	Sfx.song(world); Sfx.ambience({"pulau": "sea", "gunung": "volcano"}.get(world, ""))
	hud_dirty()

## boss_arena.gd, time_run.gd and survival.gd change these.
func allowed() -> bool: return Worlds.can_enter(world, number)
func refused() -> void: Game.show_map(world)
func title() -> String: return Loc.t("l_%s%d" % [world, number])
func data() -> Dictionary: return LevelData.L[world + str(number)]
func new_hud() -> CanvasLayer: return SCORE_SCRIPT.new()
func boss_hits(n: int) -> int: return n

func at(x: float, h: float) -> Vector2: return Vector2(x * TILE, BASE - h * TILE)
func pic(n: String) -> Texture2D:
	if not pics.has(n): pics[n] = load("res://assets/%s.png" % n)
	return pics[n]
func put(n: String, pos: Vector2, size: float, z := 0, feet := true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = pic(n); s.scale = Vector2.ONE * size; s.position = pos; s.z_index = z
	if feet: s.offset.y = -s.texture.get_height() / 2.0
	add_child(s)
	return s

# ------------------------------------------------------------------ building
func build_ground() -> void:
	var tex := pic("world/ground_" + world)
	var parts: Array = d.ground.duplicate()
	var deep: Color = style.deep; var out := 99.0 if d.has("joined") else -99.0      # survival.gd: more floor follows on both sides
	for i in parts.size():
		var g: Array = parts[i]
		var top: float = BASE - g[2] * TILE
		var r := Rect2(g[0] * TILE, top, (g[1] - g[0]) * TILE, 1000.0 - top)
		solids.append(r)
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new(); var box := RectangleShape2D.new()
		box.size = r.size; cs.shape = box; cs.position = r.get_center()
		body.add_child(cs); add_child(body)
		for q in d.get("secrets", []):
			if q[0] == g[0]: hollow(g, q, body, tex); break
		if body.get_child_count() > 1: continue
		var s := Sprite2D.new()
		s.texture = tex; s.centered = false; s.region_enabled = true
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_rect = Rect2(r.position.x, 0, r.size.x, tex.get_height())
		s.position = Vector2(r.position.x, top - GROUND_TOP); s.z_index = 1
		add_child(s)
		if top + tex.get_height() - GROUND_TOP < 760.0:
			var c := ColorRect.new(); c.color = deep; c.position = Vector2(r.position.x, top + tex.get_height() - GROUND_TOP); c.size = Vector2(r.size.x, 400); c.z_index = 1; add_child(c)
		# dark painted edge wherever a side of the floor can be seen
		var lo: float = parts[i - 1][2] if i > 0 and parts[i - 1][1] == g[0] else (out if i == 0 else -99.0)
		var ro: float = parts[i + 1][2] if i + 1 < parts.size() and parts[i + 1][0] == g[1] else (out if i == parts.size() - 1 else -99.0)
		for side in [[r.position.x, lo, 1.0], [r.end.x, ro, -1.0]]:
			if side[1] >= g[2] or (side[0] <= 0.0 or side[0] >= width): continue
			var bottom := minf(BASE - side[1] * TILE, 900.0)
			var line := Line2D.new()
			line.points = [Vector2(side[0] + side[2] * 2, top), Vector2(side[0] + side[2] * 2, bottom)]
			line.width = 5; line.default_color = style.edge; line.z_index = 1
			add_child(line)
			var sh := Polygon2D.new()
			sh.polygon = [Vector2(side[0], top + 34), Vector2(side[0] + side[2] * 26, top + 34), Vector2(side[0] + side[2] * 26, bottom), Vector2(side[0], bottom)]
			sh.vertex_colors = [Color(0, 0, 0, 0.30), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.30)]; sh.z_index = 1
			add_child(sh)
	for c in d.crates:
		var p := at(c[0], c[1])
		var r := Rect2(p.x, p.y - TILE, TILE, TILE)
		solids.append(r)
		var body := StaticBody2D.new(); var cs := CollisionShape2D.new(); var box := RectangleShape2D.new()
		box.size = r.size; cs.shape = box; cs.position = r.get_center()
		body.add_child(cs); add_child(body)
		var box_pic: String = "world/" + style.get("crate", "crate"); put(box_pic, p + Vector2(TILE / 2, 2), 66.0 / pic(box_pic).get_width(), 0)

func build_walls() -> void:                                          # the invisible ends of the level
	for w in [[-20.0], [width + 20.0]]:
		var body := StaticBody2D.new(); var cs := CollisionShape2D.new(); var box := RectangleShape2D.new()
		box.size = Vector2(40, 4000); cs.shape = box; cs.position = Vector2(w[0], -600)
		body.add_child(cs); add_child(body)

## A hidden passage in a hill: [left edge of the hill, end of the passage, floor h]. The wall in front looks solid and
## fades when Bimo walks into it. Passage up to the end of the hill = a tunnel, shorter = a dead end.
func hollow(g: Array, q: Array, body: StaticBody2D, tex: Texture2D) -> void:
	var top: float = BASE - g[2] * TILE; var floor_at: float = BASE - q[2] * TILE; var roof := top + 0.4 * TILE; var up := top - GROUND_TOP
	var x0: float = g[0] * TILE; var x1: float = q[1] * TILE; var end: float = g[1] * TILE
	body.get_child(0).free()
	for b in [Rect2(x0, top, end - x0, roof - top), Rect2(x0, floor_at, end - x0, 1000.0 - floor_at), Rect2(x1, top, end - x1, floor_at - top)]:
		if b.size.x < 1.0: continue
		var cs := CollisionShape2D.new(); var box := RectangleShape2D.new(); box.size = b.size; cs.shape = box; cs.position = b.get_center(); body.add_child(cs)
	for part in [[roof, 96.0, floor_at - roof + 2, -1, Color(0.36, 0.33, 0.36)], [up + (floor_at - top), 0.0, GROUND_TOP, 1, Color(0.62, 0.6, 0.62)]]:      # inside: a dark wall and the floor
		var s := Sprite2D.new(); s.texture = tex; s.centered = false; s.region_enabled = true; s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; s.modulate = part[4]; s.z_index = part[3]
		s.region_rect = Rect2(x0, part[1], x1 - x0, part[2]); s.position = Vector2(x0, part[0]); add_child(s)
	var cover := Node2D.new(); cover.z_index = 5; add_child(cover)
	for part in [[x0, end, up, roof, self], [x0, x1, roof, floor_at, cover], [x1, end, roof, floor_at, self], [x0, end, floor_at, up + tex.get_height(), self]]:
		if part[1] - part[0] < 1.0: continue
		var s := Sprite2D.new(); s.texture = tex; s.centered = false; s.region_enabled = true; s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_rect = Rect2(part[0], part[2] - up, part[1] - part[0], part[3] - part[2]); s.position = Vector2(part[0], part[2]); s.z_index = 1 if part[4] == self else 0
		part[4].add_child(s)
	if up + tex.get_height() < 760.0:
		var c := ColorRect.new(); c.color = style.deep; c.position = Vector2(x0, up + tex.get_height()); c.size = Vector2(end - x0, 400); c.z_index = 1; add_child(c)
	for side in ([[x0, 1.0], [end, -1.0]] if x1 >= end else [[x0, 1.0]]):
		var line := Line2D.new(); line.points = [Vector2(side[0] + side[1] * 2, top), Vector2(side[0] + side[1] * 2, floor_at)]; line.width = 5; line.default_color = style.edge; cover.add_child(line)
		var sh := Polygon2D.new(); sh.polygon = [Vector2(side[0], top + 34), Vector2(side[0] + side[1] * 26, top + 34), Vector2(side[0] + side[1] * 26, floor_at), Vector2(side[0], floor_at)]
		sh.vertex_colors = [Color(0, 0, 0, 0.30), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.30)]; cover.add_child(sh)
	if x1 < end:                                                         # the other side of the hill
		var i: int = d.ground.find(g); var ro: float = d.ground[i + 1][2] if i + 1 < d.ground.size() and d.ground[i + 1][0] == g[1] else -99.0
		if ro < g[2]:
			var line := Line2D.new(); line.points = [Vector2(end - 2, top), Vector2(end - 2, minf(BASE - ro * TILE, 900.0))]; line.width = 5; line.default_color = style.edge; line.z_index = 1; add_child(line)
	secrets.append({"room": Rect2(x0, roof, x1 - x0, floor_at - roof), "cover": cover, "found": false})
	for i in 5:
		var p := Vector2(x0 + (1.4 + i * 0.75) * TILE, floor_at - 0.75 * TILE)
		items.append({"kind": "coin", "pos": p, "node": put("ui/coin", p, 0.36, 2, false), "reach": 44.0})

func run_secrets(delta: float) -> void:
	for q in secrets:
		var inside: bool = q.room.intersects(player.box())
		q.cover.modulate.a = move_toward(q.cover.modulate.a, 0.0 if inside else 1.0, delta * 5.0)
		if inside and not q.found: q.found = true; Sfx.play("chest"); fx.text(player.position + Vector2(0, -110), Loc.t("secret"))

func platform(p: Array, moving: bool) -> Dictionary:
	var body: PhysicsBody2D = AnimatableBody2D.new() if moving else StaticBody2D.new()
	var w: float = p[2] * TILE
	body.position = at(p[0], p[1]) + Vector2(w / 2, 0)
	var cs := CollisionShape2D.new(); var box := RectangleShape2D.new()
	box.size = Vector2(w - 10, 16); cs.shape = box; cs.position.y = 8
	cs.one_way_collision = true; cs.one_way_collision_margin = 6
	body.add_child(cs)
	var s := Sprite2D.new()
	s.texture = pic("world/" + p[3]); s.scale = Vector2.ONE * (w / s.texture.get_width())
	s.offset.y = s.texture.get_height() / 2.0 - {"p_bamboo": 22.0, "p_wood": 9.0, "p_awning": 3.0, "p_shelf": 8.0, "p_moss": 13.0, "p_stone": 11.0, "p_stone2": 13.0, "p_grass": 5.0, "p_boat": 26.0, "p_drift": 34.0, "p_sand": 18.0, "p_leaf": 34.0, "p_basalt": 15.0, "p_lava": 20.0, "p_carved": 11.0, "p_grate": 46.0, "p_raft": 26.0, "p_dock": 34.0, "p_reef": 20.0, "p_table": 20.0, "p_magma": 16.0, "p_hex": 22.0, "p_mine": 20.0, "p_ash": 16.0}[p[3]]
	body.add_child(s)
	add_child(body)
	return {"body": body, "shape": cs, "sprite": s}

func build_things() -> void:
	for p in d.plats:
		var q := platform(p, p.size() > 4)
		if p.size() > 4:
			q.from = q.body.position; q.move = Vector2(p[4], -p[5]) * TILE; q.time = float(p[6]); movers.append(q)
	for p in d.sleepers:
		var q := platform(p, false)
		q.awake = 0.0; q.shape.disabled = true; q.sprite.modulate = style.get("dream", Color(0.6, 0.75, 1.0, 0.34)); sleepers.append(q)
	for p in d.get("crumbs", []):
		var q := platform(p, false); q.t = -1.0; q.sprite.modulate = Color(1.0, 0.86, 0.72); q.home = q.sprite.position; crumbs.append(q)
	for c in d.get("drops", []):
		var p := at(c[0], c[1])
		var sh := put("ui/coin", p + Vector2(0, 2), 0.7, 1, false); sh.modulate = Color(0, 0, 0, 0); sh.scale = Vector2(0.7, 0.12)
		var s := Sprite2D.new(); var k: String = "stalactite" if d.get("art", "") == "gua" else style.get("drop", "durian"); var one := k in ["coconut", "stalactite"]; s.texture = pic("world/" + k) if one else Enemy.TEX[k]; s.hframes = 1 if one else 4; s.scale = Vector2.ONE * {"coconut": 0.9, "stalactite": 0.3}.get(k, 0.36); s.visible = false; s.z_index = 2; add_child(s)
		drops.append({"x": p.x, "floor": p.y, "every": c[2], "t": fmod(c[0] * 0.37, c[2]), "sprite": s, "shadow": sh, "y": 0.0, "v": 0.0})
	for c in d.coins:
		for i in c[2]:
			var p := at(c[0] + i, c[1])
			if c[3] == "arc": p.y -= sin(PI * (i + 0.5) / c[2]) * 46.0
			elif c[3] == "up": p = at(c[0], c[1] + i)
			var s := put("ui/coin", p, 0.36, 2, false)
			items.append({"kind": "coin", "pos": p, "node": s, "reach": 40.0})
	var bit := 1
	for c in d.chests:
		var p := at(c[0], c[1])
		items.append({"kind": "chest", "pos": p + Vector2(0, -28), "node": put("ui/chest", p + Vector2(0, 3), 0.5, 2), "reach": 50.0, "bit": bit}); bit *= 2
	for c in d.powers:
		var p := at(c[1], c[2])
		var glow := put("ui/coin", p, 0.7, 1, false); glow.self_modulate = Color(1, 1, 0.7, 0.18)
		items.append({"kind": c[0], "pos": p, "node": put("ui/" + c[0], p, {"sambal": 0.46, "spring": 0.44, "heart": 0.5}[c[0]], 2, false), "reach": 52.0, "glow": glow})
	for c in d.checks:
		var p := at(c[0], c[1])
		flags.append({"pos": p, "on": false, "sprite": put("world/pole", p + Vector2(0, 4), 0.42, 0)})
	for c in d.spikes:
		var n := maxi(1, int(round(c[2] / 0.8))); var p := at(c[0], c[1])
		var sp: Array = style.get("spikes", ["spikes", 0.27, 6.0])
		for i in n: put("world/" + sp[0], p + Vector2((i + 0.5) * c[2] * TILE / n, sp[2]), sp[1], 0)
		spikes.append(Rect2(p.x + 8, p.y - 34, c[2] * TILE - 16, 34))
	for c in d.bounce:
		var p := at(c[0], c[1])
		var mu: Array = style.get("bounce", ["mushroom", 0.56])
		mushrooms.append({"pos": p, "sprite": put("world/" + mu[0], p + Vector2(0, 5), mu[1], 0), "t": 0.0, "size": mu[1]})
	for c in d.signs:
		var p := at(c[0], c[1])
		put("world/sign", p + Vector2(0, 5), 0.42, -1); signs.append({"pos": p, "key": c[2]})
	if not d.gate.is_empty():
		gate = at(d.gate[0], d.gate[1])
		put("world/gate", gate + Vector2(0, 6), 0.62, 0)

func build_scenery() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 76 + world.length() + number * 31 - 30 + (400 if world in ["pulau", "gunung"] else 0) + int(d.get("seed", 0))
	var bag: Array = []
	for k in LevelData.DECO.get(d.get("art", ""), LevelData.DECO[world]):
		for i in k[2]: bag.append(k)
	var busy: Array = []
	for list in ["checks", "signs", "bounce", "spikes"]:
		for c in d[list]: busy.append(c[0])
	for c in d.get("crates", []): busy.append(c[0] + 0.5)
	for c in d.get("geysers", []): busy.append(c[0] - 0.6); busy.append(c[0] + 0.6)
	if not d.gate.is_empty(): busy.append(d.gate[0] - 1.0); busy.append(d.gate[0] + 1.5)
	var last := ""
	for g in d.ground:
		var x: float = g[0] + 1.2 + rng.randf() * 1.4
		while x < g[1] - 1.2:
			var k: Array = bag[rng.randi() % bag.size()]
			var free: bool = k[0] != last
			for b in busy: free = free and absf(b - x) > 1.7
			if free:
				last = k[0]
				var size: float = k[1] * rng.randf_range(0.9, 1.1)
				var s := put("world/" + k[0], at(x, g[2]) + Vector2(0, 7), size, -1)
				s.flip_h = rng.randf() < 0.5 and not k[0] in ["cart", "boat"]
				if s.texture.get_width() * size / 2.0 > minf(x - g[0], g[1] - x) * TILE + 30.0: s.queue_free()
			x += rng.randf_range(2.1, 4.2)
	if world == "pasar":
		for i in int(d.length / 13):
			put("world/flags" if i % 2 == 0 else "world/lantern", Vector2((i * 13 + 7) * TILE, 150 + (i % 3) * 34), 0.8 if i % 2 == 0 else 0.5, -2, false)

func build_water() -> void:
	for i in d.ground.size() - 1:
		if d.ground[i + 1][0] > d.ground[i][1]: pits.append([d.ground[i][1] * TILE - 4, d.ground[i + 1][0] * TILE + 4])
	if has_node("Water"): return
	var w := Node2D.new(); w.name = "Water"; w.z_index = 0
	w.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	w.draw.connect(_draw_water.bind(w))
	add_child(w)

func _draw_water(w: Node2D) -> void:
	var tint: Array = [style.water, style.foam]
	var half := get_viewport_rect().size.x / 2 + 60
	for p in pits:
		if p[1] < cam_at.x - half or p[0] > cam_at.x + half: continue
		for layer in 2:
			var pts := PackedVector2Array()
			var x: float = p[0]
			while x < p[1] + 18.0:
				var px := minf(x, p[1])
				pts.append(Vector2(px, sea + layer * 9 + sin(px * 0.028 + clock * (2.0 + layer)) * 5.0)); x += 18.0
			var edge := pts.duplicate()
			pts.append(Vector2(p[1], 1100)); pts.append(Vector2(p[0], 1100))
			w.draw_colored_polygon(pts, tint[0].darkened(layer * 0.12))
			if layer == 0: w.draw_polyline(edge, tint[1], 5.0)

func build_boss() -> void:
	boss = Boss.new(); boss.level = self; boss.kind = style.boss
	boss.left = d.arena[0] * TILE; boss.right = d.arena[1] * TILE; boss.floor_y = BASE - d.arena[2] * TILE
	boss.position = Vector2(boss.right - 330, boss.floor_y)
	add_child(boss)

func build_bubble() -> void:
	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", UiKit.paper())
	bubble.z_index = 30; bubble.visible = false
	bubble.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	bubble_text = UiKit.label("", 21, Color("4a2a12"), 0)
	bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_text.custom_minimum_size.x = 330
	bubble.add_child(bubble_text); add_child(bubble)

## The stretch of floor around a point that has no wall, edge or spikes.
func patrol(p: Vector2) -> Vector2:
	var l := -INF; var r := INF
	for s in solids:
		if s.position.y > p.y - 2 and s.position.y < p.y + 2 and s.position.x <= p.x and s.end.x >= p.x: l = maxf(l, s.position.x); r = minf(r, s.end.x)
	for s in solids:
		if s.position.y < p.y - 4 and s.end.y > p.y - 4:        # a wall or a crate standing on this floor
			if s.end.x <= p.x: l = maxf(l, s.end.x)
			elif s.position.x >= p.x: r = minf(r, s.position.x)
	for s in spikes:
		if absf(s.end.y - p.y) < 8:
			if s.end.x <= p.x: l = maxf(l, s.end.x)
			elif s.position.x >= p.x: r = minf(r, s.position.x)
	return Vector2(l, r)

func spawn(kind: String, p: Vector2) -> Enemy:
	var e := Enemy.new()
	e.kind = kind; e.level = self; e.position = p
	if kind == "bat" or kind == "fish": e.left = p.x - 380; e.right = p.x + 380; add_child(e); enemies.append(e); return e
	var zone := patrol(p); var pad: float = Enemy.INFO[kind].w + 6
	e.left = maxf(zone.x + pad, p.x - 420); e.right = minf(zone.y - pad, p.x + 420)
	add_child(e); enemies.append(e)
	return e

## Is there a platform right above, so that a bat can hang there?
func roof_over(p: Vector2) -> bool:
	for q in d.plats: if q.size() < 5 and p.x > q[0] * TILE and p.x < (q[0] + q[2]) * TILE and absf(BASE - q[1] * TILE + 108.0 - p.y) < 20.0: return true
	return false

# ------------------------------------------------------------------ tide and geysers
const TIDE := 15.0                     # low 0 - 5.5 · rising - 7.5 · high - 12 · falling - 14
func has_tide() -> bool: return d.has("tide")
func tide_at(t: float) -> float:       # 0 = low water, 1 = high water
	var c := fmod(t, TIDE)
	return smoothstep(5.5, 7.5, c) - smoothstep(12.0, 14.0, c)
func tide_turns_in() -> float:         # seconds until the water starts to rise
	return fposmod(5.5 - fmod(clock, TIDE), TIDE)
func build_tide() -> void:
	for c in d.get("geysers", []):
		var p := at(c[0], c[1]); geysers.append({"x": p.x, "y": p.y, "every": c[2], "t": fmod(c[0] * 0.53, c[2] * 0.6), "big": 0.0})
	if not geysers.is_empty():
		steam = Node2D.new(); steam.z_index = 2; steam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		steam.draw.connect(_draw_geysers); add_child(steam)
	if not has_tide(): return
	sea = BASE - d.tide[0] * TILE
	for p in d.get("floats", []): var q := platform([p[0], d.tide[0] + 0.5, p[2], p[3]], true); floats.append(q)
	for p in d.get("reefs", []): reefs.append(platform(p, false))

func run_tide() -> void:
	if not has_tide(): return
	var k := tide_at(clock); var c := fmod(clock, TIDE)
	sea = lerpf(BASE - d.tide[0] * TILE, BASE - d.tide[1] * TILE, k)
	for i in floats.size(): floats[i].body.position.y = sea - 0.5 * TILE + sin(clock * 2.0 + i) * 2.0
	for q in reefs:
		var under: bool = sea < q.body.position.y - 6.0
		if q.shape.disabled != under: q.shape.set_deferred("disabled", under)
		q.sprite.modulate = Color(0.45, 0.8, 0.95, 0.4) if under else (Color(0.7, 0.92, 1.0) if c > 3.9 and c < 7.5 and fmod(c, 0.3) > 0.15 else Color.WHITE)
	for turn in [[3.9, "tide_up"], [10.8, "tide_down"]]:                # 1.6 s before the water moves
		if c >= turn[0] and c - get_physics_process_delta_time() < turn[0] and near_water(): Sfx.play("tide"); fx.text(player.position + Vector2(0, -130), Loc.t(turn[1]))
	if player.alive() and not over and player.position.y > sea + 50.0:
		for p in pits: if player.position.x > p[0] and player.position.x < p[1]: fell(); break
func near_water() -> bool:
	for p in pits: if player.position.x > p[0] - 700 and player.position.x < p[1] + 200: return true
	return false

const WARN := 1.0                      # it bubbles this long, then
const BLOW := 1.0                      # it erupts this long
const REACH := 4.4 * 64.0
func geyser_soon(g: Dictionary, ahead := 0.0) -> bool: return g.t + ahead > g.every - WARN
func run_geysers(delta: float) -> void:
	for g in geysers:
		if absf(g.x - player.position.x) > 1100.0: continue
		var old: float = g.t; g.t += delta
		var near: bool = absf(g.x - player.position.x) < 620.0
		if g.t > g.every - WARN and old <= g.every - WARN and near: Sfx.play("bubble")
		if g.t > g.every and old <= g.every:
			fx.burst(Vector2(g.x, g.y - 30), Color("ffb03a"), 12)
			if near: Sfx.play("geyser")
		if g.t > g.every - WARN and g.t < g.every and fmod(g.t, 0.09) < delta: fx.flame(Vector2(g.x + randf_range(-14, 14), g.y - 16))
		var on := clampf((g.t - g.every) * 7.0, 0.0, 1.0) * clampf((g.every + BLOW - g.t) * 5.0, 0.0, 1.0)
		g.big = on
		if on > 0.5 and Rect2(g.x - 17, g.y - REACH * on, 34, REACH * on).intersects(player.box()): player.hurt(g.x)
		if g.t > g.every + BLOW: g.t = 0.0
	if steam != null: steam.queue_redraw()

func _draw_geysers() -> void:
	var vent := pic("world/vent"); var lava := pic("world/lavacolumn")
	var vs := Vector2(vent.get_size()) * 0.42; var wide := 74.0; var head := lava.get_height() * 0.30; var foot := lava.get_height() * 0.27; var k := wide / lava.get_width()
	for g in geysers:
		if absf(g.x - cam_at.x) > 900.0: continue
		var hot := clampf((g.t - g.every + WARN) / WARN, 0.0, 1.0); var o := Vector2(g.x, g.y)
		if g.y < sea:                                                     # the vent glows brighter before it erupts
			var glow := 0.8 + 0.7 * hot
			steam.draw_texture_rect(vent, Rect2(o + Vector2(-vs.x / 2, -vs.y + 9), vs), false, Color(glow, glow, glow))
		var h: float = REACH * g.big
		if h < 60.0: continue
		var wob := sin(clock * 24.0) * 2.0; var up := head * k; var low := foot * k      # crown and foot keep their shape, the middle is stretched
		var base := o + Vector2(0, -14 if g.y < sea else 0)
		steam.draw_texture_rect_region(lava, Rect2(base + Vector2(-wide / 2, -h + 14 + up * 0.7), Vector2(wide, h - 14 - up * 0.7 - low)), Rect2(0, head, lava.get_width(), lava.get_height() - head - foot))
		steam.draw_texture_rect_region(lava, Rect2(base + Vector2(-wide / 2 + wob, -low), Vector2(wide, low)), Rect2(0, lava.get_height() - foot, lava.get_width(), foot))
		steam.draw_texture_rect_region(lava, Rect2(base + Vector2(-wide / 2 - wob, -h + 14 - up * 0.3 + wob), Vector2(wide, up)), Rect2(0, 0, lava.get_width(), head))

func shoot(kind: String, pos: Vector2, vel: Vector2, g: float, land := INF) -> void:
	var s := Sprite2D.new(); s.z_index = 3; s.position = pos
	if kind == "coconut": s.texture = pic("world/coconut")
	else: s.texture = Enemy.TEX.rock; s.hframes = 4; s.frame = 3 if kind == "fire" else 1; s.scale = Vector2.ONE * (0.44 if kind == "fire" else 0.30)
	if kind == "fire": s.flip_h = vel.x < 0
	add_child(s)
	var q := {"kind": kind, "pos": pos, "vel": vel, "g": g, "land": land, "life": 2.6, "sprite": s, "shadow": null}
	if land != INF:                                                    # the shadow shows where it comes down
		var a := (-vel.y + sqrt(vel.y * vel.y + 2.0 * g * (land - pos.y))) / g
		q.life = a + 0.2; q.air = a
		var sh := put("ui/coin", Vector2(pos.x + vel.x * a, land + 2), 0.7, 1, false); sh.modulate = Color(0, 0, 0, 0.12); sh.scale = Vector2(0.25, 0.12); q.shadow = sh
	shots.append(q)

func run_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var q: Dictionary = shots[i]
		q.vel.y += q.g * delta; q.pos += q.vel * delta; q.life -= delta
		q.sprite.position = q.pos
		if q.kind == "fire": q.sprite.scale = Vector2.ONE * (0.44 + 0.03 * sin(clock * 30.0))
		else: q.sprite.rotation += 6.0 * delta * (1.0 if q.vel.x >= 0 else -1.0)
		if q.shadow != null: var k := clampf(1.0 - (q.life - 0.2) / q.air, 0.0, 1.0); q.shadow.modulate.a = 0.15 + 0.35 * k; q.shadow.scale.x = 0.3 + 0.4 * k
		var hit := false
		if Rect2(q.pos - Vector2(19, 15), Vector2(38, 30)).intersects(player.box()) and player.alive() and not over: player.hurt(q.pos.x - q.vel.x * 0.1); hit = true
		if q.kind == "fire": for r in solids: hit = hit or r.has_point(q.pos)
		if hit or q.life <= 0.0 or q.pos.y >= q.land - 12.0:
			fx.burst(q.pos, Color("a8683a") if q.kind == "coconut" else Color("ff8a2a"), 9)
			if q.kind != "fire": Sfx.play("stomp", 0.7)
			clear_shot(q); shots.remove_at(i)
func clear_shot(q: Dictionary) -> void:
	q.sprite.queue_free()
	if q.shadow != null: q.shadow.queue_free()

func drop_durian(x: float, dir: float) -> void:
	var e := spawn("durian", Vector2(x, boss.floor_y))
	e.left = boss.left + 20; e.right = boss.right - 20; e.dir = dir; e.awake = true; e.one_way = true; e.speed = 250

## Half way through the fight a heart lands in the arena.
func drop_heart() -> void:
	var p := Vector2((boss.left + boss.right) / 2, boss.floor_y - 45)
	var glow := put("ui/coin", p, 0.7, 1, false); glow.self_modulate = Color(1, 1, 0.7, 0.18)
	items.append({"kind": "heart", "pos": p, "node": put("ui/heart", p, 0.5, 2, false), "reach": 52.0, "glow": glow}); fx.burst(p, Color("ff5a5a"), 12)

func safe_ground(p: Vector2) -> bool:
	for s in solids:
		if absf(s.position.y - p.y) < 3 and p.x > s.position.x + 40 and p.x < s.end.x - 40:
			for k in spikes: if k.grow(60).has_point(p): return false
			return true
	return false

# ------------------------------------------------------------------ playing
func _physics_process(delta: float) -> void:
	clock += delta
	for m in movers:
		m.body.position = m.from + m.move * (0.5 - 0.5 * cos(TAU * clock / m.time))
	for s in sleepers:
		if s.awake > 0.0:
			s.awake -= delta
			s.sprite.modulate = Color.WHITE if s.awake > 2.0 or fmod(s.awake, 0.3) > 0.15 else Color(0.7, 0.85, 1.0, 0.5)
			if s.awake <= 0.0: s.shape.set_deferred("disabled", true); s.sprite.modulate = style.get("dream", Color(0.6, 0.75, 1.0, 0.34))
	run_crumbs(delta); run_drops(delta); run_shots(delta); run_tide(); run_geysers(delta); run_secrets(delta)
	enemies = enemies.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())
	if over: return
	var p: Vector2 = player.position
	var chest := p + Vector2(0, -48)
	if player.alive():
		for i in range(items.size() - 1, -1, -1):
			var it: Dictionary = items[i]
			if absf(it.pos.x - chest.x) < it.reach and absf(it.pos.y - chest.y) < it.reach + 24.0: take(it); items.remove_at(i)
		for f in flags:
			if not f.on and absf(f.pos.x - p.x) < 34 and p.y < f.pos.y + 40 and p.y > f.pos.y - 420: reach_flag(f)      # jumping over it counts too
		for s in spikes:
			if s.intersects(player.box()): player.hurt(p.x + player.facing * 10)
		for m in mushrooms:
			if player.velocity.y >= 0 and absf(m.pos.x - p.x) < 52 and p.y > m.pos.y - 62 and p.y < m.pos.y + 6:
				player.bounce(Player.MUSHROOM); m.t = 0.35; Sfx.play("boing", 1.3); fx.leaf(m.pos + Vector2(0, -60))
		if gate != Vector2.INF and p.x > gate.x - 10 and absf(p.y - gate.y) < 150: win()
		if boss != null and boss.state == "sleep" and p.x > boss.left + 150: start_boss()
		if gem != null and gem_at.distance_to(chest) < 70: take_gem()
	if boss != null and boss.state != "sleep" and boss.state != "beaten":
		player.position.x = clampf(player.position.x, boss.left + 30, boss.right - 30)

func run_crumbs(delta: float) -> void:
	for q in crumbs:
		if q.t < 0.0:
			if player.is_on_floor() and absf(player.position.y - q.body.position.y) < 5 and absf(player.position.x - q.body.position.x) < q.shape.shape.size.x / 2 + Player.HALF_W: q.t = 0.0; Sfx.play("land", 0.7)
			continue
		q.t += delta
		if q.t < 0.75: q.sprite.position = q.home + Vector2(sin(q.t * 70.0) * 2.5, 0)
		elif q.t < 3.2:
			if not q.shape.disabled: q.shape.set_deferred("disabled", true); fx.dust(q.body.position, 5)
			q.sprite.position.y = q.home.y + 900.0 * (q.t - 0.75) * (q.t - 0.75); q.sprite.modulate.a = maxf(0.0, 1.0 - (q.t - 0.75) * 1.6)
		else:                                                          # back again, never under a waiting Bimo's nose for long
			q.t = -1.0; q.shape.set_deferred("disabled", false); q.sprite.position = q.home; q.sprite.modulate.a = 1.0; q.sprite.reset_physics_interpolation()

func run_drops(delta: float) -> void:
	for q in drops:
		if absf(q.x - player.position.x) > 900.0 and not q.sprite.visible: continue
		q.t += delta
		if not q.sprite.visible:
			var warn := clampf((q.t - q.every + 0.7) / 0.7, 0.0, 1.0)     # the shadow grows first
			q.shadow.modulate.a = 0.45 * warn; q.shadow.scale.x = 0.25 + 0.45 * warn
			if fmod(q.t, 0.2) < delta and warn > 0.0: fx.leaf(Vector2(q.x + randf_range(-30, 30), q.floor - 470)) if world != "gunung" else fx.flame(Vector2(q.x + randf_range(-20, 20), q.floor - 470))
			if q.t >= q.every: q.y = q.floor - 620.0; q.v = 0.0; q.sprite.visible = true; q.sprite.position = Vector2(q.x, q.y); q.sprite.reset_physics_interpolation()
			continue
		q.v = minf(q.v + 1500.0 * delta, 900.0); q.y += q.v * delta; q.sprite.rotation += 3.0 * delta
		q.sprite.position = Vector2(q.x, q.y - 28.0)
		if Rect2(q.x - 24, q.y - 54, 48, 50).intersects(player.box()): player.hurt(q.x)
		if q.y >= q.floor:
			q.sprite.visible = false; q.shadow.modulate.a = 0.0; q.t = 0.0
			fx.burst(Vector2(q.x, q.floor - 14), Color("d8c84a"), 9); if absf(q.x - player.position.x) < 700.0: Sfx.play("stomp", 0.7)

func take(it: Dictionary) -> void:
	match it.kind:
		"coin": add_coins(1); Sfx.play("coin", 1.0 + 0.03 * (coins % 5)); fx.burst(it.pos, Color("ffe27a"), 6)
		"chest":
			treasures |= it.bit; Daily.note("chest")
			it.node.texture = pic("ui/chest_open"); it.node.offset.y = -it.node.texture.get_height() / 2.0
			Sfx.play("chest"); fx.burst(it.pos, Color("ffd83d"), 20); fx.text(it.pos + Vector2(0, -50), Loc.t("treasure") + (" +10" if int(Save.level(world, number).treasures) & it.bit == 0 else ""))
			if int(Save.level(world, number).treasures) & it.bit == 0: bonus += 10
			hud_dirty(); return
		"heart":
			if player.hearts < 3: player.hearts += 1
			else: lives += 1; fx.text(it.pos + Vector2(0, -40), Loc.t("extra"))
			Sfx.play("heart"); fx.burst(it.pos, Color("ff5a5a"), 14)
		_:
			player.give_power(it.kind); Sfx.play("power")
			fx.burst(it.pos, Color("ff8a3d") if it.kind == "sambal" else Color("7ed957"), 18); fx.text(it.pos + Vector2(0, -40), Loc.t(it.kind))
	if it.has("glow"): it.glow.queue_free()
	it.node.queue_free(); hud_dirty()

func add_coins(n: int) -> void:
	var before := coins / 50
	coins += n; Daily.note("coins", n)
	if coins / 50 > before:
		lives += 1; Sfx.play("heart"); fx.text(player.position + Vector2(0, -120), Loc.t("extra"))
	hud_dirty()

func reach_flag(f: Dictionary) -> void:
	f.on = true; checkpoint = f.pos
	f.sprite.texture = pic("world/pole_flag"); f.sprite.offset = Vector2(66, -f.sprite.texture.get_height() / 2.0)
	Sfx.play("checkpoint"); fx.text(f.pos + Vector2(0, -170), Loc.t("checkpoint")); fx.burst(f.pos + Vector2(30, -130), Color.WHITE, 12)

func shockwave(from: Vector2) -> void:
	fx.ring(from)
	for e in enemies:
		if is_instance_valid(e) and e.position.distance_to(from) < 300: e.stunned()
	for s in sleepers:
		if absf(s.body.position.x - from.x) < 900:
			s.awake = 9.0; s.shape.set_deferred("disabled", false); fx.burst(s.body.position, Color("fff3c0"), 10)

func fell() -> void:
	if over or player.mode != "play": return
	Sfx.play("splash"); fx.burst(Vector2(player.position.x, sea + 6), Color("bff0ff"), 16)
	player.hearts -= 1; hearts_lost += 1; hud_dirty()
	if player.hearts <= 0: lost_life(); return
	player.place(player.safe_spot); player.safe = Player.SAFE_TIME

func lost_life() -> void:
	if player.mode != "play": return
	player.set_mode("ko"); Sfx.play("ko"); lives -= 1; hud_dirty()
	await get_tree().create_timer(1.3, false).timeout
	if over: return
	if lives <= 0:
		over = true; banked += Save.bank(world, number, coins); Sfx.song(""); Sfx.play("lose"); hud.show_game_over(); return
	come_back()
## One more life after the last one, from the last flag. Coins and treasures of the run stay.
func go_on() -> void:
	if continued or not over or lives > 0: return
	continued = true; over = false; lives = 1; Sfx.song(world); Sfx.play("heart"); come_back()
func come_back() -> void:
	player.hearts = 3; player.place(checkpoint); player.set_mode("play"); player.safe = Player.SAFE_TIME; player.safe_spot = checkpoint
	if boss != null and boss.state != "beaten":                  # he walks back to his place
		var old := boss
		for q in shots: clear_shot(q)
		shots.clear()
		build_boss(); boss.hp = old.hp; old.queue_free(); Sfx.song(world)     # the hits that landed still count
		for e in enemies: if is_instance_valid(e) and e.one_way: e.queue_free()
	cam_at = Vector2(player.position.x, clampf(player.position.y - 216, -2000, 360))
	hud_dirty()

func start_boss() -> void:
	boss.wake(); Sfx.song("boss"); hud_dirty()

func boss_beaten() -> void:
	Sfx.song(""); Sfx.play("win"); hud_dirty()
	for q in shots: clear_shot(q)
	shots.clear()
	for e in enemies: if is_instance_valid(e) and e.one_way: e.queue_free()
	Daily.note("boss")
	if not Save.level_done(world, number): bonus += 25
	hud_dirty()
	for i in 4: fx.burst(boss.position + Vector2(randf_range(-80, 80), randf_range(-190, -40)), Color("ffe27a"), 14)
	gem_at = Vector2(clampf(boss.position.x + (260 if boss.position.x < (boss.left + boss.right) / 2 else -260), boss.left + 100, boss.right - 100), boss.floor_y - 60)
	gem = put("ui/gem", boss.position + Vector2(0, -160), 0.62, 5, false)
	create_tween().tween_property(gem, "position", gem_at, 1.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func take_gem() -> void:
	gem.queue_free(); gem = null
	fx.burst(gem_at, Color("7dffb0"), 24); Sfx.play("chest")
	win(true)

func win(with_gem := false) -> void:
	if over: return
	over = true
	if hearts_lost == 0: Save.count("clean")
	earned = Save.finish(world, number, coins, treasures, bonus - 10 * Save.count_bits(treasures & ~int(Save.level(world, number).treasures)), banked)
	new_goals = Goals.check()
	Sfx.song("")
	player.set_mode("gem" if with_gem else "win"); player.safe = 0.0
	if not with_gem: player.velocity.y = -620
	Sfx.play("win")
	for i in 5:
		fx.burst(player.position + Vector2(randf_range(-150, 150), randf_range(-260, -120)), [Color("ff5a48"), Color.WHITE, Color("ffe27a")][i % 3], 14)
		await get_tree().create_timer(0.32, false).timeout
	hud.show_complete(with_gem)

func hud_dirty() -> void:
	if hud != null: hud.refresh()
func shake_camera(n: float) -> void: shake = maxf(shake, n)
func go_back() -> void:
	if hud != null: hud.toggle_pause()

func _process(delta: float) -> void:
	var p: Vector2 = player.prev_pos.lerp(player.position, Engine.get_physics_interpolation_fraction())
	look = lerpf(look, player.facing * 110.0, minf(1.0, delta * 2.2))
	cam_at.x = lerpf(cam_at.x, p.x + look, minf(1.0, delta * 9.0))
	var goal := minf(360.0, p.y - 216.0)
	if has_tide() and p.y > 60.0 and near_water(): goal = 360.0                 # the moving water stays in sight
	if boss != null and boss.state not in ["sleep", "beaten"]: goal = 360.0 - d.arena[2] * TILE * 0.5
	if player.is_on_floor() or p.y - cam_at.y > 190.0 or p.y - cam_at.y < -130.0: cam_at.y = lerpf(cam_at.y, goal, minf(1.0, delta * 5.0))
	shake = maxf(0, shake - delta * 30.0)
	cam.position = cam_at + Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	cam.force_update_scroll()
	backdrop.follow(cam.get_screen_center_position())
	$Water.queue_redraw()
	for it in items:
		if absf(it.pos.x - cam_at.x) > 900: continue
		if it.kind == "coin": it.node.scale.x = 0.36 * cos(clock * 3.2 + it.pos.x * 0.01)
		elif it.kind != "chest": it.node.position.y = it.pos.y + sin(clock * 3.0) * 7.0; it.glow.position.y = it.node.position.y; it.glow.scale = Vector2.ONE * (0.7 + 0.08 * sin(clock * 5.0))
	for m in mushrooms:
		m.t = maxf(0, m.t - delta)
		m.sprite.scale = Vector2(1 + m.t, 1 - m.t) * m.size
	if gem != null: gem.rotation = sin(clock * 2.5) * 0.12
	var near := ""
	for s in signs:
		if absf(s.pos.x - p.x) < 170 and absf(s.pos.y - p.y) < 220:
			near = s.key
			if Loc.touch() and Loc.T.has(near + "_t"): near += "_t"
			bubble_text.text = Loc.t(near); bubble.reset_size()
			bubble.position = Vector2(clampf(s.pos.x - bubble.size.x / 2, 12, width), s.pos.y - 185 - bubble.size.y)
	bubble.visible = near != ""
