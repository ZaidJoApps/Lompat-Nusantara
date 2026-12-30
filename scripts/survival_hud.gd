extends "res://scripts/hud.gd"
## The glass of Survival Rush: metres, the way to the next medal, how close the durian is, and the end board.
const RIDE_HUD := preload("res://scripts/ride_hud.gd")
var far: Label
var loud: Label
func _ready() -> void:
	super()
	lives.visible = false
	for c in chests: c.visible = false
	far = UiKit.label("0 m", 48, Color("ffe27a"), 13); far.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); far.grow_horizontal = Control.GROW_DIRECTION_BOTH; far.offset_top = 2; root.add_child(far)
	loud = UiKit.label("", 60, Color("ffd95e"), 16); loud.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); loud.grow_horizontal = Control.GROW_DIRECTION_BOTH; loud.offset_top = 150; loud.modulate.a = 0.0; root.add_child(loud)
func shout(s: String) -> void:
	loud.text = s; loud.modulate.a = 1.0
	var tw := loud.create_tween(); tw.tween_interval(1.1); tw.tween_property(loud, "modulate:a", 0.0, 0.4)
func refresh() -> void:
	for i in 3: hearts[i].modulate = Color.WHITE if i < level.player.hearts else Color(0.12, 0.08, 0.08, 0.5)
	coins.text = str(level.coins)
	if far != null: far.text = Loc.t("s_metres") % level.metres
func _draw_bars() -> void:
	super()
	var w := bars.size.x; var m := SurvivalData.medal(level.metres); var r := Rect2(w / 2 - 150, 68, 300, 16)
	bars.draw_style_box(UiKit.box(Color("5d3517"), UiKit.BROWN, 8, 0), r)
	var a: float = 0.0 if m == 0 else SurvivalData.MEDALS[m - 1]; var k: float = 1.0 if m == 3 else clampf((level.metres - a) / (SurvivalData.MEDALS[m] - a), 0.0, 1.0)
	bars.draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(292 * k, 8)), [Color("d08a4a"), Color("d5dde4"), Color("ffc531"), Color("ffc531")][m])
	if level.beast == null or level.state != "roll": return
	var x: float = level.beast.position.x + level.R - (level.cam.get_screen_center_position().x - w / 2)      # out of the picture: a sign on the left edge
	if x > 20.0: return
	var c := Vector2(58 + 5 * sin(level.clock * 9.0), 380); bars.draw_circle(c, 44, UiKit.BROWN); bars.draw_circle(c, 39, Color("e8473a"))
	bars.draw_colored_polygon(PackedVector2Array([c + Vector2(-40, -20), c + Vector2(-40, 20), c + Vector2(-58, 0)]), UiKit.BROWN)
	bars.draw_texture_rect_region(level.TEX, Rect2(c - Vector2(38, 38), Vector2(76, 76)), Rect2(0, 0, 360, 360))
func open_pause() -> void:
	menu = UiKit.board(root, Loc.t("paused"), 380)
	fill(menu, [["resume", "yellow", toggle_pause], ["retry", "green", func(): leave(); Game.play_survival(level.world)], ["settings", "teal", func(): UiKit.close(menu); UiKit.settings(root, open_pause)], ["s_places", "red", func(): leave(); Game.show_survival()]])
func leave() -> void:                                                    # the metres and the coins count
	if not level.over: level.over = true; Save.finish_ride(level.id(), level.coins, 0, level.metres, SurvivalData.medal(level.metres), level.banked)
	ended = true
func line(v: Node, s: String, px: int, c: Color) -> void: var l := UiKit.label(s, px, c, 7); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
func show_result() -> void:
	ended = true
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("s_caught") if level.caught else Loc.t("over"), 480)
	line(v, Loc.t("s_far") % level.metres, 30, Color.WHITE)
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 14); v.add_child(row)
	row.add_child(RIDE_HUD.medal(level.medal, 84))
	if level.earned > 0: row.add_child(UiKit.icon("ui/coin", 48)); var n := UiKit.label("+%d" % level.earned, 34); row.add_child(n); UiKit.double_coins(row, n, level.earned)
	if level.metres > level.record: line(v, Loc.t("s_record"), 26, Color("b8f0a0"))
	else: line(v, Loc.t("s_best") % level.record, 22, Color.WHITE)
	if level.medal < 3: line(v, Loc.t("s_next") % SurvivalData.MEDALS[level.medal], 20, UiKit.CREAM)
	for g in level.new_goals.slice(0, 1): line(v, Loc.t("goal_new") % Loc.t(g), 20, Color("ffd95e"))
	var ad: Button = null if level.continued else Ads.button("continue", Loc.t("ad_go"), func(): UiKit.close(v); ended = false; touch_back(); level.go_on())
	if ad != null: v.add_child(ad); line(v, Loc.t("s_go"), 18, UiKit.CREAM)
	fill(v, [["s_again", "yellow" if ad == null else "green", func(): Game.play_survival(level.world)], ["s_places", "teal", func(): Game.show_survival()]])
