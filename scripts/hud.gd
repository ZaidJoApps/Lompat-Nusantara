extends CanvasLayer
## Everything on the glass during a level: hearts, lives, coins, treasures, power bar, boss bar, pause, touch buttons, result boards.
var level: Node
var root: Control
var top: HBoxContainer
var hearts: Array = []
var lives: Label
var coins: Label
var chests: Array = []
var touch: Control
var bars: Control
var menu: VBoxContainer
var ended := false

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	if Loc.touch(): touch = preload("res://scripts/touch_controls.gd").new(); touch.level = level; root.add_child(touch)
	bars = Control.new(); bars.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bars.mouse_filter = Control.MOUSE_FILTER_IGNORE; bars.draw.connect(_draw_bars); root.add_child(bars)
	top = HBoxContainer.new(); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_theme_constant_override("separation", 6)
	root.add_child(top)
	for i in 3: var h := UiKit.icon("ui/heart", 42); hearts.append(h); top.add_child(h)
	lives = UiKit.label("", 26); top.add_child(lives); gap(16)
	top.add_child(UiKit.icon("ui/coin", 42)); coins = UiKit.label("0", 28); coins.custom_minimum_size.x = 58; top.add_child(coins); gap(8)
	for i in 3: var c := UiKit.icon("ui/chest", 38); chests.append(c); top.add_child(c)
	var name_tag := UiKit.label(Loc.t("l_%s%d" % [level.world, level.number]), 24, Color("ffe9a0")); name_tag.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); name_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN; name_tag.offset_right = -108; name_tag.offset_top = 26; root.add_child(name_tag)
	var p := UiKit.button("II", "teal", toggle_pause, 28, 70); p.focus_mode = Control.FOCUS_NONE; p.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); p.offset_left = -92; p.offset_right = -18; p.offset_top = 14; p.offset_bottom = 78; root.add_child(p)
	safe_area(); get_viewport().size_changed.connect(safe_area)
	refresh()

func gap(w: float) -> void: var c := Control.new(); c.custom_minimum_size.x = w; top.add_child(c)

## Keeps everything clear of a phone's camera hole and round corners.
func safe_area() -> void:
	var view := root.get_viewport_rect().size
	var win := Vector2(DisplayServer.window_get_size()); var safe := Rect2(DisplayServer.get_display_safe_area())
	var l := 0.0; var r := 0.0
	if OS.has_feature("mobile") and win.x > 0:
		l = maxf(0, safe.position.x) * view.x / win.x; r = maxf(0, win.x - safe.end.x) * view.x / win.x
	root.offset_left = l; root.offset_right = -r
	top.position = Vector2(20, 14)

func refresh() -> void:
	for i in 3: hearts[i].modulate = Color.WHITE if i < level.player.hearts else Color(0.12, 0.08, 0.08, 0.5)
	lives.text = "x%d" % level.lives; coins.text = str(level.coins + level.bonus)
	for i in 3: chests[i].modulate = Color.WHITE if (level.treasures >> i) & 1 else Color(0.25, 0.2, 0.18, 0.5)

func _process(_d: float) -> void: bars.queue_redraw()

func _draw_bars() -> void:
	var p: Player = level.player
	if p.power != "":
		var r := Rect2(66, 74, 170, 22)
		bars.draw_style_box(UiKit.box(Color("5d3517"), UiKit.BROWN, 10, 0), r)
		var f := r.grow(-4); f.size.x *= p.power_time / Player.POWER_TIME
		bars.draw_rect(f, Color("ff7a2a") if p.power == "sambal" else Color("6fd44e"))
		var t: Texture2D = load("res://assets/ui/%s.png" % p.power); var k := 46.0 / t.get_height()
		bars.draw_texture_rect(t, Rect2(40 - t.get_width() * k / 2, 62, t.get_width() * k, 46), false)
	if level.has_tide() and level.near_water():                       # tide glass: how high the water stands
		var c := Vector2(bars.size.x / 2, 40); var k: float = level.tide_at(level.clock)
		bars.draw_circle(c, 27, UiKit.BROWN); bars.draw_circle(c, 23, Color("e8f8fb"))
		var pts := PackedVector2Array()
		for i in 25: var a := TAU * i / 24.0; pts.append(c + Vector2(cos(a) * 22, maxf(sin(a) * 22, lerpf(13, -11, k) + sin(level.clock * 4.0 + cos(a) * 4.0) * 1.5)))
		bars.draw_colored_polygon(Geometry2D.convex_hull(pts), Color("2aa9d0"))
	if level.boss != null and level.boss.state != "sleep" and level.boss.state != "beaten":
		var w := bars.size.x; var r := Rect2(w / 2 - 200, 92, 400, 28)
		bars.draw_style_box(UiKit.box(Color("4a2410"), Color("2a1206"), 12, 0), r)
		var part: float = 388.0 / level.boss.hits
		for i in level.boss.hits:
			if i < level.boss.hp: bars.draw_rect(Rect2(r.position.x + 7 + i * part, r.position.y + 6, part - 5, 16), Color("e8473a") if level.boss.angry() else Color("b8c93a"))
		var s := Loc.t("now") if level.boss.state == "dizzy" else Loc.t("boss_" + level.boss.kind); var x := UiKit.font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		bars.draw_string_outline(UiKit.font(), Vector2(w / 2 - x / 2, 86), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.BROWN)
		bars.draw_string(UiKit.font(), Vector2(w / 2 - x / 2, 86), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("ffd95e") if level.boss.state == "dizzy" else Color.WHITE)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"): toggle_pause(); get_viewport().set_input_as_handled()
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and root != null and not ended and menu == null: toggle_pause()

func toggle_pause() -> void:
	if ended: return
	if menu != null: UiKit.close(menu); menu = null; get_tree().paused = false; return
	get_tree().paused = true
	if touch != null: touch.release_all()
	open_pause()
func open_pause() -> void:
	menu = UiKit.board(root, Loc.t("paused"), 380)
	fill(menu, [["resume", "yellow", toggle_pause], ["restart", "green", func(): leave(); Game.play(level.world, level.number)], ["settings", "teal", func(): UiKit.close(menu); UiKit.settings(root, open_pause)], ["map", "teal", func(): leave(); Game.show_map(level.world)], ["menu", "red", func(): leave(); Game.show_menu()]])
func leave() -> void:                                                # coins picked up so far are kept
	if not level.over: level.over = true; Save.bank(level.world, level.number, level.coins)
	ended = true
func fill(v: VBoxContainer, rows: Array) -> void:
	for i in rows.size():
		var b := UiKit.button(Loc.t(rows[i][0]), rows[i][1], rows[i][2], 26, 340); v.add_child(b)
		if i == 0: b.grab_focus()

func show_complete(all: bool) -> void:
	ended = true
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("win_all" if all else "win"), 520)
	if all: var s := UiKit.label(Loc.t("win_" + level.world), 22, UiKit.CREAM, 5); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 12); v.add_child(row)
	row.add_child(UiKit.icon("ui/coin", 56)); var n := UiKit.label("0", 40); row.add_child(n); UiKit.double_coins(row, n, level.earned)
	create_tween().tween_method(func(x: float): n.text = "+%d" % int(x), 0.0, float(level.earned), 0.9)
	if level.earned < level.coins: var s := UiKit.label(Loc.t("half"), 18, UiKit.CREAM, 5); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	var row2 := HBoxContainer.new(); row2.alignment = BoxContainer.ALIGNMENT_CENTER; row2.add_theme_constant_override("separation", 14); v.add_child(row2)
	for i in 3: var got: bool = ((level.treasures >> i) & 1) == 1; var c := UiKit.icon("ui/chest_open" if got else "ui/chest", 76); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.7); row2.add_child(c)
	var pct := UiKit.label(Loc.t("complete") % Save.level_percent(level.world, level.number), 24, UiKit.CREAM, 5); pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(pct)
	for i in mini(2, level.new_goals.size()): var s := UiKit.label(Loc.t("goal_new") % Loc.t(level.new_goals[i]) + ("  +%d" % (level.new_goals.size() - 2) if i == 1 and level.new_goals.size() > 2 else ""), 22, Color("ffd95e"), 6); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	fill(v, [["next", "yellow", func(): Game.play(level.world, level.number + 1)] if Worlds.can_enter(level.world, level.number + 1) else ["continue", "yellow", func(): Game.show_map(next_world())], ["map", "teal", func(): Game.show_map(level.world)], ["restart", "green", func(): Game.play(level.world, level.number)]])
func next_world() -> String:
	if not Save.is_done(level.world): return level.world           # a free try: the card with the rest of this world
	for w in Worlds.WORLDS: if w.needs == level.world: return w.id
	return level.world

func show_game_over() -> void:
	ended = true
	if touch != null: touch.release_all(); touch.visible = false
	var v := UiKit.board(root, Loc.t("over"), 440)
	var s := UiKit.label(Loc.t("over_d"), 22, UiKit.CREAM, 5); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	var ad: Button = null if level.continued else Ads.button("continue", Loc.t("ad_go"), func(): UiKit.close(v); ended = false; touch_back(); level.go_on())
	if ad != null: v.add_child(ad); var a := UiKit.label(Loc.t("ad_go_d"), 18, UiKit.CREAM, 5); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a)
	fill(v, [["retry", "green" if ad != null else "yellow", func(): Game.play(level.world, level.number)], ["map", "teal", func(): Game.show_map(level.world)], ["menu", "red", func(): Game.show_menu()]])
func touch_back() -> void: if touch != null: touch.visible = true
