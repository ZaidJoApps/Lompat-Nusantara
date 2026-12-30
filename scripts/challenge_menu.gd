extends Control
## The page of the challenges: the task of the day on top, the Boss Rush and a duel with each boss below.
const HUD := preload("res://scripts/arena_hud.gd")
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); Sfx.song("menu")
	add_child(UiKit.cover("ui/map")); add_child(UiKit.veil(0.45))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var title := UiKit.label(Loc.t("challenges"), 40, Color("ffd95e"), 12); title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); title.grow_horizontal = Control.GROW_DIRECTION_BOTH; title.offset_top = 14; add_child(title)
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top = 74; center.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(center)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); center.add_child(v)
	v.add_child(daily())
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); v.add_child(row)
	row.add_child(rush())
	for k in Arena.BOSSES: row.add_child(duel(k))
func panel() -> PanelContainer:
	var p := PanelContainer.new(); var s := UiKit.wood(); s.content_margin_left = 22; s.content_margin_right = 22; s.content_margin_top = 16; s.content_margin_bottom = 22; p.add_theme_stylebox_override("panel", s); return p
func text(s: String, px: int, c := UiKit.CREAM, wide := 0.0) -> Label:
	var l := UiKit.label(s, px, c, 5)
	if wide > 0: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = wide
	return l
func daily() -> PanelContainer:
	var q := Daily.task(); var p := panel(); var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 26); p.add_child(row)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_child(v)
	v.add_child(text(Loc.t("d_title"), 26, Color("ffd95e")))
	v.add_child(text(Loc.t("d_" + q.id) % Daily.NEED[q.id] if "%d" in Loc.t("d_" + q.id) else Loc.t("d_" + q.id), 22, Color.WHITE))
	v.add_child(text(Loc.t("d_tomorrow") if q.paid else "%d / %d" % [mini(q.have, Daily.NEED[q.id]), Daily.NEED[q.id]], 19, Color("b8f0a0") if q.paid else UiKit.CREAM))
	var w := VBoxContainer.new(); w.alignment = BoxContainer.ALIGNMENT_CENTER; w.add_theme_constant_override("separation", 4); row.add_child(w)
	var card := HBoxContainer.new(); card.add_theme_constant_override("separation", 3); w.add_child(card)
	for i in Daily.CARD: card.add_child(HUD.star(i < Daily.stamps(), 50.0 if i == Daily.CARD - 1 else 38.0))
	w.add_child(text(Loc.t("d_card") % (Daily.PAY + Daily.CARD_PAY), 17))
	var u := VBoxContainer.new(); u.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_child(u)
	var pay := HBoxContainer.new(); pay.alignment = BoxContainer.ALIGNMENT_CENTER; u.add_child(pay); pay.add_child(UiKit.icon("ui/coin", 36)); pay.add_child(UiKit.label("+%d" % (Daily.PAY + (Daily.CARD_PAY if Daily.stamps() == Daily.CARD - 1 and not q.paid else 0)), 24))
	var go := UiKit.button(Loc.t("d_ok" if q.paid else "d_go"), "grey" if q.paid else "yellow", func(): if q.id in ["slide", "maze"]: Game.show_rides() elif q.id == "run": Game.show_survival() else: Game.show_map(), 22, 150); go.name = "DailyGo"; go.disabled = q.paid; go.visible = q.id != "boss" or q.paid; u.add_child(go)
	return p
func picture(kinds: Array, dark: bool) -> Control:
	var frame := Control.new(); frame.custom_minimum_size = Vector2(230, 128); frame.clip_contents = true
	var bg := UiKit.cover("world/bg_%s_far" % Arena.BOSSES[kinds[kinds.size() - 1]].world); frame.add_child(bg)
	for i in kinds.size():
		var b := Sprite2D.new(); b.texture = load("res://assets/chars/%s.png" % Boss.SHEET[kinds[i]]); b.hframes = 4; b.vframes = 3; b.frame = 2 if kinds.size() > 1 else 10; b.scale = Vector2.ONE * (0.42 if kinds.size() == 1 else 0.33)
		b.position = Vector2(115 + (i - (kinds.size() - 1) / 2.0) * 72, 74 if kinds.size() == 1 else 82); frame.add_child(b)
	if dark: frame.modulate = Color(0.28, 0.24, 0.26)
	return frame
func shell(kinds: Array, dark: bool, head: String) -> Array:
	var p := panel(); var v := VBoxContainer.new(); v.custom_minimum_size.x = 240; v.add_theme_constant_override("separation", 7); p.add_child(v)
	v.add_child(picture(kinds, dark)); var l := UiKit.label(head, 22, Color("ffd95e"), 6); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	return [p, v]
func finish(v: Node, s: String, look: String, call: Callable, id: String) -> Button:
	var gap := Control.new(); gap.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(gap)
	var b := UiKit.button(s, look, call, 24, 200); b.name = id; b.size_flags_horizontal = SIZE_SHRINK_CENTER; b.disabled = look == "grey"; v.add_child(b); return b
func rush() -> PanelContainer:
	var open := Arena.order(); var a := shell(Arena.BOSSES.keys(), open.is_empty(), Loc.t("c_rush")); var v: Node = a[1]; var best: int = Save.data.arena.rush
	v.add_child(text(Loc.t("c_rush_d"), 17, UiKit.CREAM, 240))
	if open.is_empty(): v.add_child(text(Loc.t("c_first"), 17, Color("ffe9a0"), 240)); finish(v, Loc.t("c_start"), "grey", Callable(), "Rush"); return a[0]
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 12); v.add_child(row)
	row.add_child(preload("res://scripts/ride_hud.gd").medal(Arena.medal(best), 44)); row.add_child(text(Loc.t("c_best") % best, 20, Color.WHITE))
	finish(v, Loc.t("c_start"), "yellow", func(): Game.play_rush(), "Rush").grab_focus.call_deferred(); return a[0]
func duel(k: String) -> PanelContainer:
	var open := Arena.open(k); var a := shell([k], not open, Loc.t("c_" + k)); var v: Node = a[1]; var w: String = Arena.BOSSES[k].world; var got: int = Save.data.arena.stars.get(k, 0)
	for i in 3:
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8); v.add_child(row)
		row.add_child(HUD.star((got >> i) & 1 == 1, 30)); row.add_child(text([Loc.t("c_star1"), Loc.t("c_star2"), Loc.t("c_star3") % Arena.BOSSES[k].fast][i], 18, Color.WHITE if (got >> i) & 1 else UiKit.CREAM))
	if open:
		if Save.data.arena.times.has(k): v.add_child(text(Loc.t("c_time") % HUD.clock(Save.data.arena.times[k]), 17, Color("b8f0a0")))
		finish(v, Loc.t("c_fight"), "green", func(): Game.play_duel(k), "Duel_" + k)
	else:
		v.add_child(text(Loc.t("c_own") % Loc.t(w), 17, Color("ffe9a0"), 240))
		finish(v, Loc.t("premium") if Worlds.is_premium(w) and not Worlds.is_owned(w) else Loc.t("c_locked"), "grey", Callable(), "Duel_" + k)
	return a[0]
func go_back() -> void: Game.show_games()
