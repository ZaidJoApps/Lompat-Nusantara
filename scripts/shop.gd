extends Control
## The clothes shop: 8 outfits, 6 printed skins and 8 hats, for collected coins or for a goal; and the list of goals.
var page := "clothes"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.song("menu")
	build()

func build() -> void:
	Goals.check()
	for c in get_children(): remove_child(c); c.queue_free()
	add_child(UiKit.cover("ui/menu")); add_child(UiKit.veil(0.5))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var purse := HBoxContainer.new(); purse.position = Vector2(196, 24); purse.add_child(UiKit.icon("ui/coin", 44)); purse.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(purse)
	var middle := CenterContainer.new(); middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); middle.offset_top = 70; middle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(middle)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); middle.add_child(v)
	var hint := UiKit.label(Loc.t("shop_d"), 22, Color("ffe9a0")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(hint)
	var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 16); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	if page == "goals":
		grid.columns = 2; hint.text = Loc.t("goals_d")
		for id in Goals.LIST: grid.add_child(goal(id))
	elif page == "hats": for id in Outfits.HATS: grid.add_child(card(id))
	else:
		if page == "skins": grid.columns = 3
		for id in Outfits.LIST: if Outfits.is_skin(id) == (page == "skins"): grid.add_child(card(id))
	var tabs := HBoxContainer.new(); tabs.add_theme_constant_override("separation", 10); tabs.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); tabs.grow_horizontal = Control.GROW_DIRECTION_BOTH; tabs.offset_top = 16; add_child(tabs)
	for k in ["clothes", "skins", "hats", "goals"]:
		var b := UiKit.button(Loc.t(k), "yellow" if k == page else "teal", func(): page = k; build(), 20, 150); b.focus_mode = Control.FOCUS_NONE; tabs.add_child(b)

func card(id: String) -> PanelContainer:
	var hats := page == "hats"
	var on: bool = (Save.data.hat if hats else Save.data.wear) == id; var mine: bool = id in (Save.data.hats if hats else Save.data.outfits); var price: int = Outfits.HATS[id] if hats else Outfits.price(id)
	var p := PanelContainer.new(); var s := UiKit.box(Color("fff3d6") if not on else Color("ffe08a"), Color("4a2410"), 20, 4); s.set_content_margin_all(10); p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.custom_minimum_size.x = 250; p.add_child(v)
	var n := UiKit.label(Loc.t(id), 20, UiKit.BROWN, 0); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(n)
	v.add_child(bimo(Save.data.wear if hats else id, id if hats else Save.data.hat, 14 if on else 0, hats))
	var b: Button
	if on and hats: b = UiKit.button(Loc.t("take_off"), "red", func(): Save.put_hat(""); build(), 20, 220)
	elif on: b = UiKit.button(Loc.t("wearing"), "grey", Callable(), 20, 220); b.disabled = true
	elif mine: b = UiKit.button(Loc.t("wear"), "teal", put.bind(id), 20, 220)
	elif not hats and price < 0: b = UiKit.button(Loc.t(Goals.of_skin(id)), "grey", Callable(), 17, 220); b.disabled = true
	elif Save.data.coins >= price: b = UiKit.button(str(price), "green", func(): if (Save.buy_hat(id) if hats else Save.buy_outfit(id)): Sfx.play("chest"); build(), 22, 220)
	else: b = UiKit.button(Loc.t("need") % (price - int(Save.data.coins)), "grey", Callable(), 18, 220); b.disabled = true
	if not mine and not b.disabled: b.icon = preload("res://assets/ui/coin.png"); b.expand_icon = true; b.add_theme_constant_override("icon_max_width", 30)
	b.name = "Buy_" + id; b.custom_minimum_size.y = 48; v.add_child(b)
	return p

func goal(id: String) -> PanelContainer:
	var g: Dictionary = Goals.LIST[id]; var done := Goals.done(id)
	var p := PanelContainer.new(); var s := UiKit.box(Color("ffe08a") if done else Color("fff3d6"), Color("4a2410"), 16, 4); s.set_content_margin_all(8); s.content_margin_left = 16; s.content_margin_right = 16; p.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new(); row.custom_minimum_size = Vector2(500, 60); row.add_theme_constant_override("separation", 12); p.add_child(row)
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 0); v.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_child(v)
	v.add_child(UiKit.label(Loc.t(id), 20, UiKit.BROWN, 0))
	v.add_child(UiKit.label(Loc.t("goal_done") if done else "%d / %d" % [mini(Goals.progress(id), g.need), g.need], 17, Color("8a5a2a"), 0))
	if g.has("skin"): row.add_child(UiKit.label(Loc.t(g.skin), 18, Color("7a3fae"), 0))
	else: row.add_child(UiKit.label("+%d" % g.coins, 22, UiKit.BROWN, 0)); row.add_child(UiKit.icon("ui/coin", 36))
	return p

func put(id: String) -> void:
	if page == "hats": Save.put_hat(id)
	else: Save.wear(id)
	build()

## Bimo in these clothes; `close` shows his head large, with room for the tallest hat.
func bimo(clothes: String, hat: String, frame: int, close: bool) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(250, 150); c.clip_contents = true; c.mouse_filter = MOUSE_FILTER_IGNORE
	var b := Sprite2D.new(); b.texture = Player.TEX; b.hframes = 8; b.vframes = 3; b.frame = frame; b.material = Outfits.material(clothes)
	b.scale = Vector2.ONE * (0.82 if close else 0.55); b.position = Vector2(118, 134 if close else 86); c.add_child(b)
	Outfits.put_on(b, hat); Outfits.fit(b)
	return c
func go_back() -> void: Game.show_menu()
