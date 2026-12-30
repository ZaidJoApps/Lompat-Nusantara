extends Node2D
## A villain of the maze. calm = walks his round, look = noticed something, alarm = runs after Bimo, search = looks where
## he last saw or heard him, dizzy = hit by a wet paper ball or jumped on, laugh = caught him. Origin = his feet.
const KIND := {"guard": {"calm": 95.0, "run": 235.0, "ears": 1.0, "wait": 0.8}, "thief": {"calm": 115.0, "run": 245.0, "ears": 1.7, "wait": 1.4}, "chaser": {"calm": 90.0, "run": 268.0, "ears": 1.0, "wait": 1.1}}
const FAR := 450.0
const WIDE := 0.30                  # half of the light cone
const TILT := 0.05                  # the lamp points a little down
const EYE := Vector2(0, -74)
const NOTICE := 0.6
var kind := "guard"
var route: Array                    # Vector2
var maze: Node
var map: MazeMap
var state := "calm"
var time := 0.0
var goal_at := 0
var path: Array = []
var ladder := -1
var face := 1.0
var notice := 0.0
var sees := false
var unseen := 0.0
var last := Vector2.ZERO            # where he thinks Bimo is
var plan := 0.0
var walked := 0.0
var moving := false
var climbed := 0.0
var back: Sprite2D                  # on a ladder (tools/climb_rig.py villains)
var sprite: Sprite2D
var cone: Node2D
var sign: Node2D

func _ready() -> void:
	sprite = Sprite2D.new(); sprite.texture = load("res://assets/maze/%s.png" % kind); sprite.hframes = 8; sprite.vframes = 2; sprite.offset.y = -116; sprite.scale = Vector2.ONE * 0.5; add_child(sprite)
	back = Sprite2D.new(); back.texture = load("res://assets/maze/climb_%s.png" % kind); back.hframes = 8; back.offset.y = -116; back.scale = sprite.scale; back.visible = false; add_child(back)
	sign = Node2D.new(); sign.z_index = 30; sign.draw.connect(_draw_sign); add_child(sign); if map.rows: sign.scale = Vector2.ONE * 1.7; sign.position.y = 70
	cone = Node2D.new(); cone.position = EYE; cone.z_index = -1; cone.draw.connect(_draw_cone); add_child(cone); home()
func home() -> void:
	position = route[0]; state = "calm"; time = 0.0; goal_at = 1; notice = 0.0; sees = false; ladder = -1; go(route[1]); if not path.is_empty(): face = signf(path[0].x - position.x)
	reset_physics_interpolation()
func go(to: Vector2) -> void: path = map.way(position, to, ladder)
func become(s: String) -> void:
	if state == s: return
	state = s; time = 0.0; path = []

func can_see() -> bool:
	if maze.safe > 0.0: return false
	if maze.tucked: return maze.hide_known and state == "alarm"
	var to: Vector2 = maze.bimo + Vector2(0, -48) - position - EYE; var d := to.length()
	if d > FAR or absf(maze.bimo.y - position.y) > 150.0: return false
	if d > 85.0 and (signf(to.x) != face or absf(angle_difference(Vector2(face, TILT * 1.0).angle(), to.angle())) > WIDE + 0.05): return false
	return map.clear(position + EYE, position + EYE + to)
func hear(at: Vector2, far: float) -> void:
	if state in ["alarm", "dizzy", "laugh"] or absf(at.x - position.x) + absf(at.y - position.y) * 1.2 > far * KIND[kind].ears: return
	if state != "search": Sfx.play("notice")
	state = "search"; path = []; last = at; time = 0.0; plan = 0.0; go(last)
func hit() -> void: become("dizzy"); notice = 0.0; sees = false

func step(delta: float) -> void:
	time += delta; plan -= delta; moving = false
	if state in ["dizzy", "laugh"]:
		sees = false
		if state == "dizzy" and time > 3.0: last = position; become("search"); time = 1.0
		return
	sees = can_see(); unseen = 0.0 if sees else unseen + delta
	if state != "alarm":
		if sees: notice += delta / NOTICE * (1.6 if position.distance_to(maze.bimo) < FAR * 0.4 else 1.0)
		else: notice = maxf(0.0, notice - delta / 1.2)
		if notice >= 1.0: become("alarm"); notice = 0.0; plan = 0.0; Sfx.play("alarm"); maze.alarms += 1
		elif sees and state == "calm" and ladder < 0: become("look"); last = maze.bimo; Sfx.play("notice")
	match state:
		"calm":
			if path.is_empty():
				if time < KIND[kind].wait: return
				goal_at = (goal_at + 1) % route.size() if position.distance_to(route[goal_at]) < 4.0 else goal_at; go(route[goal_at])
			if follow(delta, KIND[kind].calm): time = 0.0
		"look":
			if sees: last = maze.bimo; face = signf(last.x - position.x) if absf(last.x - position.x) > 4.0 else face
			elif notice <= 0.0: become("search"); go(last)
		"alarm":
			if unseen < 0.7: last = maze.heading()
			elif path.is_empty(): become("search"); time = 1.0; return
			var same := ladder < 0 and map.seg_at(last) == map.seg_at(position)
			if same and unseen < 0.7: path = [] if absf(last.x - position.x) < 6.0 else [Vector2(map.ground(last).x, position.y)]
			elif plan <= 0.0 and unseen < 0.7: plan = 0.4; go(last)
			follow(delta, KIND[kind].run)
			if absf(position.x - maze.bimo.x) < (30.0 if maze.tucked else 42.0) and absf(position.y - maze.bimo.y) < 72.0 and (not maze.tucked or maze.hide_known): maze.caught(self)
		"search":
			if not path.is_empty():
				follow(delta, KIND[kind].calm * 1.45)
				if path.is_empty(): time = 1.0
			else:
				if fmod(time, 1.2) < delta: face = -face
				if time > 4.6: become("calm"); go(route[goal_at])

func follow(delta: float, speed: float) -> bool:                        # true = arrived
	if path.is_empty(): return false
	var to: Vector2 = path[0]; var climb := absf(to.y - position.y) > 1.0
	if climb and ladder < 0:
		for i in map.ladders.size(): if absf(map.ladders[i].x - position.x) < 3.0 and minf(to.y, position.y) >= map.ladders[i].high - 3.0 and maxf(to.y, position.y) <= map.ladders[i].low + 3.0: ladder = i
	if not climb: ladder = -1; if absf(to.x - position.x) > 1.0: face = signf(to.x - position.x)
	var s := speed * (0.8 if climb else 1.0) * delta; var y := position.y; position = position.move_toward(to, s); walked += s; climbed += y - position.y; moving = true
	if position.distance_to(to) < 1.0:
		path.pop_front()
		if climb: ladder = -1
	return path.is_empty()
func lift() -> float:                                                    # he hops over crates
	var h := 0.0
	if ladder < 0: for c in map.crates: if absf(c.end.y - position.y) < 4.0: h = maxf(h, 74.0 * (1.0 - smoothstep(36.0, 92.0, absf(c.get_center().x - position.x))))
	return h

func _process(_d: float) -> void:
	var f := int(walked / 30.0) % 4 if moving else 1; sprite.flip_h = false; sprite.rotation = 0.0
	if state == "dizzy": sprite.frame = 14; sprite.rotation = sin(time * 6.0) * 0.08
	elif state == "laugh": sprite.frame = 15
	elif state == "look": sprite.frame = 13
	elif ladder >= 0: back.frame = posmod(floori(climbed / 11.0), 8)
	elif state == "search" and not moving and fmod(time, 1.2) > 0.6: sprite.frame = 12
	else: sprite.frame = 8 + f; sprite.flip_h = face < 0.0
	back.visible = ladder >= 0 and not state in ["dizzy", "laugh", "look"]; sprite.visible = not back.visible
	sprite.position.y = -lift() - (absf(sin(walked / 30.0 * PI)) * 3.0 if moving and ladder < 0 else 0.0)
	cone.visible = ladder < 0 and not state in ["dizzy", "laugh"] and absf(position.x - maze.bimo.x) < 1500.0 and absf(position.y - maze.bimo.y) < 800.0
	if cone.visible: cone.queue_redraw()
	sign.queue_redraw()
func _draw_cone() -> void:
	var c: Color = {"calm": Color(1, 0.90, 0.48), "look": Color(1, 0.78, 0.2), "search": Color(1, 0.78, 0.2), "alarm": Color(1, 0.25, 0.15)}[state]
	var eye := position + EYE; var floors := map.segs.filter(func(s): return s.y > eye.y - 200.0 and s.y < eye.y + 260.0 and s.b > eye.x - FAR and s.a < eye.x + FAR); var boxes := map.boxes.filter(func(b): return absf(b.end.y - position.y) < 4.0 and b.position.x < eye.x + FAR and b.end.x > eye.x - FAR)
	var p := PackedVector2Array([Vector2(face * 14, 0)]); var k := PackedColorArray([Color(c, 0.60)])
	for i in 15: var d := Vector2.from_angle(TILT - WIDE + WIDE * 2.0 * i / 14.0); d.x *= face; var r := map.ray(eye, d, FAR, floors, boxes); p.append(d * r); k.append(Color(c, lerpf(0.60, 0.06, r / FAR)))
	var n := PackedInt32Array(); for i in range(1, 15): n.append_array([0, i, i + 1])
	RenderingServer.canvas_item_add_triangle_array(cone.get_canvas_item(), n, p, k)
func _draw_sign() -> void:
	var s: String = {"calm": "", "look": "?", "search": "?", "alarm": "!", "dizzy": "", "laugh": ""}[state]; var at := Vector2(0, -132 - lift())
	if state == "dizzy":
		for i in 3: var a := time * 5.0 + i * TAU / 3; sign.draw_circle(Vector2(cos(a) * 30, -118 + sin(a) * 9), 5, Color("ffd83d"))
	if s != "":
		sign.draw_circle(at, 20, UiKit.BROWN); sign.draw_circle(at, 16, Color("ff4b38") if s == "!" else Color("ffc531"))
		sign.draw_string(UiKit.font(), at + Vector2(-UiKit.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x / 2, 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
	if notice > 0.0 and state != "alarm": sign.draw_arc(at, 23, -PI / 2, -PI / 2 + TAU * minf(1.0, notice), 24, Color("ff4b38"), 6.0, true)
