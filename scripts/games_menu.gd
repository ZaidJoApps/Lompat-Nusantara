extends Control
## GAMES: one card for each kind of game beside the adventure. BACK leads to where the player came from.
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.4))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("rides_title"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 22; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 80; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); center.add_child(row)
	var size_ := Vector2(236, 200)
	row.add_child(card("m_run", "m_run_d", preload("res://scripts/survival_menu.gd").chase("kampung", size_), func(): Game.show_survival(), SurvivalData.open("kampung")))
	row.add_child(card("m_time", "m_time_d", clock(size_), func(): Game.show_times(), TimeAttack.any()))
	row.add_child(card("m_slides", "m_slides_d", slide(size_), func(): Game.show_rides()))
	row.add_child(card("challenges", "m_ch_d", boss(size_), func(): Game.show_challenges()))
func card(key: String, says: String, pic: Control, call: Callable, on := true) -> PanelContainer:
	var p := PanelContainer.new(); var s := UiKit.wood(); s.content_margin_left = 24; s.content_margin_right = 24; p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 236; p.add_child(v)
	v.add_child(pic); if not on: for c in pic.get_children(): c.modulate = Color(0.4, 0.36, 0.42)
	var l := UiKit.label(Loc.t(key), 23, Color("ffd95e")); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(236, 66); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var t := UiKit.label(Loc.t(says) if on else Loc.t("m_first"), 18, UiKit.CREAM if on else Color("ffe9a0"), 5); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size = Vector2(236, 104); v.add_child(t)
	var b := UiKit.button(Loc.t("m_open" if on else "c_locked"), "yellow" if on else "grey", call, 26, 200); b.name = "Open_" + key; b.disabled = not on; b.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(b)
	if key == "challenges": UiKit.dot(b)
	return p
func scene(world: String, box: Vector2) -> Control:
	var f := Control.new(); f.custom_minimum_size = box; f.clip_contents = true; f.add_child(UiKit.cover("world/bg_%s_far" % world)); f.add_child(UiKit.cover("world/bg_%s_mid" % world)); return f
func man(f: Control, frame: int, at: Vector2, size: float) -> Sprite2D:
	var m := Sprite2D.new(); m.offset = Vector2(6, -120); m.scale = Vector2.ONE * size; m.position = at; f.add_child(m); Outfits.dress(m, Outfits.current(), Outfits.hat()); m.frame = frame; Outfits.fit(m); return m
func clock(box: Vector2) -> Control:                                     # a big drawn stopwatch
	var f := scene("pasar", box); var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); f.add_child(c)
	var o := Vector2(82, 108); var hand := [0.0]
	c.draw.connect(func():
		c.draw_rect(Rect2(o + Vector2(-13, -86), Vector2(26, 24)), UiKit.BROWN); c.draw_rect(Rect2(o + Vector2(-8, -82), Vector2(16, 20)), Color("ffc531"))
		for q in [[66, UiKit.BROWN], [60, Color("ffc531")], [50, UiKit.BROWN], [46, UiKit.CREAM]]: c.draw_circle(o, q[0], q[1], true, -1.0, true)
		for i in 12: var v := Vector2.from_angle(i * TAU / 12); c.draw_line(o + v * 36, o + v * 43, UiKit.BROWN, 4 if i % 3 == 0 else 2, true)
		c.draw_line(o, o + Vector2.from_angle(hand[0] - PI / 2) * 36, Color("e8473a"), 6, true); c.draw_circle(o, 7, UiKit.BROWN))
	create_tween().set_loops().tween_method(func(x: float): hand[0] = x; if is_instance_valid(c): c.queue_redraw(), 0.0, TAU, 4.0)
	man(f, 20, Vector2(186, box.y - 6), 0.56); return f
func slide(box: Vector2) -> Control:
	var f := scene("hutan", box); var hill := Node2D.new(); f.add_child(hill)
	for q in f.get_children().slice(0, 2): q.texture = load("res://assets/world/bg_teh_%s.png" % ["far", "mid"][q.get_index()])
	hill.draw.connect(func(): for r in 5: hill.draw_colored_polygon(PackedVector2Array([Vector2(0, 112 + r * 22), Vector2(box.x, 172 + r * 22), Vector2(box.x, 420), Vector2(0, 420)]), Color("d9a45f") if r == 0 else (Color("4c9f42") if r % 2 else Color("3a8537"))))
	var b := Node2D.new(); b.position = Vector2(118, 130); b.rotation = 0.22; b.scale = Vector2.ONE * 1.15; f.add_child(b)
	var sled := Sprite2D.new(); preload("res://scripts/ride.gd").sled_look(sled, load("res://assets/ride/teh_p_leaf.png"), true); b.add_child(sled)
	var m := Sprite2D.new(); m.offset = Vector2(6, -120); m.position.y = -11; m.scale = Vector2.ONE * 0.53; b.add_child(m); Outfits.dress(m, Outfits.current(), Outfits.hat()); m.frame = 7; Outfits.fit(m); return f
func boss(box: Vector2) -> Control:
	var f := scene("hutan", box); var b := Sprite2D.new(); b.texture = load("res://assets/chars/%s.png" % Boss.SHEET.durian); b.hframes = 4; b.vframes = 3; b.frame = 10; b.scale = Vector2.ONE * 0.58; b.position = Vector2(box.x / 2, box.y - 88); f.add_child(b); return f
func go_back() -> void:
	if Game.games_back.is_valid(): Game.games_back.call()
	else: Game.show_map()
