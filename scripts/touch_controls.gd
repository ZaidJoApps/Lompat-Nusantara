extends Control
## Two thumbs: left / right arrows on the left, JUMP and the angklung on the right. Every finger is followed by its own
## number, so running and jumping together works and a thumb may slide from one arrow to the other.
const SIZE := 66.0
var level: Node
var fingers := {}                   # finger number -> action
var icon: Texture2D = preload("res://assets/ui/angklung.png")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE

func spots() -> Dictionary:
	return {"left": [Vector2(100, size.y - 96), SIZE], "right": [Vector2(256, size.y - 96), SIZE], "jump": [Vector2(size.x - 112, size.y - 108), 80.0], "special": [Vector2(size.x - 272, size.y - 84), 54.0]}

func hit(p: Vector2) -> String:
	p -= global_position
	var best := ""; var near := 1.0
	var s := spots()
	for a in s:
		var k: float = p.distance_to(s[a][0]) / (s[a][1] * 1.45)      # the touch area is larger than the picture
		if k < near: near = k; best = a
	return best

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if e is InputEventScreenTouch: hold(e.index, hit(e.position) if e.pressed else "")
	elif e is InputEventScreenDrag and fingers.has(e.index):
		var a := hit(e.position)
		if fingers[e.index] in ["left", "right"] and a in ["left", "right"]: hold(e.index, a)

func hold(finger: int, action: String) -> void:
	var old: String = fingers.get(finger, "")
	if old == action: return
	fingers.erase(finger)
	if old != "" and not old in fingers.values(): Input.action_release(old)
	if action != "": fingers[finger] = action; Input.action_press(action)
	queue_redraw()

func release_all() -> void:
	for a in fingers.values(): Input.action_release(a)
	fingers.clear(); queue_redraw()
func _exit_tree() -> void: release_all()

var last_wait := -1.0
func _process(_d: float) -> void:
	var w: float = level.player.shake_wait
	if w != last_wait: last_wait = w; queue_redraw()

func _draw() -> void:
	var s := spots(); var on := fingers.values()
	for a in s:
		var c: Vector2 = s[a][0]; var r: float = s[a][1]; var down: bool = a in on
		if down: c.y += 4
		draw_circle(c + Vector2(0, 6), r, Color(0.2, 0.09, 0.03, 0.35))
		draw_circle(c, r, Color(1, 0.96, 0.84, 0.62 if down else 0.36))
		draw_arc(c, r - 3, 0, TAU, 40, Color(0.29, 0.14, 0.06, 0.7), 5.0, true)
		if a in ["left", "right"]:
			var d := -1.0 if a == "left" else 1.0
			draw_colored_polygon(PackedVector2Array([c + Vector2(26 * d, 0), c + Vector2(-14 * d, -28), c + Vector2(-14 * d, 28)]), Color(0.29, 0.14, 0.06, 0.85))
		elif a == "jump":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -42), c + Vector2(32, -6), c + Vector2(-32, -6)]), Color(0.29, 0.14, 0.06, 0.85))
			var t := Loc.t("jump_b"); var x := UiKit.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			draw_string(UiKit.font(), c + Vector2(-x / 2, 26), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.29, 0.14, 0.06, 0.9))
		else:
			var wait: float = level.player.shake_wait / Player.SHAKE_COOLDOWN
			draw_texture_rect(icon, Rect2(c - Vector2(32, 35), Vector2(64, 70)), false, Color(1, 1, 1, 0.4 if wait > 0 else 0.95))
			if wait > 0: draw_arc(c, r - 3, -PI / 2, -PI / 2 + TAU * (1.0 - wait), 40, Color("ffc531"), 7.0, true)
