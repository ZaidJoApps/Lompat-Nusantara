extends Control
## The page of the slides: one card for each slide and maze with picture, medal, best points and treasures.
var note := ""
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	Worlds.ownership_changed.connect(build)
	Worlds.purchase_finished.connect(func(product, result): note = Loc.t({"ok": "maze_ok", "pending": "maze_pending", "cancel": "buy_cancel", "unavailable": "no_shop"}.get(result, "buy_error")); build(); UnlockShow.bought(product, result))
	build(); UnlockShow.start.call_deferred(UnlockShow.due(false))
func build() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.35))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("rides_title"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 22; add_child(title)
	var more := UiKit.button(Loc.t("challenges"), "yellow", func(): Game.show_challenges(), 22, 220); more.name = "Challenges"; more.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); more.grow_horizontal = Control.GROW_DIRECTION_BEGIN; more.offset_right = -20; more.offset_left = -240; more.offset_top = 18; add_child(more); UiKit.dot(more)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 80; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); center.add_child(row)
	for id in RideData.RIDES: row.add_child(card(id))
	for id in MazeData.MAZES: row.add_child(card(id))
	var says := note if note != "" else ""
	if says == "" and TesterProvider.allowed(): var t := TesterProvider.button(); t.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); t.grow_horizontal = Control.GROW_DIRECTION_BOTH; t.grow_vertical = Control.GROW_DIRECTION_BEGIN; t.offset_bottom = -12; add_child(t)
	if says != "": var l := UiKit.label(says, 18, Color("ffe9a0")); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); l.grow_horizontal = Control.GROW_DIRECTION_BOTH; l.grow_vertical = Control.GROW_DIRECTION_BEGIN; l.offset_bottom = -10; add_child(l)
func card(id: String) -> PanelContainer:
	var maze := MazeData.MAZES.has(id); var art: String = "" if maze else RideData.RIDES[id].art; var sand := art == "pasir"; var w: Dictionary = Save.ride(id); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.wood())
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 230; p.add_child(v)
	var frame := Control.new(); frame.custom_minimum_size = Vector2(230, 190); frame.clip_contents = true; v.add_child(frame); var pic := Control.new(); pic.position = Vector2(-50, 0); pic.size = Vector2(330, 190); frame.add_child(pic)
	if id == "candi": temple(pic)
	elif maze: night(pic)
	else: slope(pic, art, sand)
	var thing := "maze_" + id; var closed := maze and not Worlds.has(thing)
	if closed: pic.modulate = Color(0.42, 0.38, 0.46); var k: Control = preload("res://scripts/world_map.gd").lock(84, Color("ffe9a0")); k.position = Vector2(73, 56); frame.add_child(k)
	if maze: frame.add_child(UiKit.badge())
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 6); v.add_child(head)
	var words := VBoxContainer.new(); words.size_flags_horizontal = SIZE_EXPAND_FILL; head.add_child(words)
	words.add_child(UiKit.label(Loc.t(("maze_" if maze else "ride_") + id), 25, Color("ffd95e")))
	head.add_child(preload("res://scripts/ride_hud.gd").medal(int(w.medal), 48))
	v.add_child(UiKit.label(Loc.t("r_best") % int(w.best), 20, Color.WHITE, 6))      # a line of its own: big scores must not widen the card
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 14); v.add_child(row)
	for i in 3: var got: bool = ((int(w.treasures) >> i) & 1) == 1; var c := UiKit.icon("maze/map" if maze else ("ui/chest_open" if got else "ui/chest"), 52); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.7); row.add_child(c)
	if closed:
		var b := UiKit.button(Loc.t("buy") % Worlds.price(Worlds.goods()[thing]) if Worlds.has_shop() else Loc.t("soon"), "green" if Worlds.has_shop() else "grey", func(): Worlds.buy_thing(thing), 20, 205)
		b.custom_minimum_size.y = 57; b.name = "Buy_" + thing; b.disabled = not Worlds.can_buy_thing(thing); b.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(b); return p
	var go := UiKit.button(Loc.t("m_go" if maze else "r_go"), "yellow", func(): if maze: Game.play_maze(id) else: Game.play_ride(id), 26, 205); go.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(go); if id == "teh": go.grab_focus.call_deferred()
	return p
func slope(pic: Control, art: String, sand: bool) -> void:
	var sky := UiKit.cover("world/bg_%s_far" % art); pic.add_child(sky)
	var hill := Node2D.new(); pic.add_child(hill)
	hill.draw.connect(func():
		for r in 6: hill.draw_colored_polygon(PackedVector2Array([Vector2(0, 90 + r * 20), Vector2(330, 175 + r * 20), Vector2(330, 400), Vector2(0, 400)]), (Color("f7d793") if sand else Color("d9a45f")) if r == 0 else ((Color("e9b966") if sand else Color("4c9f42")) if r % 2 else (Color("dda855") if sand else Color("3a8537")))))
	var b := Node2D.new(); b.position = Vector2(150, 118); b.rotation = 0.18; b.scale = Vector2.ONE * 1.25; pic.add_child(b)
	var sled := Sprite2D.new(); preload("res://scripts/ride.gd").sled_look(sled, load("res://assets/ride/%s_p_leaf.png" % art), true); b.add_child(sled)
	var man := Sprite2D.new(); man.offset = Vector2(6, -120); man.position.y = -11; man.scale = Vector2.ONE * 0.53; b.add_child(man); Outfits.dress(man, Outfits.current(), Outfits.hat()); man.frame = 7; Outfits.fit(man)
	var tw := b.create_tween().set_loops(); tw.tween_property(b, "position:y", 113.0, 0.35).set_trans(Tween.TRANS_SINE); tw.tween_property(b, "position:y", 118.0, 0.35).set_trans(Tween.TRANS_SINE)
func night(pic: Control) -> void:
	var f := ColorRect.new(); f.color = Color("3b3a55"); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pic.add_child(f)
	for q in [["b_tea", 150, 176, 0.32]]: var s := Sprite2D.new(); s.texture = load("res://assets/maze/%s.png" % q[0]); s.scale = Vector2.ONE * q[3]; s.position = Vector2(q[1], q[2] - s.texture.get_height() * q[3] / 2); pic.add_child(s)
	var v := Sprite2D.new(); v.texture = load("res://assets/maze/guard.png"); v.hframes = 8; v.vframes = 2; v.frame = 12; v.scale = Vector2.ONE * 0.5; v.position = Vector2(228, 122); pic.add_child(v)
	var b := Sprite2D.new(); b.texture = load("res://assets/maze/bimo.png"); b.hframes = 8; b.vframes = 3; b.frame = 14; b.scale = Vector2.ONE * 0.62; b.position = Vector2(112, 116); pic.add_child(b)
	b.material = Outfits.material(Outfits.clothes()); if b.material != null: b.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png"))
func temple(pic: Control) -> void:
	var f := ColorRect.new(); f.color = Color("73684a"); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pic.add_child(f)
	for q in [["world/arch", 95, 176, 0.42, 0.8], ["world/guardian", 236, 176, 0.36, 0.8], ["world/torch", 160, 176, 0.30, 1.0], ["world/jar", 272, 178, 0.30, 1.0]]: var s := Sprite2D.new(); s.texture = load("res://assets/%s.png" % q[0]); s.scale = Vector2.ONE * q[3]; s.position = Vector2(q[1], q[2] - s.texture.get_height() * q[3] / 2); s.modulate = Color(q[4], q[4], q[4]); pic.add_child(s)
	for y in [-46, 158]: var g := Sprite2D.new(); g.texture = load("res://assets/world/ground_hutan.png"); g.centered = false; g.scale = Vector2.ONE * 0.42; g.position = Vector2(-120, y); g.region_enabled = true; g.region_rect = Rect2(300, 0 if y > 0 else 60, 1200, 200); pic.add_child(g)
	var l := Sprite2D.new(); l.texture = load("res://assets/maze/ladder_wood.png"); l.scale = Vector2.ONE * 0.26; l.position = Vector2(196, 70); pic.add_child(l)
	var b := Sprite2D.new(); b.texture = load("res://assets/maze/bimo.png"); b.hframes = 8; b.vframes = 3; b.frame = 14; b.scale = Vector2.ONE * 0.42; b.position = Vector2(126, 128); pic.add_child(b)
	b.material = Outfits.material(Outfits.clothes()); if b.material != null: b.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png"))
func go_back() -> void:
	if Game.games_back.is_valid(): Game.games_back.call()
	else: Game.show_map()
