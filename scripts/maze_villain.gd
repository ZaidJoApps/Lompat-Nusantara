extends Node2D
## A villain of the maze. calm = walks his round, look = noticed something, alarm = runs after Bimo, search = looks where
## he last saw or heard him, dizzy = hit by a wet paper ball, laugh = caught him.
const KIND := {"guard": {"calm": 90.0, "run": 172.0, "ears": 1.0, "wait": 0.6}, "thief": {"calm": 105.0, "run": 188.0, "ears": 1.7, "wait": 1.3}, "chaser": {"calm": 82.0, "run": 215.0, "ears": 1.0, "wait": 0.9}}
const FAR := 5.0 * MazeGrid.T
const WIDE := 0.58                  # half of the light cone
const NOTICE := 0.6
var kind := "guard"
var route: Array
var maze: Node
var grid: MazeGrid
var state := "calm"
var time := 0.0
var goal_at := 0                    # next place of the round
var goal: Vector2i
var path: Array = []
var face := PI / 2
var notice := 0.0
var sees := false
var unseen := 0.0
var last: Vector2i
var walked := 0.0
var moving := false
var sprite: Sprite2D
var cone: Node2D
var sign: Node2D

func _ready() -> void:
	sprite = Sprite2D.new(); sprite.texture = load("res://assets/maze/%s.png" % kind); sprite.hframes = 8; sprite.vframes = 2; sprite.offset.y = -116; sprite.scale = Vector2.ONE * 0.5; add_child(sprite)
	sign = Node2D.new(); sign.z_index = 30; sign.draw.connect(_draw_sign); add_child(sign)
	cone = Node2D.new(); cone.draw.connect(_draw_cone); home()
func home() -> void:
	position = MazeGrid.mid(route[0]); state = "calm"; time = 0.0; goal_at = 1; notice = 0.0; sees = false; path = []; walk_to(route[1]); face = (MazeGrid.mid(path[1]) - position).angle() if path.size() > 1 else 0.0
func walk_to(t: Vector2i) -> void:
	if t == goal and not path.is_empty(): return
	goal = t; var here := MazeGrid.tile(position); path = grid.way(here, t)
	if path.size() > 1 and position.distance_to(MazeGrid.mid(path[1])) < MazeGrid.T + 2.0: path.pop_front()       # no step back to the middle of this tile
func become(s: String) -> void:
	if state == s: return
	state = s; time = 0.0; path = []

func can_see() -> bool:
	if maze.safe > 0.0: return false
	if maze.tucked: return maze.hide_known and state == "alarm"
	var to: Vector2 = maze.bimo - position; var d := to.length()
	if d > FAR: return false
	if d > MazeGrid.T * 0.8 and absf(angle_difference(face, to.angle())) > WIDE: return false
	return grid.clear(position, maze.bimo)
func hear(at: Vector2i, tiles: float) -> void:
	if state in ["alarm", "dizzy", "laugh"] or position.distance_to(MazeGrid.mid(at)) > tiles * MazeGrid.T * KIND[kind].ears: return
	if state != "search": Sfx.play("notice")
	become("search"); path = []; last = at; time = 0.0
func hit() -> void: become("dizzy"); notice = 0.0; sees = false

func step(delta: float) -> void:
	time += delta; moving = false
	if state in ["dizzy", "laugh"]:
		sees = false
		if state == "dizzy" and time > 3.0: last = MazeGrid.tile(position); become("search")
		return
	sees = can_see(); unseen = 0.0 if sees else unseen + delta
	if state != "alarm":
		if sees: notice += delta / NOTICE * (1.6 if position.distance_to(maze.bimo) < FAR * 0.4 else 1.0)
		else: notice = maxf(0.0, notice - delta / 1.2)
		if notice >= 1.0: become("alarm"); notice = 0.0; Sfx.play("alarm"); maze.alarms += 1
		elif sees and state == "calm": become("look"); Sfx.play("notice")
	match state:
		"calm":
			if path.is_empty():
				if time < KIND[kind].wait: turn(face + sin(time * 5.0) * 0.6, delta * 0.4); return
				goal_at = (goal_at + 1) % route.size() if goal == route[goal_at] and MazeGrid.tile(position) == goal else goal_at; walk_to(route[goal_at])
			if follow(delta, KIND[kind].calm): time = 0.0
		"look":
			turn((maze.bimo - position).angle() if sees else face, delta)
			if not sees and notice <= 0.0: last = MazeGrid.tile(maze.bimo) if time < 1.0 else MazeGrid.tile(position); become("search")
		"alarm":
			if unseen < 1.1: last = maze.access if maze.tucked else MazeGrid.tile(maze.bimo)
			if unseen > 1.1 and path.is_empty(): become("search"); return
			if goal != last or path.is_empty(): path = []; walk_to(last)
			var d := position.distance_to(maze.bimo)
			if sees and d < MazeGrid.T * 1.2 and not maze.tucked: path = []; turn((maze.bimo - position).angle(), delta * 2.0); position = grid.push_out(position.move_toward(maze.bimo, KIND[kind].run * delta), 26.0); walked += KIND[kind].run * delta; moving = true
			else: follow(delta, KIND[kind].run)
			if (d < 50.0 and not maze.tucked) or (maze.tucked and maze.hide_known and MazeGrid.tile(position) == maze.access): maze.caught(self)
		"search":
			if path.is_empty() and MazeGrid.tile(position) != last and time < 0.1: goal = Vector2i(-1, -1); walk_to(last)
			if not path.is_empty():
				follow(delta, KIND[kind].calm * 1.35)
				if path.is_empty(): time = 1.0
			else:
				turn(face + (1.6 if fmod(time, 2.4) < 1.2 else -1.6), delta * 0.5)
				if time > 3.8: become("calm"); goal = Vector2i(-1, -1); walk_to(route[goal_at])

func follow(delta: float, speed: float) -> bool:                        # true = arrived
	if path.is_empty(): return false
	var to := MazeGrid.mid(path[0]); var a := (to - position).angle(); turn(a, delta * (2.0 if state == "alarm" else 1.0))
	position = position.move_toward(to, speed * delta); walked += speed * delta; moving = true
	if position.distance_to(to) < 1.0: path.pop_front()
	return path.is_empty()
func turn(to: float, delta: float) -> void: face = rotate_toward(face, to, 4.2 * delta)

func _process(_d: float) -> void:
	var d := Vector2.from_angle(face); var f := int(walked / 30.0) % 4 if moving else (0 if absf(d.x) < 0.75 else 1)
	sprite.flip_h = false
	if state == "dizzy": sprite.frame = 14; sprite.rotation = sin(time * 6.0) * 0.08
	elif state == "laugh": sprite.frame = 15; sprite.rotation = 0.0
	elif state == "look": sprite.frame = 13; sprite.rotation = 0.0
	else:
		sprite.rotation = 0.0
		if absf(d.x) >= 0.75: sprite.frame = 8 + f; sprite.flip_h = d.x < 0.0
		elif d.y > 0.0: sprite.frame = 12 if state == "search" and not moving else f
		else: sprite.frame = 4 + f
	sprite.position.y = -absf(sin(walked / 30.0 * PI)) * 3.0 if moving else 0.0
	cone.position = position; cone.queue_redraw(); sign.queue_redraw()
func _draw_cone() -> void:
	if state in ["dizzy", "laugh"]: return
	var c: Color = {"calm": Color(1, 0.92, 0.52), "look": Color(1, 0.82, 0.2), "search": Color(1, 0.82, 0.2), "alarm": Color(1, 0.25, 0.15)}[state]
	var p := PackedVector2Array([Vector2.ZERO]); var k := PackedColorArray([Color(c, 0.66)])
	for i in 19: var a := face - WIDE + WIDE * 2.0 * i / 18.0; var r := grid.ray(position, Vector2.from_angle(a), FAR); p.append(Vector2.from_angle(a) * r); k.append(Color(c, lerpf(0.66, 0.24, r / FAR)))
	var n := PackedInt32Array(); for i in range(1, 19): n.append_array([0, i, i + 1])
	RenderingServer.canvas_item_add_triangle_array(cone.get_canvas_item(), n, p, k)
func _draw_sign() -> void:
	var s: String = {"calm": "", "look": "?", "search": "?", "alarm": "!", "dizzy": "", "laugh": ""}[state]; var at := Vector2(0, -132)
	if state == "dizzy":
		for i in 3: var a := time * 5.0 + i * TAU / 3; sign.draw_circle(Vector2(cos(a) * 30, -118 + sin(a) * 9), 5, Color("ffd83d"))
	if s != "":
		sign.draw_circle(at, 20, UiKit.BROWN); sign.draw_circle(at, 16, Color("ff4b38") if s == "!" else Color("ffc531"))
		sign.draw_string(UiKit.font(), at + Vector2(-UiKit.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x / 2, 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
	if notice > 0.0 and state != "alarm": sign.draw_arc(at, 23, -PI / 2, -PI / 2 + TAU * minf(1.0, notice), 24, Color("ff4b38"), 6.0, true)
