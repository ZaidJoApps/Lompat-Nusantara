extends "res://scripts/hud.gd"
## The glass of a Time Attack: the clock with the medal that can still be won, and the board with the medal.
const RIDE_HUD := preload("res://scripts/ride_hud.gd")
var watch: Label
var cup: Control
var cup_n := -1
var tip: Label
func _ready() -> void:
	super()
	lives.visible = false
	var row := HBoxContainer.new(); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_theme_constant_override("separation", 10); row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); row.grow_horizontal = Control.GROW_DIRECTION_BOTH; row.offset_top = 6; root.add_child(row)
	cup = row; watch = UiKit.label("0:00.0", 44, Color.WHITE, 12); watch.custom_minimum_size.x = 150; row.add_child(watch)
	tip = UiKit.label(Loc.t("t_ready"), 26, Color("ffe27a"), 10); tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); tip.grow_horizontal = Control.GROW_DIRECTION_BOTH; tip.offset_top = 96; root.add_child(tip)
func _process(d: float) -> void:
	super(d)
	watch.text = TimeAttack.text(level.time); tip.visible = not level.going
	var m := TimeAttack.medal(level.id(), level.time)
	if m == cup_n: return
	if cup_n > m and not level.over: watch.pivot_offset = watch.size / 2; var tw := watch.create_tween(); tw.tween_property(watch, "scale", Vector2.ONE * 1.25, 0.1); tw.tween_property(watch, "scale", Vector2.ONE, 0.2)
	cup_n = m
	while cup.get_child_count() > 1: var c := cup.get_child(1); cup.remove_child(c); c.queue_free()
	if m > 0: cup.add_child(RIDE_HUD.medal(m, 46)); cup.add_child(UiKit.label(TimeAttack.text(TimeAttack.limit(level.id(), m)), 22, Color("ffe9a0")))
func open_pause() -> void:
	menu = UiKit.board(root, Loc.t("paused"), 380)
	fill(menu, [["resume", "yellow", toggle_pause], ["retry", "green", func(): leave(); Game.play_timed(level.world, level.number)], ["settings", "teal", func(): UiKit.close(menu); UiKit.settings(root, open_pause)], ["t_levels", "red", func(): leave(); Game.show_times()]])
func line(v: Node, s: String, px: int, c: Color) -> void: var l := UiKit.label(s, px, c, 7); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
func show_complete(_all: bool) -> void:
	ended = true
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("t_done") % TimeAttack.text(level.time), 480)
	v.add_child(RIDE_HUD.medal(level.medal, 110)); line(v, Loc.t("r_medal%d" % level.medal if level.medal > 0 else "t_none"), 26 if level.medal > 0 else 20, Color("ffd95e"))
	line(v, Loc.t("t_record") if level.record else Loc.t("t_best") % TimeAttack.text(Save.data.times[level.id()]), 24, Color("b8f0a0") if level.record else Color.WHITE)
	if level.medal < 3: line(v, Loc.t("t_next") % TimeAttack.text(TimeAttack.limit(level.id(), level.medal + 1)), 20, UiKit.CREAM)
	if level.earned > 0:
		var pay := HBoxContainer.new(); pay.alignment = BoxContainer.ALIGNMENT_CENTER; pay.add_theme_constant_override("separation", 12); v.add_child(pay)
		pay.add_child(UiKit.icon("ui/coin", 48)); var n := UiKit.label("+%d" % level.earned, 34); pay.add_child(n); UiKit.double_coins(pay, n, level.earned)
	for g in level.new_goals.slice(0, 2): line(v, Loc.t("goal_new") % Loc.t(g), 20, Color("ffd95e"))
	fill(v, [["c_again", "yellow", func(): Game.play_timed(level.world, level.number)], ["t_levels", "teal", func(): Game.show_times()]])
