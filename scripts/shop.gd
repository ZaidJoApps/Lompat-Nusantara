extends Control
## The shop. For coins: 8 outfits and 2 hats. For real money (Google Play, or COMING SOON): 6 batik skins, 6 hats, 3 premium
## skins. And the list of goals.
var page := "clothes"
var note := ""
var box: HBoxContainer               # the purse

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.song("menu")
	Worlds.purchase_finished.connect(_bought); Worlds.restore_finished.connect(_restored); Worlds.ownership_changed.connect(build); Ads.came.connect(ad_came)
	build(); UnlockShow.start.call_deferred(UnlockShow.due(false))

func add_ad(purse: Node) -> void:
	if page != "clothes" or purse.has_node("Ad_shop"): return      # never beside a real-money button
	var ad := Ads.button("shop", Loc.t("ad_shop") % Ads.SHOP_COINS, func(): Save.gift(Ads.SHOP_COINS); Sfx.play("coin"); build.call_deferred(), 20, 180)
	if ad != null: purse.add_child(ad)
func ad_came() -> void: add_ad(box)                                # an ad got ready while the shop was open
func build() -> void:
	Goals.check()
	for c in get_children(): remove_child(c); c.queue_free()
	add_child(UiKit.cover("ui/menu")); add_child(UiKit.veil(0.5))
	var back := UiKit.button(Loc.t("back"), "red", go_back, 24, 150); back.position = Vector2(20, 18); add_child(back)
	var purse := HBoxContainer.new(); purse.position = Vector2(196, 24); purse.add_child(UiKit.icon("ui/coin", 44)); purse.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(purse)
	box = purse; add_ad(purse)
	var middle := CenterContainer.new(); middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); middle.offset_top = 70; middle.mouse_filter = MOUSE_FILTER_IGNORE; add_child(middle)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); middle.add_child(v)
	var hint := UiKit.label(Loc.t("shop_d"), 22, Color("ffe9a0")); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(hint)
	var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 16); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	if page == "goals":
		grid.columns = 2; hint.text = Loc.t("goals_d")
		for id in Goals.LIST: grid.add_child(goal(id))
	elif page == "premium":
		grid.columns = 3; hint.text = note if note != "" else Loc.t("premium_d")
		for id in Outfits.PREMIUM: grid.add_child(premium(id))
		if TesterProvider.allowed(): v.add_child(TesterProvider.button())
		else: var b := UiKit.button(Loc.t("restore"), "teal", func(): note = Loc.t("restoring"); build(); Worlds.restore(), 20, 300); b.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(b)
	elif page == "hats":
		hint.text = note if note != "" else Loc.t("hats_d")
		for id in Outfits.HATS: grid.add_child(card(id))
	else:
		if page == "skins": grid.columns = 3; hint.text = note if note != "" else Loc.t("premium_d")
		for id in Outfits.LIST: if Outfits.is_skin(id) == (page == "skins"): grid.add_child(card(id))
	if page in ["skins", "hats"] and TesterProvider.allowed(): v.add_child(TesterProvider.button())
	var tabs := HBoxContainer.new(); tabs.add_theme_constant_override("separation", 8); tabs.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); tabs.grow_horizontal = Control.GROW_DIRECTION_BEGIN; tabs.offset_right = -20; tabs.offset_top = 16; add_child(tabs)
	for k in ["clothes", "skins", "premium", "hats", "goals"]:
		var b := UiKit.button(Loc.t(k), "yellow" if k == page else "teal", func(): page = k; note = ""; build(), 18, 132); b.focus_mode = Control.FOCUS_NONE; tabs.add_child(b)

func card(id: String) -> PanelContainer:
	var hats := page == "hats"
	var on: bool = (Outfits.hat() if hats else Outfits.current()) == id; var price: int = Outfits.HATS[id] if hats else Outfits.price(id); var paid := price < 0; var mine: bool = Outfits.owns(id) if paid else id in (Save.data.hats if hats else Save.data.outfits)
	var p := PanelContainer.new(); var s := UiKit.box(Color("fff3d6") if not on else Color("ffe08a"), Color("4a2410"), 20, 4); s.set_content_margin_all(10); p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); v.custom_minimum_size.x = 250; p.add_child(v)
	var n := UiKit.label(Loc.t(id), 20, UiKit.BROWN, 0); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(n)
	var pic := bimo(Outfits.clothes() if hats else id, id if hats else Outfits.hat(), 14 if on else 0, hats); v.add_child(pic)
	if paid: pic.add_child(UiKit.badge())
	var b: Button
	if on and hats: b = UiKit.button(Loc.t("take_off"), "red", func(): Save.put_hat(""); build(), 20, 220)
	elif on: b = UiKit.button(Loc.t("wearing"), "grey", Callable(), 20, 220); b.disabled = true
	elif mine: b = UiKit.button(Loc.t("wear"), "teal", put.bind(id), 20, 220)
	elif paid and Worlds.has_shop(): b = UiKit.button(Loc.t("buy") % Worlds.price(Worlds.goods()[id]), "green", func(): Worlds.buy_thing(id), 20, 220); b.disabled = not Worlds.can_buy_thing(id)
	elif paid: b = UiKit.button(Loc.t("soon"), "grey", Callable(), 18, 220); b.disabled = true
	elif Save.data.coins >= price: b = UiKit.button(str(price), "green", func(): if (Save.buy_hat(id) if hats else Save.buy_outfit(id)): UnlockShow.start([{"kind": "hat" if hats else "outfit", "id": id, "coins": true}]); build(), 22, 220)
	else: b = UiKit.button(Loc.t("need") % (price - int(Save.data.coins)), "grey", Callable(), 18, 220); b.disabled = true
	if not mine and not paid and not b.disabled: b.icon = preload("res://assets/ui/coin.png"); b.expand_icon = true; b.add_theme_constant_override("icon_max_width", 30)
	b.name = "Buy_" + id; b.custom_minimum_size.y = 48; v.add_child(b)
	return p

## A premium skin: worn when the shop has confirmed it, bought with the shop's own price, else COMING SOON.
func premium(id: String) -> PanelContainer:
	var on := Outfits.current() == id
	var p := PanelContainer.new(); var s := UiKit.box(Color("f1e2ff") if not on else Color("ffe08a"), Color("4a2410"), 20, 4); s.set_content_margin_all(12); p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); v.custom_minimum_size.x = 300; p.add_child(v)
	var n := UiKit.label(Loc.t(id), 24, UiKit.BROWN, 0); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(n)
	var c := Control.new(); c.custom_minimum_size = Vector2(300, 290); c.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(c)
	var b := Sprite2D.new(); Outfits.dress(b, id, ""); b.scale = Vector2.ONE * 1.05; b.position = Vector2(150, 142); c.add_child(b)
	var frames := [0, 0, 0, 1, 0, 0, 14, 14, 14] if not on else [15, 15, 10, 10, 15, 15, 14, 14, 14]
	var tw := b.create_tween().set_loops()                            # he moves a little
	for f in frames: tw.tween_callback(func(): b.frame = f); tw.tween_interval(0.14 if f == 1 else 0.45)
	var o: Button
	if on: o = UiKit.button(Loc.t("take_off"), "red", func(): Save.wear(Outfits.clothes()); build(), 22, 270)
	elif Outfits.owns(id): o = UiKit.button(Loc.t("wear"), "teal", func(): Save.wear_skin(id); Sfx.play("power"); build(), 22, 270)
	elif Worlds.has_shop(): o = UiKit.button(Loc.t("buy") % Worlds.price(Outfits.PREMIUM[id].product), "green", func(): Worlds.buy_thing(id), 22, 270); o.disabled = not Worlds.can_buy_thing(id)
	else: o = UiKit.button(Loc.t("soon"), "grey", Callable(), 22, 270); o.disabled = true
	o.name = "Premium_" + id; v.add_child(o)
	if TesterProvider.allowed(): v.add_child(UiKit.button(Loc.t("u_test"), "teal", func(): UnlockShow.start([{"kind": "premium", "id": id, "paid": true}]), 17, 270))
	return p
func _bought(product: String, result: String) -> void:
	note = Loc.t({"ok": "skin_ok", "pending": "skin_pending", "cancel": "buy_cancel", "unavailable": "no_shop"}.get(result, "buy_error")); build(); UnlockShow.bought(product, result)
func _restored(found: bool, answered: bool) -> void:
	note = Loc.t("restore_ok" if found else ("restore_none" if answered else ("restore_fail" if Worlds.provider.available() else "no_shop"))); build()

func goal(id: String) -> PanelContainer:
	var g: Dictionary = Goals.LIST[id]; var done := Goals.done(id)
	var p := PanelContainer.new(); var s := UiKit.box(Color("ffe08a") if done else Color("fff3d6"), Color("4a2410"), 16, 4); s.set_content_margin_all(8); s.content_margin_left = 16; s.content_margin_right = 16; p.add_theme_stylebox_override("panel", s)
	var row := HBoxContainer.new(); row.custom_minimum_size = Vector2(500, 60); row.add_theme_constant_override("separation", 12); p.add_child(row)
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 0); v.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_child(v)
	v.add_child(UiKit.label(Loc.t(id), 20, UiKit.BROWN, 0))
	v.add_child(UiKit.label(Loc.t("goal_done") if done else "%d / %d" % [mini(Goals.progress(id), g.need), g.need], 17, Color("8a5a2a"), 0))
	row.add_child(UiKit.label("+%d" % g.coins, 22, UiKit.BROWN, 0)); row.add_child(UiKit.icon("ui/coin", 36))
	return p

func put(id: String) -> void:
	if page == "hats": Save.put_hat(id)
	else: Save.wear(id)
	build()

## Bimo in these clothes; `close` shows his head large, with room for the tallest hat.
func bimo(clothes: String, hat: String, frame: int, close: bool) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(250, 150); c.clip_contents = true; c.mouse_filter = MOUSE_FILTER_IGNORE
	var b := Sprite2D.new(); Outfits.dress(b, clothes, hat); b.frame = frame
	b.scale = Vector2.ONE * (0.82 if close else 0.55); b.position = Vector2(118, 134 if close else 86); c.add_child(b)
	Outfits.fit(b)
	return c
func go_back() -> void: Game.show_menu()
