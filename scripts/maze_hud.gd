extends "res://scripts/ride_hud.gd"
## The glass of the maze: hearts, coins, map pieces, paper balls, time, hints, an arrow to the next goal.
var balls: Label
func _ready() -> void:
	mark = ["maze/map", "maze/map"]; again_key = "m_again"; super._ready()
	if ride.map.rows: hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); hint.grow_horizontal = Control.GROW_DIRECTION_BOTH; hint.add_theme_font_size_override("font_size", 24); hint.offset_top = -38; hint.offset_bottom = -4
	top.add_child(UiKit.icon("maze/tube", 44)); balls = UiKit.label("5", 28); top.add_child(balls); refresh()
func make_touch() -> Control: var t := preload("res://scripts/maze_touch.gd").new(); t.maze = ride; return t
func refresh() -> void:
	super.refresh(); if balls != null: balls.text = str(ride.ammo)
	for i in 3: chests[i].modulate = Color.WHITE if (ride.treasures >> i) & 1 else Color(0.35, 0.32, 0.42, 0.75)
func _process(_d: float) -> void:
	bar.queue_redraw(); var left := maxi(0, int(ride.info.time - ride.time)); if left != last: last = left; score.text = "%d:%02d" % [left / 60, left % 60]
	hint.visible = ride.hint != "" and not ride.over
	if hint.visible: var k: String = ride.hint + ("_t" if Loc.touch() and Loc.T.has(ride.hint + "_t") else ""); hint.text = Loc.t(k)
func _draw_bar() -> void:                                               # the arrow
	if ride.over or ride.down > 0.0: return
	if ride.map.rows:                                                   # all is in view: only at the start an arrow shows where Bimo is
		if ride.safe <= 0.0: return
		var b: Vector2 = ride.get_viewport().get_canvas_transform() * (ride.bimo + Vector2(0, -125)) + Vector2(0, -6 - absf(sin(ride.clock * 6.0)) * 8.0)
		for q in [[1.3, UiKit.BROWN], [0.9, Color("ffc531")]]: bar.draw_colored_polygon(PackedVector2Array([b + Vector2(0, 4 * q[0]), b + Vector2(-15 * q[0], -19 * q[0]), b + Vector2(15 * q[0], -19 * q[0])]), q[1])
		return
	var goal: Vector2 = ride.gate_at + Vector2(0, -60); var near := INF
	for i in ride.items: if i.kind == "map" and i.node.visible and ride.bimo.distance_to(i.pos) < near: goal = i.pos; near = ride.bimo.distance_to(goal)
	var at: Vector2 = ride.get_viewport().get_canvas_transform() * goal; var r := Rect2(Vector2(70, 150), bar.size - Vector2(140, 330))
	if r.grow(40).has_point(at): return
	var m := bar.size / 2; var d := (at - m).normalized(); var k := minf(r.size.x / 2 / maxf(absf(d.x), 0.001), r.size.y / 2 / maxf(absf(d.y), 0.001)); var p := r.get_center() + d * k; var n := d.orthogonal(); var beat := 1.0 + sin(ride.clock * 5.0) * 0.08
	for q in [[1.25, UiKit.BROWN], [0.92, Color("ffc531")]]: var s: float = 26.0 * q[0] * beat; bar.draw_colored_polygon(PackedVector2Array([p + d * s, p - d * s * 0.7 + n * s * 0.9, p - d * s * 0.25, p - d * s * 0.7 - n * s * 0.9]), q[1])
func again() -> void: leave(); Game.play_maze(ride.ride)
