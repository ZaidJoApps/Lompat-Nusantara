extends Node2D
## SELUNCUR: one downhill ride on the palm-leaf sled. The hill comes from ride_track.gd, the movement from ride_rider.gd;
## here are the drawing, the things on the hill, points, hearts and the end.
const SOLID := {"rock": Vector2(50, 40), "basket": Vector2(50, 46), "goose": Vector2(50, 56), "log": Vector2(64, 34)}      # what must be jumped
const ART := {"rock": ["world/jar", 0.30], "basket": ["world/crate", 0.38], "log": ["world/barrel", 0.30], "mushroom": ["world/mushroom", 0.40], "heart": ["ui/heart", 0.5], "sambal": ["ui/sambal", 0.45], "chest": ["ui/chest", 0.6], "coin": ["ui/coin", 0.36]}
const COMBO_TIME := 5.0
var ride := "teh"
var info: Dictionary
var track: RideTrack
var rider: RideRider
var prev := Vector2.ZERO
var prev_angle := 0.0
var things: Array
var first := 0                       # everything before this one is behind the sled
var hearts := 3
var coins := 0
var score := 0
var treasures := 0
var combo := 1
var combo_time := 0.0
var safe := 0.0
var tumble := 0.0
var over := false                    # finished or out of hearts
var end_time := 0.0
var won := false
var earned := 0
var continued := false               # once per run, for an ad: then no gold medal
var banked := 0                      # paid out when this run was lost
var medal := 0
var shown := false
var body: Node2D
var sprite: Sprite2D
var pivot := 0.0
var squash := Vector2.ONE
var cam: Camera2D
var cam_at := Vector2.ZERO
var shake := 0.0
var clock := 0.0
var trail := 0.0
var fast := 0.0                      # 0 slow .. 1 fast, smoothed: camera and wind
var goose_frame := 0
var back: Node
var fx: Node2D
var hud: CanvasLayer
var pics := {}
var own := {}
var last_hit := ""                     # for the tests

func pic(n: String) -> Texture2D:                                   # a ride's own picture is used as soon as it exists
	if not pics.has(n):
		var p := "res://assets/ride/%s_%s.png" % [info.art, n.get_file()]; own[n] = ResourceLoader.exists(p)
		pics[n] = load(p if own[n] else "res://assets/%s.png" % n)
	return pics[n]

func size_of(n: String, other: float) -> float: pic(n); return 0.5 if own[n] else other      # own pictures are twice as big as they are shown

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	info = RideData.RIDES[ride]; track = RideTrack.new(info); rider = RideRider.new(track); prev = rider.pos; prev_angle = rider.angle; things = track.things
	back = preload("res://scripts/ride_backdrop.gd").new(); add_child(back); back.setup(info.art)
	var x := -800.0
	while x < track.length + 800.0: var g := preload("res://scripts/ride_ground.gd").new(); g.track = track; g.art = info.art; g.from = x; add_child(g); x += g.LONG
	build_things()
	body = Node2D.new(); body.z_index = 5; add_child(body)
	var sled := Sprite2D.new(); sled.texture = pic("world/p_leaf"); sled_look(sled, pic("world/p_leaf"), own["world/p_leaf"]); body.add_child(sled)
	sprite = Sprite2D.new(); sprite.offset = Vector2(6, -120); sprite.position.y = -11; body.add_child(sprite)
	Outfits.dress(sprite, Outfits.current(), Save.data.hat); sprite.frame = 7; Outfits.fit(sprite)
	fx = preload("res://scripts/fx.gd").new(); add_child(fx)
	cam = Camera2D.new(); cam.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE; cam.zoom = Vector2.ONE * 0.86; add_child(cam); cam.make_current()
	cam_at = rider.pos + Vector2(330, -80)
	hud = preload("res://scripts/ride_hud.gd").new(); hud.ride = self; add_child(hud)
	Sfx.song(info.song); Sfx.ambience("slide")

static func sled_look(s: Sprite2D, t: Texture2D, mine: bool) -> void:
	s.texture = t; s.scale = Vector2.ONE * 0.5 if mine else Vector2(0.40, 0.42); s.position = Vector2(4, 5.0 - t.get_height() * 0.25) if mine else Vector2(2, -8)

func build_things() -> void:
	var rocks := 0
	for t in things:
		if t.kind == "bar": t.node = null; _bar(t.pos); continue
		var s := Sprite2D.new(); t.node = s
		if t.kind == "goose": s.texture = Enemy.TEX[info.get("animal", "goose")]; s.hframes = 4; s.vframes = 3; s.scale = Vector2.ONE * 0.42; s.offset.y = -102.0; s.flip_h = true
		else:
			var n: String = ART[t.kind][0]
			if t.kind == "rock": rocks += 1; if rocks % 2 == 0: n = "world/jar2"
			s.texture = pic(n); s.scale = Vector2.ONE * size_of(n, ART[t.kind][1])
			if SOLID.has(t.kind) or t.kind == "mushroom": s.offset.y = -s.texture.get_height() / 2.0 + (10.0 if own[n] else 14.0)
		s.position = t.pos; s.rotation = atan(track.slope(t.x)) if SOLID.has(t.kind) or (t.kind == "mushroom" and own["world/mushroom"]) else 0.0; s.z_index = 2; add_child(s)
	var gate := Sprite2D.new(); gate.texture = pic("world/gate"); gate.scale = Vector2.ONE * 0.62; gate.offset.y = -gate.texture.get_height() / 2.0 + 12.0; gate.position = Vector2(track.gate_x, track.height(track.gate_x)); gate.z_index = 1; add_child(gate)
	var kinds: Array = info.plants; var i := 0; var x := 60.0                 # plants beside the path, always the same ones
	while x < track.length + 500.0:
		var free := func(q): return not (SOLID.has(q.kind) or q.kind in ["bar", "mushroom"]) or absf(q.x - x) > 170.0      # never behind something that must be seen
		if things.all(free) and not track.in_gap(x - 60.0) and not track.in_gap(x + 60.0) and absf(x - track.gate_x) > 160.0:
			var s := Sprite2D.new(); var n: String = "world/" + kinds[i % kinds.size()]; s.texture = pic(n); s.scale = Vector2.ONE * (size_of(n, 0.40) + 0.05 * (i * 7 % 4) - 0.04); s.offset.y = -s.texture.get_height() / 2.0 + 8.0; s.position = Vector2(x, track.height(x) + 4.0); s.z_index = -1; s.modulate = Color(0.80, 0.92, 0.90) if info.art == "teh" else Color(1.12, 1.08, 1.0); add_child(s)
		x += 260.0 + (i * 137 % 5) * 70.0; i += 1

func _bar(at: Vector2) -> void:                                      # a low bamboo bar with flags between two poles
	for side in [-1.0, 1.0]: var p := Sprite2D.new(); p.texture = pic("world/pole"); p.scale = Vector2(0.42, 0.42); p.offset.y = -p.texture.get_height() / 2.0; p.position = Vector2(at.x + side * 44.0, track.height(at.x + side * 44.0) + 8.0); p.z_index = 1 if side > 0 else 6; add_child(p)
	var b := Sprite2D.new(); b.texture = pic("world/p_bamboo"); b.scale = Vector2(0.36, 0.42); b.position = at + Vector2(0, -88); b.rotation = atan(track.slope(at.x)); b.z_index = 6; add_child(b)

func _physics_process(delta: float) -> void:
	clock += delta; prev = rider.pos; prev_angle = rider.angle
	safe = maxf(0, safe - delta); tumble = maxf(0, tumble - delta); combo_time -= delta
	if combo_time <= 0.0: combo = 1
	if over:
		end_time += delta
		if won: rider.vel = rider.vel.move_toward(Vector2.ZERO, 620.0 * delta); rider.pos.x += rider.vel.x * delta; rider.pos.y = track.height(rider.pos.x); rider.angle = lerp_angle(rider.angle, atan(track.slope(rider.pos.x)), 0.2)
		if end_time > 1.5 and not shown: shown = true; hud.show_end()
		return
	var steer := tumble <= 0.0
	rider.step(delta, steer and Input.is_action_just_pressed("jump"), steer and Input.is_action_pressed("jump"), steer and Input.is_action_pressed("duck"))
	if rider.jumped: Sfx.play("jump"); fx.dust(rider.pos, 5); squash = Vector2(0.9, 1.12)
	if rider.landed > 0.0: land()
	if rider.fell: fall()
	touch_things()
	if rider.pos.x > track.gate_x: finish()

func land() -> void:
	squash = Vector2(1.12, 0.88) if rider.landed > 250.0 else squash
	fx.dust(rider.pos, 3 if rider.smooth else 8); Sfx.play("land")
	if rider.tumbled: rider.flips = 0; last_hit = "flip"; hurt(false); return
	if rider.flips > 0: Sfx.play("power"); trick(500 * rider.flips, Loc.t("r_flip") if rider.flips == 1 else Loc.t("r_flips") % rider.flips)
	elif rider.smooth and rider.air > 0.62: trick(50, Loc.t("r_smooth"))
	rider.flips = 0; rider.air = 0.0

## Points for something clever. Several within five seconds count double, triple ...
func trick(points: int, word: String) -> void:
	score += points * combo; fx.text(rider.pos + Vector2(20, -130), word + ("  x%d" % combo if combo > 1 else ""))
	combo = mini(5, combo + 1); combo_time = COMBO_TIME; hud.refresh()

func hurt(slow := true) -> void:
	if safe > 0.0 or over: return
	hearts -= 1; safe = 2.0; tumble = 0.35; combo = 1; shake = 9.0
	if slow and rider.ground: rider.vel = rider.vel.normalized() * RideRider.SLOWEST
	elif slow: rider.vel.x = maxf(RideRider.SLOWEST, rider.vel.x * 0.6)
	fx.burst(rider.pos + Vector2(0, -50), Color("ff5a48"), 9)
	if hearts <= 0: over = true; Sfx.play("ko"); banked += Save.bank_ride(ride, coins)
	else: Sfx.play("hurt")
	hud.refresh()

func go_on() -> void:                                                 # one more heart, behind the gap he fell into
	if continued or not over or won: return
	continued = true; over = false; shown = false; end_time = 0.0; hearts = 1; safe = 3.0; tumble = 0.0
	back_on(rider.fell); Sfx.play("heart"); hud.refresh()
func fall() -> void:
	Sfx.play("splash"); safe = 0.0; last_hit = "gap"; hurt(false)
	if over: return
	back_on(true)
func back_on(gap: bool) -> void:
	var g := track.gap_at(rider.pos.x); var to: float = (g[1] if not g.is_empty() else rider.pos.x) + 90.0 if gap else rider.pos.x
	if not gap and not g.is_empty() and rider.pos.x < g[1] + 90.0: to = g[1] + 90.0
	rider = RideRider.new(track, to); rider.vel = Vector2(430, 0); prev = rider.pos; prev_angle = rider.angle; body.visible = true; Input.action_release("jump")

func box() -> Rect2:
	if rider.ground: var h := 44.0 if rider.duck else 84.0; return Rect2(rider.pos.x - 20, rider.pos.y - h, 40, h - 4)
	return Rect2(rider.pos.x - 24, rider.pos.y - (66.0 if rider.duck else 82.0), 48, 62.0 if rider.duck else 78.0)

func touch_things() -> void:
	while first < things.size() and things[first].x < rider.pos.x - 130.0: first += 1
	var me := box(); var i := first
	while i < things.size() and things[i].x < rider.pos.x + 130.0:
		var t: Dictionary = things[i]; i += 1
		if t.gone: continue
		if SOLID.has(t.kind): meet(t, me)
		elif t.kind == "bar":
			if me.intersects(Rect2(t.pos.x - 34, t.pos.y - 104, 68, 40)):
				if rider.boost > 0.0: continue
				t.gone = true; last_hit = "bar"; hurt()
			elif t.x < rider.pos.x - 60.0: t.gone = true; if rider.ground: Sfx.play("ready"); trick(50, Loc.t("r_duck"))
		elif t.kind == "mushroom":
			if me.intersects(Rect2(t.pos.x - 34, t.pos.y - 62, 68, 62)): t.gone = true; rider.bounce(1180.0); Sfx.play("boing"); squash = Vector2(0.85, 1.18)
		elif me.grow(26.0).has_point(t.pos): take(t)

func meet(t: Dictionary, me: Rect2) -> void:
	var s: Vector2 = SOLID[t.kind]; var r := Rect2(t.pos.x - s.x / 2, t.pos.y - s.y, s.x, s.y)
	if t.x > rider.pos.x - 60.0 and t.x < rider.pos.x + 60.0: t.near = minf(t.get("near", 999.0), r.position.y - me.end.y)
	if me.intersects(r):
		if rider.boost > 0.0: smash(t, 100); return
		if t.kind in ["basket", "goose"] and not rider.ground and rider.vel.y > 60.0 and prev.y < r.position.y + 26.0: smash(t, 100); rider.bounce(560.0); return
		if safe <= 0.0: last_hit = t.kind; smash(t, 0); hurt()
	elif t.x < rider.pos.x - 60.0 and t.get("near", 999.0) < 999.0:       # jumped over it
		if t.near < 46.0: t.gone_near = true; trick(100, Loc.t("r_near"))
		t.near = 999.0

func smash(t: Dictionary, points: int) -> void:                    # it flies away
	t.gone = true; var n: Sprite2D = t.node; var at := n.position
	Sfx.play("goose" if t.kind == "goose" and not info.has("animal") else "stomp"); fx.burst(at + Vector2(0, -24), Color("ffd88a"), 10); shake = maxf(shake, 5.0)
	var tw := n.create_tween().set_parallel(); tw.tween_property(n, "position:x", at.x + 520.0, 0.8); tw.tween_property(n, "rotation", 9.0, 0.8); tw.tween_property(n, "position:y", at.y - 170.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(n, "modulate:a", 0.0, 0.8)
	if points > 0: trick(points, Loc.t("r_smash"))

func take(t: Dictionary) -> void:
	t.gone = true; t.node.visible = false; fx.burst(t.pos, Color("ffe27a"), 4 if t.kind == "coin" else 12)
	match t.kind:
		"coin": coins += 1; Daily.note("coins"); score += 20; Sfx.play("coin", 1.0 + 0.03 * (coins % 8))
		"heart": hearts = mini(3, hearts + 1); Sfx.play("heart")
		"sambal": rider.boost = 3.2; Sfx.play("power"); fx.text(t.pos + Vector2(0, -60), Loc.t("r_boost"))
		"chest":
			var n := 0
			for q in things:
				if is_same(q, t): break
				if q.kind == "chest": n += 1
			treasures |= 1 << n; Sfx.play("chest"); trick(500, Loc.t("r_treasure"))
	hud.refresh()

func finish() -> void:
	over = true; won = true; score += hearts * 300; medal = 3 if score >= info.gold else (2 if score >= info.silver else 1)
	if continued: medal = mini(medal, 2)
	earned = Save.finish_ride(ride, coins, treasures, score, medal, banked); Sfx.play("win"); hud.refresh()
	for i in 24: fx.add(rider.pos + Vector2(randf_range(-160, 260), randf_range(-330, -150)), Vector2(randf_range(-60, 60), randf_range(20, 90)), randf_range(0.8, 1.4), [Color("ff5a48"), Color("ffd83d"), Color("4fc3f7"), Color("7ed957")][i % 4], 9, 1)

func _process(delta: float) -> void:
	var f := Engine.get_physics_interpolation_fraction(); var p := prev.lerp(rider.pos, f); var a := lerp_angle(prev_angle, rider.angle, f)
	pivot = move_toward(pivot, 0.0 if rider.ground else 1.0, delta * 6.0)
	body.position = p + (Vector2(0, -48) - Vector2(0, -48).rotated(a)) * pivot; body.rotation = a
	var low := rider.duck and tumble <= 0.0 and not over
	squash = squash.lerp(Vector2.ONE, minf(1.0, delta * 9.0)); sprite.scale = sprite.scale.lerp(squash * 0.53 * (Vector2(1.10, 0.66) if low else Vector2.ONE), minf(1.0, delta * 20.0))
	var frame := 7
	if over and won: frame = 15 if end_time < 1.0 else 14
	elif over: frame = 9
	elif tumble > 0.0: frame = 8
	elif not rider.ground and not low: frame = 5 if rider.flipping or rider.vel.y < 100.0 else 6
	if frame != sprite.frame: sprite.frame = frame
	Outfits.fit(sprite)
	body.modulate.a = 0.4 if safe > 0.0 and not over and fmod(safe, 0.2) > 0.1 else 1.0
	sprite.self_modulate = Color(1.25, 0.86, 0.78) if rider.boost > 0.0 else Color.WHITE
	trail -= delta
	if trail <= 0.0 and not over:
		trail = 0.05
		if rider.boost > 0.0: fx.flame(p + Vector2(-50, -14))
		elif rider.ground: fx.add(p + Vector2(-52, -4), Vector2(randf_range(-120, -20), randf_range(-80, -20)), 0.35, info.dust, randf_range(3, 7))
	fast = lerpf(fast, clampf((rider.vel.length() - 340.0) / 640.0, 0.0, 1.0), minf(1.0, delta * 2.5))
	cam_at.x = p.x + lerpf(330.0, 390.0, fast); var goal := p.y - 70.0 + 150.0 * clampf(track.slope(p.x + 380.0), -0.3, 0.6)
	cam_at.y = lerpf(cam_at.y, goal, minf(1.0, delta * 5.0)); shake = maxf(0, shake - delta * 30.0)
	cam.position = cam_at + Vector2(randf_range(-shake, shake), randf_range(-shake, shake)); cam.force_update_scroll()
	back.follow(cam_at.x)
	Sfx.air.volume_db = lerpf(-20.0, -9.0, fast) if rider.ground and not over else -60.0; Sfx.air.pitch_scale = lerpf(0.8, 1.3, fast)
	var i := first
	while i < things.size() and things[i].x < p.x + 1250.0:            # only what is near moves
		var t: Dictionary = things[i]; i += 1
		if t.gone: continue
		if t.kind == "coin": t.node.scale.x = 0.36 * cos(clock * 3.2 + t.x * 0.01)
		elif t.kind in ["heart", "sambal", "chest"]: t.node.position.y = t.pos.y + sin(clock * 3.0) * 7.0
		elif t.kind == "goose": t.node.frame = int(clock * 7.0) % 4
func go_back() -> void: hud.toggle_pause()
