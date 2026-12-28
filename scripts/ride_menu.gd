extends Control
## The page of the slides: one card for each ride with picture, medal, best points and treasures.
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.35))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("rides_title"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 22; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 80; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 24); center.add_child(row)
	for id in RideData.RIDES: row.add_child(card(id))
func card(id: String) -> PanelContainer:
	var art: String = RideData.RIDES[id].art; var sand := art == "pasir"; var w: Dictionary = Save.ride(id); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.wood())
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 460; p.add_child(v)
	var pic := Control.new(); pic.custom_minimum_size = Vector2(460, 190); pic.clip_contents = true; v.add_child(pic)
	var sky := UiKit.cover("world/bg_%s_far" % art); pic.add_child(sky)
	var hill := Node2D.new(); pic.add_child(hill)
	hill.draw.connect(func():
		for r in 6: hill.draw_colored_polygon(PackedVector2Array([Vector2(0, 90 + r * 20), Vector2(460, 175 + r * 20), Vector2(460, 400), Vector2(0, 400)]), (Color("f7d793") if sand else Color("d9a45f")) if r == 0 else ((Color("e9b966") if sand else Color("4c9f42")) if r % 2 else (Color("dda855") if sand else Color("3a8537")))))
	var b := Node2D.new(); b.position = Vector2(205, 128); b.rotation = 0.18; b.scale = Vector2.ONE * 1.25; pic.add_child(b)
	var sled := Sprite2D.new(); preload("res://scripts/ride.gd").sled_look(sled, load("res://assets/ride/%s_p_leaf.png" % art), true); b.add_child(sled)
	var man := Sprite2D.new(); man.offset = Vector2(6, -120); man.position.y = -11; man.scale = Vector2.ONE * 0.53; b.add_child(man); Outfits.dress(man, Outfits.current(), Save.data.hat); man.frame = 7; Outfits.fit(man)
	var tw := b.create_tween().set_loops(); tw.tween_property(b, "position:y", 123.0, 0.35).set_trans(Tween.TRANS_SINE); tw.tween_property(b, "position:y", 128.0, 0.35).set_trans(Tween.TRANS_SINE)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 14); v.add_child(head)
	var words := VBoxContainer.new(); words.size_flags_horizontal = SIZE_EXPAND_FILL; head.add_child(words)
	words.add_child(UiKit.label(Loc.t("ride_" + id), 32, Color("ffd95e")))
	words.add_child(UiKit.label(Loc.t("r_best") % int(w.best), 22, Color.WHITE, 6))
	head.add_child(preload("res://scripts/ride_hud.gd").medal(int(w.medal), 84))
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 14); v.add_child(row)
	for i in 3: var got: bool = ((int(w.treasures) >> i) & 1) == 1; var c := UiKit.icon("ui/chest_open" if got else "ui/chest", 52); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.7); row.add_child(c)
	var go := UiKit.button(Loc.t("r_go"), "yellow", func(): Game.play_ride(id), 34, 340); go.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(go); if id == RideData.RIDES.keys()[0]: go.grab_focus.call_deferred()
	return p
func go_back() -> void: Game.show_map()
