extends Control
## The painted sea with five islands. Tap an island = its details (picture, story, progress, FREE / PREMIUM, play)
## in the panel on the right. The panel has its own place: it never covers an island.
const SPOT := {"kampung": Vector2(0.20, 0.72), "pasar": Vector2(0.305, 0.36), "hutan": Vector2(0.525, 0.48), "pulau": Vector2(0.80, 0.585), "gunung": Vector2(0.835, 0.235)}
const SEA := Vector2(1264, 848)       # the painted part of map_long.png; below it there is only more sea
const LAND := Rect2(40, 0, 1195, 775) # all islands
const PANEL := 488.0
const FACE := preload("res://assets/chars/bimo.png")
var focus := ""
var pick := "kampung"
var map: TextureRect
var pins := {}
var card: PanelContainer
var note := ""
var clock := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.song("menu")
	map = TextureRect.new(); map.texture = preload("res://assets/ui/map_long.png"); map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; map.mouse_filter = MOUSE_FILTER_IGNORE; add_child(map)
	var paths := Control.new(); paths.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); paths.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paths.draw.connect(_draw_path.bind(paths)); add_child(paths)
	for w in Worlds.WORLDS:
		var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(choose.bind(w.id)); add_child(b)
		var tag := PanelContainer.new(); tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tag); pins[w.id] = {"button": b, "tag": tag}
	var back := UiKit.button(Loc.t("back"), "red", func(): Game.show_menu(), 24, 150); back.position = Vector2(20, 18); add_child(back)
	var coins := HBoxContainer.new(); coins.position = Vector2(196, 24); coins.add_child(UiKit.icon("ui/coin", 44)); coins.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(coins)
	var shop := UiKit.button(Loc.t("shop"), "yellow", func(): Game.show_shop(), 22, 130); shop.position = Vector2(330, 20); add_child(shop)
	var slide := UiKit.button(Loc.t("rides"), "green", func(): Game.games_back = Callable(); Game.show_rides(), 22, 170); slide.position = Vector2(474, 20); add_child(slide); UiKit.dot(slide)
	card = PanelContainer.new(); card.add_theme_stylebox_override("panel", UiKit.wood()); add_child(card)
	Worlds.ownership_changed.connect(refresh); Worlds.purchase_finished.connect(_bought); Worlds.restore_finished.connect(_restored)
	resized.connect(place)
	pick = focus if focus != "" else "kampung"
	if focus == "":
		for w in Worlds.WORLDS: if Worlds.can_enter(w.id) and not Save.is_done(w.id): pick = w.id; break
	refresh(); UnlockShow.start.call_deferred(UnlockShow.due(true))

func point(id: String) -> Vector2:                                  # island place on the covered picture
	return map.position + SEA * zoom() * SPOT[id]
func zoom() -> float:                                                # all islands fit left of the panel, and the sea reaches it
	var free := size.x - PANEL
	return maxf(minf(free / LAND.size.x, size.y / LAND.size.y), free / SEA.x)

func refresh() -> void:
	for id in pins:
		var tag: PanelContainer = pins[id].tag
		for c in tag.get_children(): c.free()
		var s := UiKit.box(Color("ffc531") if id == pick else UiKit.CREAM, UiKit.BROWN, 16, 3); s.content_margin_left = 12; s.content_margin_right = 12; s.content_margin_top = 3; s.content_margin_bottom = 7
		tag.add_theme_stylebox_override("panel", s)
		var row := HBoxContainer.new(); tag.add_child(row)
		if not Worlds.can_enter(id) or not Worlds.is_owned(id): row.add_child(lock(24))
		row.add_child(UiKit.label(Loc.t(id), 20, UiKit.BROWN, 0))
		if Save.is_done(id): row.add_child(UiKit.icon("ui/coin", 24))
		tag.reset_size()
	fill_card(); place()

static func lock(px: float, bow := UiKit.BROWN) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(px, px); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_arc(Vector2(px / 2, px * 0.42), px * 0.24, PI, TAU, 14, bow, px * 0.13)
		c.draw_style_box(UiKit.box(Color("e0a030"), UiKit.BROWN, int(px * 0.14), 0), Rect2(px * 0.12, px * 0.42, px * 0.76, px * 0.54))
		c.draw_circle(Vector2(px / 2, px * 0.68), px * 0.09, UiKit.BROWN))
	return c

func place() -> void:
	put_cards()
	put_cards.call_deferred()                                        # again when the texts know their height
func put_cards() -> void:
	var k := zoom(); var free := size.x - PANEL
	map.size = map.texture.get_size() * k; map.position = Vector2(minf(0.0, (free - LAND.size.x * k) / 2 - LAND.position.x * k), 0)
	for id in pins:
		var p := point(id)
		pins[id].button.size = Vector2(310, 250) * k; pins[id].button.position = p - pins[id].button.size / 2
		pins[id].tag.position = Vector2(clampf(p.x - pins[id].tag.size.x / 2, 6, free - pins[id].tag.size.x - 6), p.y + 84 * k)
	card.position = Vector2(free, -20); card.size = Vector2(PANEL + 26, size.y + 40)

func choose(id: String) -> void:
	Sfx.play("click"); note = ""
	pick = id; refresh()

func text(s: String, px: int, c := UiKit.CREAM) -> Label:
	var l := UiKit.label(s, px, c, 5); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 420
	return l

func fill_card() -> void:
	for c in card.get_children(): card.remove_child(c); c.queue_free()
	var w := Worlds.get_world_info(pick)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = SIZE_SHRINK_BEGIN; card.add_child(v)
	var frame := PanelContainer.new(); var fs := UiKit.box(Color.BLACK, UiKit.BROWN, 10, 0); fs.set_content_margin_all(5); frame.add_theme_stylebox_override("panel", fs); v.add_child(frame); frame.visible = not (w.premium and Worlds.has_shop() and not Worlds.is_owned(pick))      # room for the shop buttons
	var art := TextureRect.new(); art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; art.custom_minimum_size = Vector2(420, 96 if w.premium else 190); art.clip_contents = true
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/world/bg_%s_far.png" % pick); at.region = Rect2(0, 300, 1248, 420)
	art.texture = at; frame.add_child(art)
	var front := TextureRect.new(); front.texture = load("res://assets/world/bg_%s_mid.png" % pick); front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; front.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; front.clip_contents = true; frame.add_child(front)
	var head := HBoxContainer.new(); head.add_theme_constant_override("separation", 12); v.add_child(head)
	head.add_child(UiKit.label(Loc.t(pick), 30, Color("ffd95e")))
	var chip := PanelContainer.new(); var cs := UiKit.box(Color("63c74d") if not w.premium else Color("9a5fd0"), UiKit.BROWN, 12, 0); cs.content_margin_left = 10; cs.content_margin_right = 10; cs.content_margin_top = 2; cs.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel", cs); chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER; chip.add_child(UiKit.label(Loc.t("premium" if w.premium else "free"), 17)); head.add_child(chip)
	v.add_child(text(Loc.t(pick + "_d"), 19))
	var info := HBoxContainer.new(); info.add_theme_constant_override("separation", 16); v.add_child(info)
	info.add_child(UiKit.label(Loc.t("levels") % w.levels, 19, Color.WHITE, 5))
	if Worlds.is_trial(pick, 1): info.add_child(UiKit.label(Loc.t("trial"), 19, Color("b8f0a0"), 5))
	elif w.levels > 0:
		info.add_child(UiKit.label(Loc.t("complete") % Save.percent(pick), 19, Color.WHITE, 5))
	if Worlds.can_enter(pick):
		var next := Worlds.next_level(pick)
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); row.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(row)
		for n in range(1, int(w.levels) + 1): row.add_child(level_button(n, next))
		if Worlds.is_owned(pick): v.add_child(text("%d  %s" % [next, Loc.t("l_%s%d" % [pick, next])], 19, Color("ffd95e")))
	if Worlds.is_owned(pick) and Worlds.can_enter(pick): pass
	elif not w.premium:
		var b := UiKit.button(Loc.t("locked_by") % Loc.t(w.needs), "grey", Callable(), 22); b.disabled = true; v.add_child(b)
	elif w.levels == 0 or not Worlds.has_shop():                     # not on sale here: shown, never sold
		var b := UiKit.button(Loc.t("soon"), "grey", Callable(), 24); b.disabled = true; v.add_child(b)
	else:
		var b := UiKit.button(Worlds.offer(w.product), "green" if Worlds.can_buy(pick) else "grey", func(): Worlds.buy(pick), 26); b.disabled = not Worlds.can_buy(pick); v.add_child(b)
		if Worlds.can_buy_bundle(): v.add_child(UiKit.button(Loc.t("bundle") % Worlds.price(Worlds.BUNDLE), "teal", func(): Worlds.buy_bundle(), 22))
	if w.premium and TesterProvider.allowed(): v.add_child(text(Loc.t("tester"), 17, Color("ffe9a0"))); var id := pick; v.add_child(UiKit.button(Loc.t("u_test"), "teal", func(): UnlockShow.start([{"kind": "world", "id": id, "paid": true}]), 17))
	elif w.premium: v.add_child(UiKit.button(Loc.t("restore"), "teal", func(): note = Loc.t("restoring"); fill_card(); place(); Worlds.restore(), 20))
	if note != "": v.add_child(text(note, 18, Color("ffe9a0")))

func level_button(n: int, next: int) -> Button:
	var open := Worlds.can_enter(pick, n); var id := pick; var wide := 130 if Worlds.get_world_info(pick).levels < 4 else 96
	var b := UiKit.button(str(n) if open else "", "yellow" if n == next else "green", func(): Game.play(id, n), 32, wide)
	b.name = "Level%d" % n; b.disabled = not open; b.custom_minimum_size.y = 104
	if not open: var l := lock(46); l.position = Vector2(wide / 2 - 23, 24); l.size = Vector2(46, 46); b.add_child(l); return b
	for k in ["normal", "hover", "pressed"]: var s: StyleBoxFlat = b.get_theme_stylebox(k).duplicate(); s.content_margin_bottom = 44; b.add_theme_stylebox_override(k, s)
	for i in 3:
		var got: bool = ((int(Save.level(pick, n).treasures) >> i) & 1) == 1
		var c := UiKit.icon("ui/chest_open" if got else "ui/chest", 32); c.modulate = Color.WHITE if got else Color(0.3, 0.2, 0.15, 0.6)
		var px := 32.0 if wide == 130 else 26.0; c.custom_minimum_size = Vector2(px, px); c.position = Vector2(wide / 2.0 + (i - 1.5) * (px + 2), 57); c.size = Vector2(px, px); b.add_child(c)
	if Worlds.is_trial(pick, n): b.tooltip_text = Loc.t("trial")
	if n == next: focus_on.call_deferred(b.get_instance_id())
	return b

func _bought(product: String, result: String) -> void:
	note = Loc.t({"ok": "buy_ok", "pending": "buy_pending", "cancel": "buy_cancel", "unavailable": "no_shop"}.get(result, "buy_error")); refresh(); UnlockShow.bought(product, result)
func _restored(found: bool, answered: bool) -> void:
	note = Loc.t("restore_ok" if found else ("restore_none" if answered else ("restore_fail" if Worlds.provider.available() else "no_shop"))); refresh()

func _draw_path(c: Control) -> void:
	var ids := pins.keys()
	for i in ids.size() - 1:
		var a := point(ids[i]); var b := point(ids[i + 1]); var bend := (b - a).orthogonal() * 0.12
		for k in range(3, 12):
			var t := k / 14.0
			c.draw_circle(a.lerp(b, t) + bend * sin(PI * t), 6, Color(1, 1, 1, 0.85))
	var p: Vector2 = point(pick) + Vector2(0, -44 + sin(clock * 4.0) * 5.0)          # Bimo stands on the chosen island
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 26), p + Vector2(13, 26), p + Vector2(0, 44)]), Color("ffc531"))
	c.draw_circle(p, 34, UiKit.BROWN); c.draw_circle(p, 30, Color("bfe8f5"))
	c.draw_texture_rect_region(FACE, Rect2(p.x - 29, p.y - 27, 58, 54), Rect2(272 * 6 + 84, 256 + 34, 108, 100))

func _process(delta: float) -> void:
	clock += delta
	get_child(1).queue_redraw()
func go_back() -> void: Game.show_menu()

func focus_on(id: int) -> void:                                      # the card may have been rebuilt in the meantime
	var b := instance_from_id(id) as Control
	if b != null and b.is_inside_tree(): b.grab_focus()
