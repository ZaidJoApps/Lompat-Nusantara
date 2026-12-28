extends CanvasLayer
## The glass of a ride: hearts, coins, treasures, points, the way to the gate, hints, pause, thumbs, and the end board.
var ride: Node
var root: Control
var top: HBoxContainer
var hearts: Array = []
var chests: Array = []
var coins: Label
var score: Label
var hint: Label
var bar: Control
var menu: VBoxContainer
var touch: Control
var ended := false
var mark := ["ui/chest_open", "ui/chest"]      # picture of a treasure: found, not found
var again_key := "r_again"
var face: Texture2D = preload("res://assets/chars/bimo.png")

func _ready() -> void:
	layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	if Loc.touch(): touch = make_touch(); root.add_child(touch)
	top = HBoxContainer.new(); top.position = Vector2(20, 14); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_theme_constant_override("separation", 6); root.add_child(top)
	for i in 3: var h := UiKit.icon("ui/heart", 42); hearts.append(h); top.add_child(h)
	var gap := Control.new(); gap.custom_minimum_size.x = 14; top.add_child(gap)
	top.add_child(UiKit.icon("ui/coin", 42)); coins = UiKit.label("0", 28); coins.custom_minimum_size.x = 58; top.add_child(coins)
	for i in 3: var c := UiKit.icon(mark[1], 38); chests.append(c); top.add_child(c)
	score = UiKit.label("0", 40, Color("ffe27a"), 12); score.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); score.grow_horizontal = Control.GROW_DIRECTION_BOTH; score.offset_top = 6; root.add_child(score)
	bar = Control.new(); bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; bar.draw.connect(_draw_bar); root.add_child(bar)
	hint = UiKit.label("", 32, Color.WHITE, 12); hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); hint.grow_horizontal = Control.GROW_DIRECTION_BOTH; hint.offset_top = 104; hint.visible = false; root.add_child(hint)
	var p := UiKit.button("II", "teal", toggle_pause, 28, 70); p.focus_mode = Control.FOCUS_NONE; p.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); p.offset_left = -92; p.offset_right = -18; p.offset_top = 14; p.offset_bottom = 78; root.add_child(p)
	safe_area(); get_viewport().size_changed.connect(safe_area); refresh()
func make_touch() -> Control: return preload("res://scripts/ride_touch.gd").new()
func safe_area() -> void:
	var win := Vector2(DisplayServer.window_get_size()); var safe := Rect2(DisplayServer.get_display_safe_area()); var wide := root.get_viewport_rect().size.x
	if OS.has_feature("mobile") and win.x > 0: root.offset_left = maxf(0, safe.position.x) * wide / win.x; root.offset_right = -maxf(0, win.x - safe.end.x) * wide / win.x

func refresh() -> void:
	for i in 3:
		hearts[i].modulate = Color.WHITE if i < ride.hearts else Color(0.12, 0.08, 0.08, 0.5)
		chests[i].modulate = Color.WHITE if (ride.treasures >> i) & 1 else Color(0.25, 0.2, 0.18, 0.5)
	coins.text = str(ride.coins)
var last := -1
func _process(_d: float) -> void:
	bar.queue_redraw()
	if ride.score != last: last = ride.score; score.text = str(last)
	var key := ""
	for h in ride.track.hints: if ride.rider.pos.x > h[0] - 250.0 and ride.rider.pos.x < h[0] + 1050.0: key = h[1] + ("_t" if Loc.touch() else "")
	hint.visible = key != "" and not ride.over; if hint.visible: hint.text = Loc.t(key)

func _draw_bar() -> void:
	var w := bar.size.x; var r := Rect2(w / 2 - 190, 66, 380, 16); bar.draw_style_box(UiKit.box(Color("5d3517"), UiKit.BROWN, 8, 0), r)
	var k := clampf(ride.rider.pos.x / ride.track.gate_x, 0.0, 1.0); bar.draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(372 * k, 8)), Color("7ed957"))
	bar.draw_texture_rect_region(face, Rect2(r.position.x + 372 * k - 18, r.position.y - 14, 40, 38), Rect2(272 * 6 + 84, 256 + 34, 108, 100))
	if ride.combo > 1:
		var s := "x%d" % ride.combo; var at := Vector2(w / 2 + 210, 84); var c: float = clampf(ride.combo_time / ride.COMBO_TIME, 0.0, 1.0)
		bar.draw_string_outline(UiKit.font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 10, UiKit.BROWN); bar.draw_string(UiKit.font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("ff9a3d").lerp(Color("ffe27a"), c))
	if ride.rider.boost > 0.0: bar.draw_rect(Rect2(66, 74, 170 * ride.rider.boost / 3.2, 14), Color("ff7a2a"))

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"): toggle_pause(); get_viewport().set_input_as_handled()
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and root != null and not ended and menu == null: toggle_pause()
func toggle_pause() -> void:
	if ended or ride.over: return
	if menu != null: UiKit.close(menu); menu = null; get_tree().paused = false; return
	get_tree().paused = true
	if touch != null: touch.release_all()
	open_pause()
func open_pause() -> void:
	menu = UiKit.board(root, Loc.t("paused"), 380)
	fill(menu, [["resume", "yellow", toggle_pause], ["restart", "green", again], ["settings", "teal", func(): UiKit.close(menu); UiKit.settings(root, open_pause)], ["map", "red", func(): leave(); Game.show_rides()]])
func again() -> void: leave(); Game.play_ride(ride.ride)
func leave() -> void:
	if not ride.over: ride.over = true; Save.bank_ride(ride.ride, ride.coins)
	ended = true
func fill(v: VBoxContainer, rows: Array) -> void:
	for i in rows.size(): var b := UiKit.button(Loc.t(rows[i][0]), rows[i][1], rows[i][2], 26, 340); v.add_child(b); if i == 0: b.grab_focus()

func show_end() -> void:
	ended = true; hint.visible = false
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("r_done" if ride.won else "over"), 480)
	if ride.won:
		v.add_child(medal(ride.medal, 110)); line(v, Loc.t("r_medal%d" % ride.medal), 26, Color("ffd95e"))
		line(v, Loc.t("r_points") % ride.score, 34, Color.WHITE)
		if ride.medal < 3 and ride.score >= ride.info.gold: line(v, Loc.t("ad_nogold"), 20, UiKit.CREAM)
		elif ride.medal < 3: line(v, Loc.t("r_next") % (ride.info.gold if ride.medal == 2 else ride.info.silver), 20, UiKit.CREAM)
		var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 12); v.add_child(row)
		row.add_child(UiKit.icon("ui/coin", 48)); var n := UiKit.label("+%d" % ride.earned, 34); row.add_child(n); UiKit.double_coins(row, n, ride.earned)
		for i in 3: var got: bool = ((ride.treasures >> i) & 1) == 1; var c := UiKit.icon(mark[0] if got else mark[1], 56); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.7); row.add_child(c)
	else: line(v, Loc.t("r_over_d"), 22, UiKit.CREAM)
	var ad: Button = null if ride.won or ride.continued else Ads.button("continue", Loc.t("ad_go"), func(): UiKit.close(v); go_on())
	if ad != null: v.add_child(ad); line(v, Loc.t("ad_go_ride"), 18, UiKit.CREAM)
	fill(v, [[again_key, "yellow" if ad == null else "green", again], ["map", "teal", func(): Game.show_rides()]])
func go_on() -> void:
	ended = false; hint.visible = true
	if touch != null: touch.visible = true
	ride.go_on()
func line(v: Node, s: String, px: int, c: Color) -> void: var l := UiKit.label(s, px, c, 7); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
static func medal(n: int, px: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(px, px); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		var m := Vector2(px / 2, px * 0.62); var g: Color = [Color(0.3, 0.2, 0.15, 0.5), Color("d08a4a"), Color("d5dde4"), Color("ffc531")][n]
		for s in [-1, 1]: c.draw_colored_polygon(PackedVector2Array([Vector2(px / 2 + s * px * 0.30, 0), Vector2(px / 2 + s * px * 0.08, 0), m + Vector2(-s * px * 0.02, -px * 0.2), m + Vector2(s * px * 0.16, -px * 0.2)]), Color("e8473a") if n > 0 else Color(0.3, 0.2, 0.15, 0.4))
		c.draw_circle(m, px * 0.37, UiKit.BROWN); c.draw_circle(m, px * 0.33, g); c.draw_circle(m, px * 0.25, g.lightened(0.25)); 
		var star := PackedVector2Array()
		for i in 10: star.append(m + Vector2.from_angle(-PI / 2 + i * PI / 5) * px * (0.20 if i % 2 == 0 else 0.09))
		c.draw_colored_polygon(star, g.darkened(0.25)))
	return c
