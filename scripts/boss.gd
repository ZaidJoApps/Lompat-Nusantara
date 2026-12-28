class_name Boss extends Node2D
## The three big ones. They walk at Bimo, attack a few times, then stand there DIZZY: the only time a jump on the head
## hurts them. `hits` good stomps win; from half health they are angry: faster and one more attack.
## durian: leaps, two shockwaves where he lands; angry: a rolling durian too.
## crab: smashes its claws (shockwaves), then throws coconuts; the last one lands on its own head.
## giant: smashes its fists (shockwaves; angry: rocks from the sky), then spits rocks until its lava has cooled down.
const SHEET := {"durian": "boss", "crab": "boss_crab", "giant": "boss_giant"}
var kind := "durian"
var hits := 4
var thrown := 0
var tempo := 1.0               # Boss Rush: faster every round
const HALF_W := 74.0
const TALL := 176.0
var level: Node
var left := 0.0
var right := 0.0
var floor_y := 0.0
var hp := 4
var state := "sleep"
var time := 0.0
var leaps := 0
var dir := -1.0
var vel := Vector2.ZERO
var waves: Array = []          # {x, dir, life}
var clock := 0.0
var boing := 0.0
var spr: Sprite2D

func _ready() -> void:
	hits = level.boss_hits(5 if kind == "giant" else 4); hp = hits
	spr = Sprite2D.new()
	spr.texture = level.pic("chars/" + SHEET[kind]); spr.hframes = 4; spr.vframes = 3
	spr.scale = Vector2.ONE * 0.62; spr.offset.y = -170
	add_child(spr)

func angry() -> bool: return hp <= hits / 2
func box() -> Rect2: return Rect2(position.x - HALF_W, position.y - TALL, HALF_W * 2, TALL)
func enter(s: String) -> void: state = s; time = 0.0
func wake() -> void:
	if state != "sleep": return
	enter("roar"); Sfx.play("roar"); level.shake_camera(10)

func _physics_process(delta: float) -> void:
	delta *= tempo
	time += delta; clock += delta; boing = maxf(0, boing - delta)
	var p: Player = level.player
	var sq := Vector2.ONE
	match state:
		"sleep": spr.frame = 0 if fmod(clock, 1.6) < 0.8 else 1
		"roar":
			spr.frame = 10; sq = Vector2.ONE * (1.0 + sin(time * 30.0) * 0.02)
			if time > 1.2: enter("walk")
		"walk":
			dir = 1.0 if p.position.x > position.x else -1.0
			position.x = clampf(position.x + dir * (135.0 if angry() else 95.0) * delta, left + 90, right - 90)
			spr.frame = 2 if fmod(clock, 0.44) < 0.22 else 3
			spr.rotation = sin(clock * 14.0) * 0.035
			if time > (0.8 if angry() else 1.2): spr.rotation = 0.0; enter("crouch")
		"crouch":
			spr.frame = 4; sq = Vector2(1.05, 0.94) if kind == "durian" else Vector2(1.0, 1.0 + 0.03 * sin(time * 40.0))
			if kind != "durian":
				if time > (0.55 if angry() else 0.75): slam()
			elif time > (0.42 if angry() else 0.6):
				var air := 0.86
				var goal := clampf(p.position.x, left + 100, right - 100)
				vel = Vector2(clampf((goal - position.x) / air, -520, 520), -1900.0 * air / 2.0)
				Sfx.play("big_jump", 0.6); enter("leap")
		"leap":
			spr.frame = 5
			vel.y += 1900.0 * delta
			position += vel * delta
			position.x = clampf(position.x, left + 90, right - 90)
			if position.y >= floor_y and vel.y > 0: slam()
		"land":
			spr.frame = 6 if kind == "durian" else 5; sq = Vector2(1.12, 0.86) if time < 0.2 else Vector2.ONE
			if time > 0.5:
				leaps += 1
				if leaps >= (3 if angry() else 2): leaps = 0; thrown = 0; enter("dizzy" if kind == "durian" else "throw")
				else: enter("walk"); time = 0.4
		"throw":
			spr.frame = 6; dir = 1.0 if p.position.x > position.x else -1.0
			sq = Vector2(0.95, 1.06) if fmod(time, 0.55) < 0.16 else Vector2.ONE
			var many := 4 if angry() else 3
			if thrown < many and time > 0.55 + thrown * 0.55: throw(p); thrown += 1
			if time > 0.55 + many * 0.55 + (0.75 if kind == "crab" else 0.35):
				if kind == "crab": Sfx.play("stomp", 0.6); level.fx.burst(position + Vector2(0, -TALL), Color("a8683a"), 14)      # his last coconut comes down
				enter("dizzy")
		"dizzy":
			spr.frame = 7 if fmod(clock, 0.7) < 0.35 else 8
			if fmod(time, 0.4) < delta: level.fx.star(position + Vector2(randf_range(-50, 50), -TALL - 12))
			if time > (3.0 if angry() else 3.8): enter("roar"); time = 0.6
		"hurt":
			spr.frame = 9; sq = Vector2(1.15, 0.82) if time < 0.2 else Vector2.ONE
			if time > 0.9: enter("roar"); Sfx.play("roar", 1.1)
		"beaten":
			spr.frame = 11
	spr.scale = spr.scale.lerp(sq * 0.62, minf(1.0, delta * 18.0))
	spr.flip_h = dir < 0 and state in ["walk", "crouch", "leap", "throw", "land"]
	spr.self_modulate = Color(1.18, 0.86, 0.8) if angry() and state != "beaten" else Color.WHITE
	run_waves(delta, p)
	if state != "sleep" and state != "beaten": touch(p)
	queue_redraw()

func slam() -> void:
	position.y = floor_y; enter("land")
	Sfx.play("slam"); level.shake_camera(14)
	level.fx.dust(position + Vector2(-60, 0), 7); level.fx.dust(position + Vector2(60, 0), 7)
	for d in [-1.0, 1.0]: waves.append({"x": position.x + d * 70.0, "dir": d, "life": 1.5})
	if kind == "crab": return
	if kind == "giant":
		if angry():
			for x in [p_x(), p_x() + 190.0 * (1.0 if randf() < 0.5 else -1.0)]: level.shoot("rock", Vector2(clampf(x, left + 50, right - 50), floor_y - 760.0), Vector2(0, 60), 900.0, floor_y)
		return
	if angry(): level.drop_durian(left + 70.0 if level.player.position.x > position.x else right - 70.0, 1.0 if level.player.position.x > position.x else -1.0)

func p_x() -> float: return level.player.position.x
## A lob that comes down where Bimo is now (every second one a little beside him); its shadow shows the place.
func throw(p: Player) -> void:
	var goal := clampf(p.position.x + (0.0 if thrown % 2 == 0 else 150.0 * p.facing), left + 40, right - 40)
	var from := position + (Vector2(dir * 78.0, -190.0) if kind == "crab" else Vector2(0, -205.0)); var air := 1.15; var g := 1500.0
	level.shoot("coconut" if kind == "crab" else "rock", from, Vector2((goal - from.x) / air, (floor_y - from.y) / air - g * air / 2.0), g, floor_y)
	Sfx.play("shoo" if kind == "crab" else "fire", 0.8)

func run_waves(delta: float, p: Player) -> void:
	for w in waves:
		w.x += w.dir * 330.0 * delta; w.life -= delta
		if absf(p.position.x - w.x) < 36.0 and p.position.y > floor_y - 34.0: p.hurt(w.x)
	waves = waves.filter(func(w): return w.life > 0.0 and w.x > left and w.x < right)

func touch(p: Player) -> void:
	if not p.alive() or not box().intersects(p.box()): return
	var on_top := p.velocity.y > 40.0 and p.prev_y <= position.y - TALL * 0.62
	if on_top and state == "dizzy":
		hp -= 1
		p.bounce(760.0); p.velocity.x = 300.0 * (-1.0 if p.position.x < position.x else 1.0)
		p.safe = maxf(p.safe, 0.8)
		level.fx.burst(position + Vector2(0, -TALL), Color("ffe27a"), 18); level.shake_camera(9); level.hud_dirty()
		Sfx.play("boss_hurt")
		if hp <= 0: waves.clear(); enter("beaten"); level.boss_beaten()
		else:
			enter("hurt")
			if hp == 2: level.drop_heart()
	elif on_top:
		if boing <= 0.0: Sfx.play("boing"); level.fx.text(position + Vector2(0, -TALL - 24), Loc.t("boing"))
		boing = 0.4
		p.bounce(660.0); p.velocity.x = 380.0 * p.facing          # he is a trampoline: hop over him to get out of a corner
	elif state != "dizzy" and state != "hurt": p.hurt(position.x)

func stunned() -> void: pass       # the angklung cannot stun the boss, only his durians

func _draw() -> void:
	for w in waves:
		var x: float = w.x - position.x
		var y := floor_y - position.y
		var a := clampf(w.life * 2.0, 0, 1)
		for i in 3:
			var r := 30.0 - i * 8.0
			var pts := PackedVector2Array()
			for k in 9: pts.append(Vector2(x + cos(PI + PI * k / 8.0) * r * 1.1 + w.dir * i * 7, y + sin(PI + PI * k / 8.0) * r * (1.25 + 0.12 * sin(clock * 30))))
			draw_colored_polygon(pts, Color(([Color("5a1a10"), Color("f0621c"), Color("ffd84a")] if kind == "giant" else [Color("6e4a22"), Color("c98a3c"), Color("ffe08a")])[i], a))
