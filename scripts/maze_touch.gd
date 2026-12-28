extends Control
## Left half = a thumb stick that starts where the thumb lands (up / down = ladders). Right: JUMP, POP and HIDE.
const REACH := 70.0
const AXES := [["left", Vector2.LEFT, 0.28], ["right", Vector2.RIGHT, 0.28], ["go_up", Vector2.UP, 0.62], ["go_down", Vector2.DOWN, 0.72]]
var maze: Node
var stick := Vector2.ZERO
var stick_finger := -1
var from := Vector2.ZERO
var fingers := {}
var held := {}
func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_PAUSABLE
func spots() -> Dictionary: return {"jump": [Vector2(size.x - 112, size.y - 108), 80.0], "special": [Vector2(size.x - 276, size.y - 86), 62.0], "hide": [Vector2(size.x - 104, size.y - 268), 56.0]}
func push(v: Vector2) -> void:
	stick = v
	for a in AXES:
		var on: bool = v.dot(a[1]) > a[2]
		if on and not held.has(a[0]): held[a[0]] = true; Input.action_press(a[0])
		elif not on and held.has(a[0]): held.erase(a[0]); Input.action_release(a[0])
	queue_redraw()
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index == stick_finger: stick_finger = -1; push(Vector2.ZERO)
			if fingers.has(e.index): Input.action_release(fingers[e.index]); fingers.erase(e.index)
		elif e.position.y > 100.0:
			var p: Vector2 = e.position - global_position
			if p.x < size.x / 2:
				if stick_finger < 0: stick_finger = e.index; from = p; push(Vector2.ZERO)
			else:
				var s := spots(); var best := ""; var near := 1.45
				for a in s: var k: float = p.distance_to(s[a][0]) / s[a][1]; if k < near: near = k; best = a
				if best != "": fingers[e.index] = best; Input.action_press(best)
		queue_redraw()
	elif e is InputEventScreenDrag and e.index == stick_finger:
		var d: Vector2 = e.position - global_position - from
		if d.length() > REACH * 1.3: from += d - d.limit_length(REACH * 1.3)          # the stick follows a thumb that wanders off
		push((d / REACH).limit_length(1.0))
func release_all() -> void:
	stick_finger = -1; push(Vector2.ZERO)
	for a in fingers.values(): Input.action_release(a)
	fingers.clear(); queue_redraw()
func _exit_tree() -> void: release_all()
var was := []
func _process(_d: float) -> void: var now := [maze.ammo, maze.can_hide(), maze.tucked]; if now != was: was = now; queue_redraw()
func _draw() -> void:
	var ink := Color(0.29, 0.14, 0.06, 0.85); var c := from if stick_finger >= 0 else Vector2(150, size.y - 140)
	draw_circle(c, 88, Color(1, 0.96, 0.84, 0.20)); draw_arc(c, 86, 0, TAU, 48, Color(ink, 0.55), 5.0, true)
	for a in AXES: var p: Vector2 = c + a[1] * 68; var n: Vector2 = a[1].orthogonal(); draw_colored_polygon(PackedVector2Array([p + a[1] * 12, p + n * 11, p - n * 11]), Color(ink, 0.6))
	draw_circle(c + stick * REACH * 0.8, 38, Color(1, 0.96, 0.84, 0.62)); draw_arc(c + stick * REACH * 0.8, 36, 0, TAU, 32, ink, 4.0, true)
	var s := spots()
	for a in s:
		var can: bool = a == "jump" or (maze.ammo > 0 if a == "special" else (maze.tucked or maze.can_hide())); if a == "hide" and not can: continue
		var p: Vector2 = s[a][0]; var r: float = s[a][1]; var down: bool = a in fingers.values(); if down: p.y += 4
		draw_circle(p + Vector2(0, 6), r, Color(0.2, 0.09, 0.03, 0.35)); draw_circle(p, r, Color(1, 0.86, 0.35, 0.85) if a == "hide" else Color(1, 0.96, 0.84, (0.62 if down else 0.38) if can else 0.18)); draw_arc(p, r - 3, 0, TAU, 40, Color(ink, 0.85 if can else 0.3), 5.0, true)
		if a == "special": draw_texture_rect(preload("res://assets/maze/tube.png"), Rect2(p + Vector2(-15, -48), Vector2(30, 58)), false, Color(1, 1, 1, 1.0 if can else 0.4))
		if a == "jump": draw_colored_polygon(PackedVector2Array([p + Vector2(0, -42), p + Vector2(32, -6), p + Vector2(-32, -6)]), ink)
		var w := Loc.t("jump_b") if a == "jump" else (Loc.t("m_pop") if a == "special" else Loc.t("m_out" if maze.tucked else "m_hide")); var px := 22 if a == "jump" else 18
		draw_string(UiKit.font(), p + Vector2(-UiKit.font().get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, 7 if a == "hide" else (26 if a == "jump" else 34)), w, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(ink, 1.0 if can else 0.45))
