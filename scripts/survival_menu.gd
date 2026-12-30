extends Control
## The places of Survival Rush: picture, medal, best metres, RUN! or what opens the place.
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.4))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("m_run"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 22; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 80; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 14); center.add_child(row)
	for w in SurvivalData.PLACES: row.add_child(card(w))
## Bimo runs, the durian rolls: also on the card of the games page.
static func chase(world: String, box: Vector2) -> Control:
	var frame := Control.new(); frame.custom_minimum_size = box; frame.clip_contents = true
	frame.add_child(UiKit.cover("world/bg_%s_far" % world)); frame.add_child(UiKit.cover("world/bg_%s_mid" % world))
	var g := Sprite2D.new(); g.texture = load("res://assets/world/ground_%s.png" % world); g.centered = false; g.region_enabled = true; g.region_rect = Rect2(0, 0, 900, 200); g.scale = Vector2.ONE * 0.5; g.position = Vector2(0, box.y - 46); frame.add_child(g)
	var b := Sprite2D.new(); b.texture = preload("res://assets/chars/durian_giant.png"); b.hframes = 2; b.frame = 1; b.scale = Vector2.ONE * 0.42; b.position = Vector2(box.x * 0.26, box.y - 104); frame.add_child(b)
	var tw := b.create_tween().set_loops(); tw.tween_property(b, "rotation", 0.16, 0.5).set_trans(Tween.TRANS_SINE); tw.tween_property(b, "rotation", -0.1, 0.5).set_trans(Tween.TRANS_SINE)
	var m := Sprite2D.new(); m.offset = Vector2(6, -120); m.scale = Vector2.ONE * 0.5; m.position = Vector2(box.x * 0.76, box.y - 36); frame.add_child(m); Outfits.dress(m, Outfits.current(), Outfits.hat()); m.frame = 18; Outfits.fit(m)
	return frame
func card(w: String) -> PanelContainer:
	var on := SurvivalData.open(w); var q: Dictionary = SurvivalData.PLACES[w]; var best := SurvivalData.metres(w)
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.wood()); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 280; p.add_child(v)
	var pic := chase(w, Vector2(280, 230)); v.add_child(pic)
	if not on: for c in pic.get_children(): c.modulate = Color(0.4, 0.36, 0.42)
	if not on: var k: Control = preload("res://scripts/world_map.gd").lock(84, Color("ffe9a0")); k.position = Vector2(98, 72); pic.add_child(k)
	var head := HBoxContainer.new(); v.add_child(head); var l := UiKit.label(Loc.t(w), 24, Color("ffd95e")); l.size_flags_horizontal = SIZE_EXPAND_FILL; head.add_child(l); head.add_child(preload("res://scripts/ride_hud.gd").medal(SurvivalData.medal(best), 48))
	var t := UiKit.label(Loc.t("s_best") % best if on else (Loc.t("m_first") if q.needs == "" else Loc.t("s_need") % ([q.metres, Loc.t(q.needs)])), 19, Color.WHITE if on else Color("ffe9a0"), 6); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 280; v.add_child(t)
	var b := UiKit.button(Loc.t("s_run" if on else "c_locked"), "yellow" if on else "grey", func(): Game.play_survival(w), 28, 210); b.name = "Run_" + w; b.disabled = not on; b.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(b)
	return p
func go_back() -> void: Game.show_games()
