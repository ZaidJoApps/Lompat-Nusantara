extends Control
## The clothes shop: 8 outfits and 8 hats, paid with collected coins only.
var page := "clothes"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.song("menu")
	build()

func build() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	add_child(UiKit.cover("ui/menu")); add_child(UiKit.veil(0.5))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var purse := HBoxContainer.new(); purse.position = Vector2(196, 24); purse.add_child(UiKit.icon("ui/coin", 44)); purse.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(purse)
	var middle := CenterContainer.new(); middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); middle.offset_top = 70; middle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(middle)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); middle.add_child(v)
	var hint := UiKit.label(Loc.t("shop_d"), 22, Color("ffe9a0")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(hint)
	var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 16); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	for id in (Outfits.LIST if page == "clothes" else Outfits.HATS): grid.add_child(card(id))
	var tabs := HBoxContainer.new(); tabs.add_theme_constant_override("separation", 10); tabs.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); tabs.grow_horizontal = Control.GROW_DIRECTION_BOTH; tabs.offset_top = 16; add_child(tabs)
	for k in ["clothes", "hats"]:
		var b := UiKit.button(Loc.t(k), "yellow" if k == page else "teal", func(): page = k; build(), 22, 170); b.focus_mode = Control.FOCUS_NONE; tabs.add_child(b)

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
	elif Save.data.coins >= price: b = UiKit.button(str(price), "green", func(): if (Save.buy_hat(id) if hats else Save.buy_outfit(id)): Sfx.play("chest"); build(), 22, 220)
	else: b = UiKit.button(Loc.t("need") % (price - int(Save.data.coins)), "grey", Callable(), 18, 220); b.disabled = true
	if not mine and not b.disabled: b.icon = preload("res://assets/ui/coin.png"); b.expand_icon = true; b.add_theme_constant_override("icon_max_width", 30)
	b.name = "Buy_" + id; b.custom_minimum_size.y = 48; v.add_child(b)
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
