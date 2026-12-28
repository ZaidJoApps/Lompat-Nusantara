class_name Enemy extends Node2D
## All small enemies. Walkers patrol the floor they were placed on (turning at walls and edges, worked out once by the
## level), so they need no physics body. Jump on them = beaten; touch = hurt.
## chicken walks · monkey runs and hops · durian / rock wait, then roll · goose honks, then charges · cat crouches, then
## pounces · bat hangs or hovers, then dives · crab raises its claws: no stomping then · fish leaps out of the water ·
## lizard puffs its cheeks, then spits a slow fireball
const TEX := {"chicken": preload("res://assets/chars/chicken.png"), "monkey": preload("res://assets/chars/monkey.png"), "durian": preload("res://assets/chars/durian.png"), "rock": preload("res://assets/chars/rock.png"),
	"goose": preload("res://assets/chars/goose.png"), "cat": preload("res://assets/chars/cat.png"), "bat": preload("res://assets/chars/bat.png"), "crab": preload("res://assets/chars/crab.png"), "fish": preload("res://assets/chars/fish.png"), "lizard": preload("res://assets/chars/lizard.png")}
## w = half width, h = height of the body box · flat = the squashed picture · step = pixels walked per drawing · mid = drawn around the middle of the body
const INFO := {"chicken": {"speed": 75.0, "w": 30.0, "h": 66.0, "scale": 0.50, "rows": 2, "foot": -92.0, "flat": 6, "step": 17.0}, "monkey": {"speed": 165.0, "w": 24.0, "h": 72.0, "scale": 0.55, "rows": 2, "foot": -92.0, "flat": 6, "step": 30.0},
	"durian": {"speed": 190.0, "w": 28.0, "h": 60.0, "scale": 0.36, "rows": 1, "mid": true, "flat": 2}, "rock": {"speed": 215.0, "w": 28.0, "h": 60.0, "scale": 0.38, "rows": 1, "mid": true, "flat": 2},
	"goose": {"speed": 60.0, "w": 30.0, "h": 78.0, "scale": 0.47, "rows": 3, "foot": -102.0, "flat": 10, "step": 8.0}, "cat": {"speed": 75.0, "w": 32.0, "h": 52.0, "scale": 0.48, "rows": 3, "foot": -102.0, "flat": 10, "step": 7.0},
	"crab": {"speed": 105.0, "w": 34.0, "h": 48.0, "scale": 0.47, "rows": 3, "foot": -102.0, "flat": 10, "step": 6.0}, "lizard": {"speed": 55.0, "w": 34.0, "h": 62.0, "scale": 0.52, "rows": 3, "foot": -102.0, "flat": 10, "step": 13.0},
	"bat": {"speed": 0.0, "w": 24.0, "h": 46.0, "scale": 0.52, "rows": 2, "mid": true, "flat": 6}, "fish": {"speed": 0.0, "w": 27.0, "h": 46.0, "scale": 0.46, "rows": 1, "mid": true, "flat": 2}}
const SEA := 770.0             # a fish waits below the water line
var kind := "chicken"
var left := 0.0
var right := 0.0
var dir := -1.0
var level: Node
var stun := 0.0
var dead := false
var dead_time := 0.0
var clock := 0.0
var phase := 0.0
var speed := 0.0
var h := 0.0
var w := 0.0
var hop := 0.0                 # little jumps (height above the floor)
var hop_v := 0.0
var hop_wait := 1.5
var awake := false
var one_way := false           # boss durians: roll one way and break
var act := ""                  # what the clever ones are doing: warn / go / guard / hang
var act_t := 0.0
var wait := 0.8                # seconds before the next trick
var home := Vector2.ZERO
var goal := Vector2.ZERO
var info: Dictionary
var spr: Sprite2D

func _ready() -> void:
	info = INFO[kind]
	speed = info.speed; w = info.w; h = info.h; home = position
	spr = Sprite2D.new()
	spr.texture = TEX[kind]
	spr.hframes = 4; spr.vframes = info.rows
	spr.scale = Vector2.ONE * info.scale
	spr.offset.y = info.get("foot", 0.0)
	if info.has("mid"): spr.position.y = -h / 2
	add_child(spr)
	if kind == "bat" and level.roof_over(position): act = "hang"
	if kind == "fish": goal = position; position.y = SEA; wait = fmod(absf(position.x) * 0.013, 1.4); visible = false

func box() -> Rect2:
	var tall := 50.0 if kind == "goose" and act == "go" else h
	return Rect2(position.x - w, position.y - hop - tall, w * 2, tall)

func _physics_process(delta: float) -> void:
	clock += delta
	if dead:
		dead_time += delta
		if dead_time > 0.35: position.y += 260.0 * delta * (dead_time - 0.35) * 4.0; modulate.a = maxf(0, 1.0 - (dead_time - 0.35) * 2.2)
		if dead_time > 0.85: queue_free()
		return
	var p: Player = level.player
	var away := absf(p.position.x - position.x)
	if away > 1500.0: return                                   # far off screen: asleep
	if stun > 0.0:
		stun -= delta
		spr.frame = {"chicken": 5, "monkey": 5, "crab": 9, "bat": 1}.get(kind, 0)
		spr.rotation = sin(clock * 9.0) * 0.12
		if fmod(clock, 0.5) < delta: level.fx.star(position + Vector2(randf_range(-20, 20), -h - hop - 10))
		if stun <= 0.0: spr.rotation = 0.0
	else:
		wait -= delta; act_t += delta
		match kind:
			"goose": goose(delta, p, away)
			"cat": cat(delta, p, away)
			"crab": crab(delta, p, away)
			"lizard": lizard(delta, p, away)
			"bat": bat(delta, p, away)
			"fish": fish(delta)
			_: walk(delta, away)
	touch(p)

func start(what: String) -> void: act = what; act_t = 0.0
func sees(p: Player, away: float, far: float) -> bool: return wait <= 0.0 and away < far and absf(p.position.y - position.y) < 90.0 and p.alive()
func toward(p: Player) -> void: dir = 1.0 if p.position.x > position.x else -1.0; spr.flip_h = dir < 0
func bounds() -> bool:                                         # true = stopped by the end of its floor
	var x := position.x
	position.x = clampf(position.x, left, right)
	return x != position.x

func walk(delta: float, away: float) -> void:
	var rolls := kind == "durian" or kind == "rock"
	if rolls and not awake:                                    # waits, then rolls when Bimo comes near
		if away > 620.0: return
		awake = true
	position.x += dir * speed * delta
	if one_way:
		if position.x < left or position.x > right: level.fx.burst(position + Vector2(0, -30), Color("d8c84a"), 10); queue_free(); return
	elif position.x < left: position.x = left; dir = 1.0
	elif position.x > right: position.x = right; dir = -1.0
	if rolls:
		spr.rotation += dir * speed * delta / 28.0
		spr.frame = 1 if away < 260.0 else 0
		return
	if kind == "monkey":
		hop_wait -= delta
		if hop_wait <= 0.0 and hop <= 0.0: hop_v = 420.0; hop_wait = 2.2
		if hop_v != 0.0 or hop > 0.0:
			hop = maxf(0, hop + hop_v * delta); hop_v -= 1500.0 * delta
			if hop <= 0.0: hop_v = 0.0
	var many := 8.0 if info.rows == 3 else 4.0
	phase = fmod(phase + speed * delta / info.step, many)
	spr.frame = int(phase)
	spr.position.y = -hop
	spr.flip_h = dir < 0

func goose(delta: float, p: Player, away: float) -> void:
	match act:
		"warn":
			spr.frame = 8
			spr.rotation = sin(clock * 40.0) * 0.03
			if act_t > 0.65: spr.rotation = 0.0; start("go")
		"go":
			spr.frame = 9; spr.position.y = -absf(sin(clock * 16.0)) * 7.0
			position.x += dir * 335.0 * delta
			if fmod(act_t, 0.12) < delta: level.fx.dust(position, 1)
			if bounds() or act_t > 1.0: spr.position.y = 0.0; wait = 1.9; start("")
		_:
			walk(delta, away)
			if sees(p, away, 400.0): toward(p); Sfx.play("goose"); start("warn")

func cat(delta: float, p: Player, away: float) -> void:
	match act:
		"warn":
			spr.frame = 8; spr.position.x = sin(clock * 34.0) * 1.6
			if act_t > 0.5: spr.position.x = 0.0; hop_v = 570.0; hop = 0.1; Sfx.play("shoo"); start("go")
		"go":
			spr.frame = 9
			position.x += dir * 310.0 * delta; bounds()
			hop = maxf(0, hop + hop_v * delta); hop_v -= 1500.0 * delta
			spr.position.y = -hop; spr.rotation = -dir * clampf(hop_v / 1500.0, -0.35, 0.35)
			if hop <= 0.0: hop_v = 0.0; spr.rotation = 0.0; wait = 1.7; level.fx.dust(position, 3); start("")
		_:
			walk(delta, away)
			if sees(p, away, 300.0): toward(p); Sfx.play("cat"); start("warn")

func crab(delta: float, p: Player, away: float) -> void:
	if act == "guard":
		spr.frame = 8; spr.position.y = -absf(sin(clock * 11.0)) * 3.0
		if act_t > 1.0: spr.position.y = 0.0; wait = 1.7; start("")
		return
	walk(delta, away)
	if away < 260.0 and wait <= 0.0 and absf(p.position.y - position.y) < 260.0: Sfx.play("crab"); start("guard")

func lizard(delta: float, p: Player, away: float) -> void:
	match act:
		"warn":
			spr.frame = 8; spr.rotation = -dir * 0.05
			if act_t > 0.7: spr.rotation = 0.0; Sfx.play("fire"); level.shoot("fire", position + Vector2(dir * 46.0, -42), Vector2(dir * 290.0, 0), 0.0); start("go")
		"go":
			spr.frame = 9
			if act_t > 0.4: wait = 2.4; start("")
		_:
			walk(delta, away)
			if sees(p, away, 540.0) and away > 90.0: toward(p); start("warn")

func bat(delta: float, p: Player, away: float) -> void:
	match act:
		"hang":
			spr.frame = 4; spr.rotation = sin(clock * 1.7) * 0.05
			if away < 380.0: spr.rotation = 0.0; wait = 0.0; dive(p)
		"go":                                                      # down through the place where Bimo was, and up again
			var k := minf(1.0, act_t / 1.55)
			position = Vector2(lerpf(home.x, goal.x, k), home.y + goal.y * sin(PI * k))
			spr.frame = 5 if k < 0.5 else flap(16.0)
			if k >= 1.0: home = position; wait = 1.2; start("")
		_:
			position.y = home.y + sin(clock * 3.0) * 9.0
			spr.frame = flap(10.0); spr.flip_h = p.position.x < position.x
			if away < 380.0 and wait <= 0.0 and p.position.y > position.y + 20.0 and p.alive(): dive(p)

func flap(rate: float) -> int: return int(fmod(clock * rate, 4.0))
func dive(p: Player) -> void:
	home = position; Sfx.play("bat"); toward(p)
	goal = Vector2(clampf(position.x + (p.position.x - position.x) * 2.0, left, right), clampf(p.position.y - 22.0 - position.y, 0.0, 380.0))
	if absf(goal.x - position.x) < 60.0: goal.x = position.x + 60.0 * dir
	start("go")

func fish(delta: float) -> void:
	if act != "go":
		if wait > 0.0: return
		start("go"); visible = true; hop_v = sqrt(2.0 * 1250.0 * (SEA - goal.y)); dir = -dir; spr.flip_h = dir < 0
		splash()
	position.y -= hop_v * delta; hop_v -= 1250.0 * delta
	spr.frame = 0 if hop_v > 0.0 else 1
	spr.rotation = -dir * atan2(hop_v, 330.0) * 0.8
	if position.y >= SEA and hop_v < 0.0: position.y = SEA; visible = false; wait = 1.3; splash(); start("")
func splash() -> void:
	level.fx.burst(Vector2(position.x, level.sea + 4), level.style.foam, 7)
	if absf(level.player.position.x - position.x) < 520.0: Sfx.play("splash", 1.6)

func touch(p: Player) -> void:
	if not visible or not p.alive() or not box().intersects(p.box()): return
	var middle := position.y - hop - h * 0.45
	if p.velocity.y > 40.0 and p.prev_y <= middle + 14.0 or (p.velocity.y > 200.0 and p.position.y < middle):
		if act == "guard" and stun <= 0.0: p.bounce(560.0); p.safe = maxf(p.safe, 0.25); Sfx.play("boing"); level.fx.text(position + Vector2(0, -h - 30), Loc.t("boing"))
		else: beaten(p)
	elif stun <= 0.0 and p.safe <= 0.0:
		p.hurt(position.x)
		if kind in ["chicken", "monkey", "goose", "cat", "bat", "crab"]: Sfx.play(kind)

func beaten(p: Player) -> void:
	dead = true
	spr.frame = info.flat
	spr.rotation = 0.0
	spr.position = Vector2(0, 0.0 if not info.has("mid") else -20.0)
	position.y -= hop
	p.bounce(720.0 if Input.is_action_pressed("jump") else 470.0)
	Sfx.play("stomp")
	level.fx.burst(position + Vector2(0, -h * 0.6), Color("ffe27a"), 10)
	if one_way: return                                             # a boss makes these without end: no coins, no goal
	level.fx.text(position + Vector2(0, -h - 20), "+1")
	level.add_coins(1); Save.count("stomps")

func stunned() -> void:
	if dead or kind == "fish": return
	stun = 3.2; hop = 0.0; hop_v = 0.0; act = ""; wait = 0.8; spr.position = Vector2(0, 0.0 if not info.has("mid") else -h / 2)
	if kind == "bat": home = position
