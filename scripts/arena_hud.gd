extends "res://scripts/hud.gd"
## The glass of a boss fight: hearts, round, clock; result boards with a medal (rush) or three stars (duel).
var info: Label
var big: Label
func _ready() -> void:
	super()
	for i in range(3, top.get_child_count()): top.get_child(i).visible = false
	gap(14); info = UiKit.label("", 28); top.add_child(info)
	big = UiKit.label(Loc.t("c_round") % level.number_of_round if level.rush else Loc.t("c_ready"), 64, Color("ffd95e"), 16); big.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); big.grow_horizontal = Control.GROW_DIRECTION_BOTH; big.offset_top = 190; root.add_child(big)
	var tw := big.create_tween(); tw.tween_interval(1.1); tw.tween_property(big, "modulate:a", 0.0, 0.4)
func refresh() -> void: for i in 3: hearts[i].modulate = Color.WHITE if i < level.player.hearts else Color(0.12, 0.08, 0.08, 0.5)
func _process(d: float) -> void:
	super(d)
	info.text = (Loc.t("c_round") % level.number_of_round + "   " if level.rush else "") + clock(level.time)
	if not level.rush: info.modulate = Color("b8f0a0") if level.time <= Arena.BOSSES[level.kind].fast else Color.WHITE
static func clock(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]
func open_pause() -> void:
	menu = UiKit.board(root, Loc.t("paused"), 380)
	fill(menu, [["resume", "yellow", toggle_pause], ["retry", "green", func(): leave(); level.again()], ["settings", "teal", func(): UiKit.close(menu); UiKit.settings(root, open_pause)], ["challenges", "red", func(): leave(); Game.show_challenges()]])
func leave() -> void: level.over = true; ended = true

func show_result() -> void:
	ended = true
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("c_beaten") % level.beaten if level.rush else Loc.t("c_won" if level.stars > 0 else "over"), 480)
	if level.rush:
		var m := Arena.medal(level.beaten)
		if m > 0: v.add_child(RIDE_HUD.medal(m, 100)); line(v, Loc.t("r_medal%d" % m), 26, Color("ffd95e"))
		if m < 3: line(v, Loc.t("c_next") % Arena.MEDALS[m], 20, UiKit.CREAM)
		line(v, Loc.t("c_best") % Save.data.arena.rush, 22, Color.WHITE)
	elif level.stars > 0:
		var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 14); v.add_child(row)
		for i in 3: row.add_child(star((level.stars >> i) & 1 == 1, 84))
		line(v, Loc.t("c_time") % clock(level.time), 26, Color.WHITE)
		if level.stars < 7: line(v, Loc.t("c_star2") if not level.stars & 2 else Loc.t("c_star3") % Arena.BOSSES[level.kind].fast, 20, UiKit.CREAM)
	else: line(v, Loc.t("c_lost"), 22, UiKit.CREAM)
	if level.earned > 0:
		var pay := HBoxContainer.new(); pay.alignment = BoxContainer.ALIGNMENT_CENTER; pay.add_theme_constant_override("separation", 12); v.add_child(pay)
		pay.add_child(UiKit.icon("ui/coin", 48)); var n := UiKit.label("+%d" % level.earned, 34); pay.add_child(n); UiKit.double_coins(pay, n, level.earned)
	for g in level.new_goals: line(v, Loc.t("goal_new") % Loc.t(g), 20, Color("ffd95e"))
	fill(v, [["c_again", "yellow", level.again], ["challenges", "teal", func(): Game.show_challenges()]])
const RIDE_HUD := preload("res://scripts/ride_hud.gd")
func line(v: Node, s: String, px: int, c: Color) -> void: var l := UiKit.label(s, px, c, 7); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
static func star(on: bool, px: float) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(px, px); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		for q in [[0.5, UiKit.BROWN], [0.4, Color("ffc531") if on else Color("8a6a4c")], [0.24, Color("ffe88a") if on else Color("9a7a5a")]]:
			var pts := PackedVector2Array()
			for i in 10: pts.append(Vector2(px / 2, px * 0.52) + Vector2.from_angle(-PI / 2 + i * PI / 5) * px * q[0] * (1.0 if i % 2 == 0 else 0.5))
			c.draw_colored_polygon(pts, q[1]))
	return c
