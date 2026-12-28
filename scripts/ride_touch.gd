extends Control
## The whole left half = DUCK, the whole right half = JUMP; the two drawn buttons only show where the thumbs belong.
var fingers := {}
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_PAUSABLE
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused or not e is InputEventScreenTouch: return
	if e.pressed and e.position.y < 100.0: return                       # hearts and the pause button
	hold(e.index, ("duck" if e.position.x < get_viewport_rect().size.x / 2 else "jump") if e.pressed else "")
func hold(finger: int, action: String) -> void:
	var old: String = fingers.get(finger, ""); fingers.erase(finger)
	if old != "" and not old in fingers.values(): Input.action_release(old)
	if action != "": fingers[finger] = action; Input.action_press(action)
	queue_redraw()
func release_all() -> void:
	for a in fingers.values(): Input.action_release(a)
	fingers.clear(); queue_redraw()
func _exit_tree() -> void: release_all()
func _draw() -> void:
	for a in ["duck", "jump"]:
		var down: bool = a in fingers.values(); var c := Vector2(112 if a == "duck" else size.x - 112, size.y - 108 + (4 if down else 0)); var ink := Color(0.29, 0.14, 0.06, 0.85); var s := 1.0 if a == "jump" else -1.0
		draw_circle(c + Vector2(0, 6), 80, Color(0.2, 0.09, 0.03, 0.35)); draw_circle(c, 80, Color(1, 0.96, 0.84, 0.62 if down else 0.36)); draw_arc(c, 77, 0, TAU, 40, ink, 5.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -24 - 18 * s), c + Vector2(32, -24 + 18 * s), c + Vector2(-32, -24 + 18 * s)]), ink)
		var t := Loc.t(a + "_b"); draw_string(UiKit.font(), c + Vector2(-UiKit.font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x / 2, 28), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
