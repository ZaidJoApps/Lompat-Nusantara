extends "res://scripts/level.gd"
## Survival Rush: an endless road, put together from SurvivalData.PIECES while Bimo runs, and a giant durian behind him.
## The durian touches him = the run is over at once (one more chance for an ad). Pits, spikes and enemies cost hearts.
const TEX := preload("res://assets/chars/durian_giant.png")
const R := 150.0                         # radius of the durian
const START_X := 9.0
var info: Dictionary
var road := 0.0                          # tiles of road that exist
var parts: Array = []                    # {end, nodes}
var last := -1                           # the piece before: never twice the same
var since := 0                           # pieces since the last power
var metres := 0
var medal := 0
var record := 0                          # the best before this run
var told := false
var caught := false
var state := "fall"                      # fall / wait / roll / stop
var state_t := 0.0
var beast: Node2D                        # its position = the middle of the durian
var skin: Sprite2D
var vy := 0.0
var speed := 0.0
var step := 0                            # every 100 m: faster
var rng := RandomNumberGenerator.new()
var plan: Array = []                     # tests: these pieces first

func id() -> String: return "run_" + world
func allowed() -> bool: return SurvivalData.open(world)
func refused() -> void: Game.show_survival()
func title() -> String: return Loc.t(world)
func new_hud() -> CanvasLayer: return preload("res://scripts/survival_hud.gd").new()
func build_walls() -> void: pass
func data() -> Dictionary: info = SurvivalData.PLACES[world]; rng.randomize(); return shifted(SurvivalData.START, 0.0)
func _ready() -> void:
	number = 1; super()
	if d.is_empty(): return
	road = d.length; width = 1.0e8; cam.limit_right = 100000000; record = SurvivalData.metres(world)
	player.place(at(START_X, 0)); player.safe_spot = player.position; cam_at.x = player.position.x; Sfx.song("seluncur")
	beast = Node2D.new(); beast.z_index = 4; beast.position = Vector2(at(START_X - 5.2, 0).x, -260); add_child(beast)
	skin = Sprite2D.new(); skin.texture = TEX; skin.hframes = 2; skin.scale = Vector2.ONE * (R * 2.0 / 330.0); beast.add_child(skin)
	parts.append({"end": road * TILE, "nodes": []})
	while road * TILE < player.position.x + 2200.0: extend()

# ------------------------------------------------------------------ the road
## One piece moved to its place on the road, with the enemies and platforms of this world.
func shifted(q: Dictionary, x: float) -> Dictionary:
	var o := {"length": q.length, "gate": [], "joined": true, "seed": rng.randi() % 9999, "start": [START_X, 0], "sleepers": [], "chests": [], "checks": [], "signs": []}
	for k in ["plats", "crates", "coins", "powers", "enemies", "spikes", "bounce", "ground", "crumbs"]:
		o[k] = []
		for c in q.get(k, []):
			var n: Array = c.duplicate()
			if k in ["powers", "enemies"]: n[1] += x
			elif k == "ground": n[0] += x; n[1] += x
			else: n[0] += x
			if k in ["plats", "crumbs"]: n[3] = info.plats[n[3]]
			if k == "enemies" and n[0] == "E": n[0] = info.enemies[rng.randi() % info.enemies.size()]
			o[k].append(n)
	return o
func choose() -> Dictionary:
	var m := road - START_X; since += 1
	if since > 5:
		since = 0; var q: Dictionary = SurvivalData.REST.duplicate(); q.powers = [["sambal", 5, 0.7]]
		if player.hearts < 3 and rng.randf() < 0.7: q.powers.append(["heart", 9.5, 0.7])
		return q
	var fits: Array = []
	for i in SurvivalData.PIECES.size():
		var l: int = SurvivalData.PIECES[i].level
		if since <= 3 and road > 100.0:
			if i != last and i in SurvivalData.FAST: fits.append(i)
		elif i != last and (l == 1 if m < 90 else (l <= 2 if m < 240 else l >= 2 or i < 3)): fits.append(i)
	last = fits[rng.randi() % fits.size()]; return SurvivalData.PIECES[last]
func extend(q := {}) -> void:
	if q.is_empty(): q = choose() if plan.is_empty() else SurvivalData.PIECES[plan.pop_front()]
	var before := get_child_count()
	d = shifted(q, road)
	build_water(); build_scenery(); build_ground(); build_things()
	for e in d.enemies: spawn(e[0], at(e[1], e[2]))
	if record > 20 and record + START_X >= road and record + START_X < road + q.length: flag(record + START_X)
	var nodes := get_children().slice(before); parts.append({"end": (road + q.length) * TILE, "nodes": nodes}); road += q.length
	for n in [player, beast, fx, bubble]: if n != null: move_child(n, -1)                 # they stay in front of the new road
func flag(x: float) -> void:                                             # here the best run ended
	var y := 0.0
	for g in d.ground: if x >= g[0] and x <= g[1]: y = g[2]
	var s := put("world/pole_flag", at(x, y) + Vector2(0, 4), 0.42, -1); s.offset.x = 66
	var l := UiKit.label(Loc.t("s_flag"), 20, Color("ffe27a")); l.position = at(x, y) + Vector2(-40, -200); add_child(l)
## Everything well behind the durian goes away.
func forget() -> void:
	var x := beast.position.x - 1100.0
	if parts.size() < 2 or parts[0].end > x: return
	var old: Dictionary = parts.pop_front(); x = old.end
	enemies = enemies.filter(func(e): return is_instance_valid(e) and not e in old.nodes)
	for list in [items, mushrooms]: for i in range(list.size() - 1, -1, -1): if list[i].pos.x < x: list.remove_at(i)
	for list in [solids, spikes]: for i in range(list.size() - 1, -1, -1): if list[i].end.x <= x + 1.0: list.remove_at(i)
	for i in range(pits.size() - 1, -1, -1): if pits[i][1] < x: pits.remove_at(i)
	for i in range(crumbs.size() - 1, -1, -1): if crumbs[i].body.position.x < x: crumbs.remove_at(i)
	for n in old.nodes: if is_instance_valid(n) and not n.is_queued_for_deletion(): n.queue_free()

# ------------------------------------------------------------------ the durian
## The height of his middle at x: a ball that lies on the floor and on the corners of the steps, so he rolls up over them.
## Crates do not stop him, and over wide water he hops.
func rest(x: float) -> float:
	var y := INF
	for r in solids:
		if r.size.y < 70.0: continue
		var dx := clampf(x, r.position.x, r.end.x) - x
		if absf(dx) < R: y = minf(y, r.position.y - sqrt(R * R - dx * dx))
	for p in pits:
		if x > p[0] and x < p[1] and p[1] - p[0] > R * 1.6: y = minf(y, BASE - R - 90.0 * sin(PI * (x - p[0]) / (p[1] - p[0])))
	return y if y < INF else BASE - R
func roll(delta: float) -> void:
	state_t += delta
	var p := player.position; var b := beast.position; var gap := p.x - b.x
	match state:
		"fall":
			if state_t < 0.5: return
			vy += 2600.0 * delta; b.y += vy * delta
			if b.y >= BASE - R: b.y = BASE - R; state = "wait"; state_t = 0.0; vy = 0.0; Sfx.play("slam"); Sfx.play("roar"); shake_camera(16); fx.ring(b); fx.dust(b + Vector2(0, R), 14); hud.shout(Loc.t("s_run"))
		"wait":
			skin.frame = 1; skin.rotation = sin(state_t * 40.0) * 0.03
			if state_t > 0.55: state = "roll"; Sfx.ambience("roll")
		"roll":
			speed = move_toward(speed, SurvivalData.speed(metres), 700.0 * delta)
			b.x = maxf(b.x + speed * delta, p.x - lerpf(600.0, 500.0, clampf(metres / 300.0, 0.0, 1.0)))      # always in sight
			var y := rest(b.x); var leap: bool = gap < 260.0 and p.y - 46.0 < y - 60.0
			if leap: y = p.y - 46.0; b.y = move_toward(b.y, y, (500.0 + absf(y - b.y) * 6.0) * delta); vy = 0.0      # no platform is high enough
			elif y <= b.y: b.y = maxf(y, b.y - 900.0 * delta); vy = 0.0
			else: vy += 2200.0 * delta; b.y = minf(y, b.y + vy * delta); if b.y == y and vy > 500.0: Sfx.play("slam", 1.3); shake_camera(7)
			skin.rotation += (b.x - beast.position.x) / R; skin.frame = 1 if gap < 330.0 else 0
			var near := clampf(1.0 - (gap - R) / 640.0, 0.0, 1.0); Sfx.air.volume_db = lerpf(-26.0, -5.0, near)
			if near > 0.55: shake_camera(2.5 * near)
			if fmod(state_t, 0.12) < delta: fx.dust(b + Vector2(-40, R), 2)
			crush(b)
			if player.alive() and not over and (gap < 12.0 or Rect2(player.box()).grow(-6).get_center().distance_to(b) < R + 22.0): beast.position = b; catch_him()
		"stop": skin.rotation = lerp_angle(skin.rotation, 0.0, minf(1.0, delta * 6.0)); skin.frame = 1 if fmod(state_t, 0.4) < 0.2 else 0
	beast.position = b
func crush(b: Vector2) -> void:
	for e in enemies: if is_instance_valid(e) and not e.dead and absf(e.position.x - b.x) < 100.0 and e.position.y > b.y - R: fx.burst(e.position + Vector2(0, -40), Color("ffe27a"), 10); Sfx.play("stomp", 0.8); e.queue_free()
	for q in parts:
		if q.end < b.x - 300.0 or q.nodes.is_empty(): continue
		for i in range(q.nodes.size() - 1, -1, -1):
			var n = q.nodes[i]
			if not is_instance_valid(n) or not n is Sprite2D or not n.centered or n.z_index != 0 or absf(n.position.x - b.x) > 60.0: continue
			if n.texture == pics.get("world/crate"): fx.burst(n.position + Vector2(0, -30), Color("c98a4a"), 12); fx.burst(n.position + Vector2(0, -30), Color("8d5427"), 8); Sfx.play("stomp", 0.6); shake_camera(4); n.queue_free(); q.nodes.remove_at(i)
func catch_him() -> void:
	caught = true; state = "stop"; state_t = 0.0; speed = 0.0; Sfx.ambience(""); Sfx.play("slam"); shake_camera(18); fx.ring(player.position); fx.text(player.position + Vector2(0, -150), Loc.t("s_caught")); lost_life()

# ------------------------------------------------------------------ playing
func _physics_process(delta: float) -> void:
	super(delta)
	roll(delta)
	if over: return
	while road * TILE < player.position.x + 2200.0: extend()
	forget()
	var m := maxi(metres, int(player.position.x / TILE - START_X))
	if m == metres: return
	Daily.note("run", m - metres); metres = m; hud_dirty()
	if metres / 100 > step: step = metres / 100; hud.shout(Loc.t("s_faster") % (step * 100)); Sfx.play("notice")
	if record > 20 and metres > record and not told: told = true; hud.shout(Loc.t("s_record")); Sfx.play("fanfare")
func add_coins(n: int) -> void: coins += n; Daily.note("coins", n); hud_dirty()
func fell() -> void:
	super()
	if player.mode == "play": push_back(520.0)
func push_back(far: float) -> void: beast.position.x = minf(beast.position.x, player.position.x - far); beast.position.y = rest(beast.position.x); beast.reset_physics_interpolation(); speed = minf(speed, 260.0)
func lost_life() -> void:
	if player.mode != "play": return
	player.set_mode("ko"); Sfx.play("ko"); hud_dirty()
	if state == "roll": state = "stop"; state_t = 0.0; speed = 0.0; Sfx.ambience("")
	await get_tree().create_timer(1.3, false).timeout
	if over: return
	over = true; medal = SurvivalData.medal(metres); earned = Save.finish_ride(id(), coins, 0, metres, medal, banked); banked += earned; new_goals = Goals.check()
	Sfx.song(""); Sfx.play("win" if metres > record else "lose"); hud.show_result()
func go_on() -> void:
	if continued or not over: return
	continued = true; over = false; caught = false; Sfx.song("seluncur"); Sfx.play("heart"); hud.shout(Loc.t("s_run"))
	player.hearts = 3; player.place(player.safe_spot); player.set_mode("play"); player.safe = 2.5; state = "wait"; state_t = -0.95;      # time to find the buttons again
	 push_back(640.0)
	cam_at = Vector2(player.position.x, 360); hud_dirty()
