extends Control
## Left half = a thumb stick that starts where the thumb lands. Right: HIDE and POP.
const REACH := 74.0
var maze: Node
var stick := Vector2.ZERO
var stick_finger := -1
var from := Vector2.ZERO
var fingers := {}
func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_PAUSABLE
func spots() -> Dictionary: return {"special": [Vector2(size.x - 112, size.y - 108), 80.0], "hide": [Vector2(size.x - 282, size.y - 88), 64.0]}
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index == stick_finger: stick_finger = -1; stick = Vector2.ZERO
			if fingers.has(e.index): Input.action_release(fingers[e.index]); fingers.erase(e.index)
		elif e.position.y > 100.0:
			var p: Vector2 = e.position - global_position
			if p.x < size.x / 2:
				if stick_finger < 0: stick_finger = e.index; from = p; stick = Vector2.ZERO
			else:
				var s := spots(); var a := "special" if p.distance_to(s.special[0]) < p.distance_to(s.hide[0]) + 16.0 else "hide"
				if p.distance_to(s[a][0]) < s[a][1] * 1.5: fingers[e.index] = a; Input.action_press(a)
		queue_redraw()
	elif e is InputEventScreenDrag and e.index == stick_finger:
		var d: Vector2 = e.position - global_position - from
		if d.length() > REACH * 1.4: from += d - d.limit_length(REACH * 1.4)          # the stick follows a thumb that wanders off
		stick = (d / REACH).limit_length(1.0) if d.length() > 14.0 else Vector2.ZERO; queue_redraw()
func release_all() -> void:
	stick = Vector2.ZERO; stick_finger = -1
	for a in fingers.values(): Input.action_release(a)
	fingers.clear(); queue_redraw()
func _exit_tree() -> void: release_all()
var was := []
func _process(_d: float) -> void: var now := [maze.ammo, maze.can_hide(), maze.tucked]; if now != was: was = now; queue_redraw()
func _draw() -> void:
	var ink := Color(0.29, 0.14, 0.06, 0.85); var c := from if stick_finger >= 0 else Vector2(150, size.y - 140)
	draw_circle(c, 92, Color(1, 0.96, 0.84, 0.22)); draw_arc(c, 90, 0, TAU, 48, Color(ink, 0.55), 5.0, true); draw_circle(c + stick * REACH, 42, Color(1, 0.96, 0.84, 0.62)); draw_arc(c + stick * REACH, 40, 0, TAU, 32, ink, 4.0, true)
	var s := spots()
	for a in s:
		var on: bool = maze.ammo > 0 if a == "special" else (maze.tucked or maze.can_hide()); var p: Vector2 = s[a][0]; var r: float = s[a][1]; var down: bool = a in fingers.values()
		draw_circle(p + Vector2(0, 6), r, Color(0.2, 0.09, 0.03, 0.35)); draw_circle(p, r, Color(1, 0.86, 0.35, 0.80) if on and a == "hide" else Color(1, 0.96, 0.84, (0.62 if down else 0.45) if on else 0.18)); draw_arc(p, r - 3, 0, TAU, 40, Color(ink, 0.85 if on else 0.3), 5.0, true)
		if a == "special": var tex: Texture2D = preload("res://assets/maze/tube.png"); draw_texture_rect(tex, Rect2(p + Vector2(-20, -58), Vector2(40, 76)), false, Color(1, 1, 1, 1.0 if on else 0.4))
		var w := Loc.t("m_pop") if a == "special" else Loc.t("m_out" if maze.tucked else "m_hide"); draw_string(UiKit.font(), p + Vector2(-UiKit.font().get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x / 2, 44 if a == "special" else 8), w, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(ink, 1.0 if on else 0.45))
