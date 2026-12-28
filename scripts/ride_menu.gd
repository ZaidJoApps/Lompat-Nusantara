extends Control
## The page of the slides: one card for each slide and maze with picture, medal, best points and treasures.
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.35))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("rides_title"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 22; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 80; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 24); center.add_child(row)
	for id in RideData.RIDES: row.add_child(card(id))
	for id in MazeData.MAZES: row.add_child(card(id))
func card(id: String) -> PanelContainer:
	var maze := MazeData.MAZES.has(id); var art: String = "" if maze else RideData.RIDES[id].art; var sand := art == "pasir"; var w: Dictionary = Save.ride(id); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.wood())
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 330; p.add_child(v)
	var pic := Control.new(); pic.custom_minimum_size = Vector2(330, 190); pic.clip_contents = true; v.add_child(pic)
	if maze: night(pic)
	else: slope(pic, art, sand)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 14); v.add_child(head)
	var words := VBoxContainer.new(); words.size_flags_horizontal = SIZE_EXPAND_FILL; head.add_child(words)
	words.add_child(UiKit.label(Loc.t(("maze_" if maze else "ride_") + id), 28, Color("ffd95e")))
	words.add_child(UiKit.label(Loc.t("r_best") % int(w.best), 22, Color.WHITE, 6))
	head.add_child(preload("res://scripts/ride_hud.gd").medal(int(w.medal), 84))
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 14); v.add_child(row)
	for i in 3: var got: bool = ((int(w.treasures) >> i) & 1) == 1; var c := UiKit.icon("maze/map" if maze else ("ui/chest_open" if got else "ui/chest"), 52); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.7); row.add_child(c)
	var go := UiKit.button(Loc.t("m_go" if maze else "r_go"), "yellow", func(): if maze: Game.play_maze(id) else: Game.play_ride(id), 28, 290); go.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(go); if id == "teh": go.grab_focus.call_deferred()
	return p
func slope(pic: Control, art: String, sand: bool) -> void:
	var sky := UiKit.cover("world/bg_%s_far" % art); pic.add_child(sky)
	var hill := Node2D.new(); pic.add_child(hill)
	hill.draw.connect(func():
		for r in 6: hill.draw_colored_polygon(PackedVector2Array([Vector2(0, 90 + r * 20), Vector2(330, 175 + r * 20), Vector2(330, 400), Vector2(0, 400)]), (Color("f7d793") if sand else Color("d9a45f")) if r == 0 else ((Color("e9b966") if sand else Color("4c9f42")) if r % 2 else (Color("dda855") if sand else Color("3a8537")))))
	var b := Node2D.new(); b.position = Vector2(150, 118); b.rotation = 0.18; b.scale = Vector2.ONE * 1.25; pic.add_child(b)
	var sled := Sprite2D.new(); preload("res://scripts/ride.gd").sled_look(sled, load("res://assets/ride/%s_p_leaf.png" % art), true); b.add_child(sled)
	var man := Sprite2D.new(); man.offset = Vector2(6, -120); man.position.y = -11; man.scale = Vector2.ONE * 0.53; b.add_child(man); Outfits.dress(man, Outfits.current(), Save.data.hat); man.frame = 7; Outfits.fit(man)
	var tw := b.create_tween().set_loops(); tw.tween_property(b, "position:y", 113.0, 0.35).set_trans(Tween.TRANS_SINE); tw.tween_property(b, "position:y", 118.0, 0.35).set_trans(Tween.TRANS_SINE)
func night(pic: Control) -> void:
	var f := ColorRect.new(); f.color = Color("3b3a55"); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pic.add_child(f)
	for q in [["satay", 62, 172, 0.42], ["batik", 270, 172, 0.42], ["lantern", 165, 88, 0.42]]: var s := Sprite2D.new(); s.texture = load("res://assets/maze/%s.png" % q[0]); s.scale = Vector2.ONE * q[3]; s.position = Vector2(q[1], q[2] - s.texture.get_height() * q[3] / 2); pic.add_child(s)
	var v := Sprite2D.new(); v.texture = load("res://assets/maze/guard.png"); v.hframes = 8; v.vframes = 2; v.frame = 12; v.scale = Vector2.ONE * 0.5; v.position = Vector2(228, 122); pic.add_child(v)
	var b := Sprite2D.new(); b.texture = load("res://assets/maze/bimo.png"); b.hframes = 8; b.vframes = 3; b.frame = 14; b.scale = Vector2.ONE * 0.62; b.position = Vector2(112, 116); pic.add_child(b)
	b.material = Outfits.material(Save.data.wear); if b.material != null: b.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png"))
func go_back() -> void: Game.show_map()
