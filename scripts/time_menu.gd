extends Control
## The page of Time Attack: a column for each world, a button for each level with its medal and best time.
const RIDE_HUD := preload("res://scripts/ride_hud.gd")
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.45))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("m_time"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 14; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 74; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); center.add_child(v)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); v.add_child(row)
	for w in Worlds.WORLDS: row.add_child(column(w))
	var tip := UiKit.label(Loc.t("t_page_d"), 20, Color("ffe9a0")); tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(tip)
func column(w: Dictionary) -> PanelContainer:
	var p := PanelContainer.new(); var s := UiKit.wood(); s.content_margin_left = 16; s.content_margin_right = 16; s.content_margin_top = 16; s.content_margin_bottom = 24; p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); v.custom_minimum_size.x = 206; p.add_child(v)
	var frame := Control.new(); frame.custom_minimum_size = Vector2(206, 74); frame.clip_contents = true; frame.add_child(UiKit.cover("world/bg_%s_far" % w.id)); frame.add_child(UiKit.cover("world/bg_%s_mid" % w.id)); v.add_child(frame)
	if w.premium: frame.add_child(UiKit.badge())
	var l := UiKit.label(Loc.t(w.id), 19, Color("ffd95e"), 6); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	for n in range(1, int(w.levels) + 1): v.add_child(cell(w.id, n))
	return p
func cell(world: String, n: int) -> Button:
	var id := world + str(n); var on := TimeAttack.open(world, n); var time: float = Save.data.times.get(id, INF)
	var b := UiKit.button("", "green" if on else "grey", func(): Game.play_timed(world, n), 22, 206); b.name = "Time_" + id; b.disabled = not on; b.custom_minimum_size.y = 78
	var row := HBoxContainer.new(); row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); row.offset_left = 14; row.offset_right = -10; row.offset_bottom = -7; row.add_theme_constant_override("separation", 10); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(row)
	var num := UiKit.label(str(n), 34); num.size_flags_vertical = SIZE_SHRINK_CENTER; row.add_child(num)
	if not on: var k: Control = preload("res://scripts/world_map.gd").lock(40, Color("ffe9a0")); k.size_flags_vertical = SIZE_SHRINK_CENTER; row.add_child(k); return b
	var m := TimeAttack.medal(id, time); var c := RIDE_HUD.medal(m, 46); c.size_flags_vertical = SIZE_SHRINK_CENTER; row.add_child(c)
	var t := VBoxContainer.new(); t.alignment = BoxContainer.ALIGNMENT_CENTER; t.add_theme_constant_override("separation", -4); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(t)
	t.add_child(UiKit.label(TimeAttack.text(time) if time < INF else "-:--", 23))
	if m < 3: t.add_child(UiKit.label("> " + TimeAttack.text(TimeAttack.limit(id, m + 1)), 15, Color("ffe9a0"), 5))
	return b
func go_back() -> void: Game.show_games()
