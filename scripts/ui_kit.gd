class_name UiKit
## The look of every button, panel and text: chunky candy buttons on warm wood and paper.
const BROWN := Color("4a2410")
const CREAM := Color("fff3d6")
static var _font: FontVariation
static func font() -> Font:
	if _font == null:
		_font = FontVariation.new()
		_font.base_font = ThemeDB.fallback_font
		_font.variation_embolden = 0.9
		_font.spacing_glyph = 1
	return _font

static func box(c: Color, edge: Color, radius := 20, drop := 7) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c; b.border_color = edge
	b.set_border_width_all(4); b.border_width_bottom = 4 + drop
	b.set_corner_radius_all(radius); b.corner_detail = 10
	b.content_margin_left = 22; b.content_margin_right = 22; b.content_margin_top = 8; b.content_margin_bottom = 8 + drop
	b.anti_aliasing_size = 1.2
	return b
static func paper() -> StyleBoxFlat:
	var b := box(CREAM, Color("b97a3a"), 18, 3)
	b.content_margin_left = 18; b.content_margin_right = 18; b.content_margin_top = 10; b.content_margin_bottom = 12
	b.shadow_color = Color(0, 0, 0, 0.25); b.shadow_size = 6; b.shadow_offset = Vector2(0, 4)
	return b
static func wood() -> StyleBoxFlat:
	var b := box(Color("8d5427"), BROWN, 28, 8)
	b.set_border_width_all(7); b.border_width_bottom = 14
	b.content_margin_left = 34; b.content_margin_right = 34; b.content_margin_top = 26; b.content_margin_bottom = 34
	b.shadow_color = Color(0, 0, 0, 0.35); b.shadow_size = 12; b.shadow_offset = Vector2(0, 8)
	return b

static func label(s: String, size := 26, c := Color.WHITE, outline := 8) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_override("font", font()); l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("outline_size", outline); l.add_theme_color_override("font_outline_color", BROWN)
	return l

const LOOKS := {"yellow": [Color("ffc531"), Color("c47a10")], "red": [Color("f2584a"), Color("a02a22")], "green": [Color("63c74d"), Color("2f7d34")], "teal": [Color("2cb8b0"), Color("14716f")], "grey": [Color("a9a49a"), Color("6c675e")]}
static func button(s: String, look := "yellow", on_press := Callable(), size := 28, wide := 260.0) -> Button:
	var b := Button.new()
	b.text = s
	b.add_theme_font_override("font", font()); b.add_theme_font_size_override("font_size", size)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.75))
	b.add_theme_constant_override("outline_size", 8); b.add_theme_color_override("font_outline_color", BROWN)
	var c: Color = LOOKS[look][0]; var e: Color = LOOKS[look][1]
	b.add_theme_stylebox_override("normal", box(c, e))
	b.add_theme_stylebox_override("hover", box(c.lightened(0.14), e))
	var down := box(c.darkened(0.08), e, 20, 2); down.content_margin_top = 13; down.expand_margin_top = -5
	b.add_theme_stylebox_override("pressed", down)
	b.add_theme_stylebox_override("disabled", box(LOOKS.grey[0], LOOKS.grey[1]))
	var f := StyleBoxFlat.new(); f.draw_center = false; f.set_border_width_all(4); f.border_color = Color(1, 1, 1, 0.9); f.set_corner_radius_all(22); f.set_expand_margin_all(3)
	b.add_theme_stylebox_override("focus", f)
	b.custom_minimum_size = Vector2(wide, size * 2.2)
	if on_press.is_valid(): b.pressed.connect(func(): Sfx.play("click"); on_press.call())
	return b

## The little sign on everything that is sold for real money.
static func badge() -> PanelContainer:
	var p := PanelContainer.new(); var s := box(Color("8a3fd0"), Color("ffd23c"), 10, 3); s.content_margin_left = 9; s.content_margin_right = 9; s.content_margin_top = 1; s.content_margin_bottom = 2; p.add_theme_stylebox_override("panel", s)
	p.name = "Badge"; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.position = Vector2(6, 4); p.add_child(label(Loc.t("premium"), 14, Color("ffe9a0"), 4)); return p
## A red dot on the button that leads to today's task, until it is done.
static func dot(b: Button) -> void:
	if Daily.task().paid or not Ads.playing_started(): return
	var c := Control.new(); c.name = "Dot"; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	c.draw.connect(func(): c.draw_circle(Vector2(-6, 6), 15, BROWN); c.draw_circle(Vector2(-6, 6), 12, Color("f2584a")); c.draw_string(font(), Vector2(-10, 14), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE))
## Beside the coins of a finished run: the same coins once more, for an ad.
static func double_coins(row: Node, n: Label, coins: int) -> void:
	if coins < Ads.DOUBLE_FROM: return
	var got: Array = []; var b := Ads.button("double", Loc.t("ad_x2"), func(): Save.gift(coins); Sfx.play("coin"); got[0].queue_free(); n.create_tween().tween_method(func(x: float): n.text = "+%d" % int(x), float(coins), coins * 2.0, 0.7), 21, 240)
	if b != null: got.append(b); row.add_child(b)
static func icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.png" % path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px); t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func cover(path: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.png" % path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func veil(a := 0.55) -> ColorRect:
	var c := ColorRect.new(); c.color = Color(0.05, 0.12, 0.16, a); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

## A wooden board in the middle of the screen; returns the column to fill.
static func board(parent: Node, title := "", wide := 480.0) -> VBoxContainer:
	var holder := Control.new(); holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); holder.name = "Board"
	holder.add_child(veil())
	var center := CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); holder.add_child(center)
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", wood()); center.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); v.custom_minimum_size.x = wide; p.add_child(v)
	if title != "":
		var l := label(title, 42, Color("ffd95e"), 12); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	parent.add_child(holder)
	p.pivot_offset = Vector2(wide / 2, 200); p.scale = Vector2(0.85, 0.85)
	p.create_tween().tween_property(p, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return v
static func close(v: Node) -> void:
	while v != null and v.name != "Board": v = v.get_parent()
	if v != null: v.queue_free()

## Settings board, used by the main menu and the pause menu.
const PRIVACY := "https://sites.google.com/view/lompat-nusantara/home"      # Google Play wants the policy inside the game too
static func settings(parent: Node, on_close: Callable) -> void:
	var v := board(parent, Loc.t("settings"), 560)
	for pair in [["music", "music"], ["sound", "sfx"]]:
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 18)
		var l := label(Loc.t(pair[0]), 28); l.custom_minimum_size.x = 170; row.add_child(l)
		var s := HSlider.new()
		s.min_value = 0; s.max_value = 1; s.step = 0.05; s.value = Save.data.settings[pair[1]]
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.custom_minimum_size.y = 56
		var track := box(Color("5d3517"), BROWN, 12, 0); track.content_margin_top = 9; track.content_margin_bottom = 9
		var fill := box(Color("ffc531"), BROWN, 12, 0); fill.content_margin_top = 9; fill.content_margin_bottom = 9
		s.add_theme_stylebox_override("slider", track); s.add_theme_stylebox_override("grabber_area", fill); s.add_theme_stylebox_override("grabber_area_highlight", fill)
		var knob := _knob()
		for k in ["grabber", "grabber_highlight", "grabber_disabled"]: s.add_theme_icon_override(k, knob)
		s.value_changed.connect(func(x): Save.data.settings[pair[1]] = x; Sfx.apply(); if pair[1] == "sfx": Sfx.play("coin"))
		row.add_child(s); v.add_child(row)
	var row2 := HBoxContainer.new(); row2.add_theme_constant_override("separation", 18)
	var l2 := label(Loc.t("language"), 28); l2.custom_minimum_size.x = 170; row2.add_child(l2)
	var lang := button(Loc.t("lang_name"), "teal", func(): Save.data.settings.lang = "en" if Save.data.settings.lang == "id" else "id"; close(v); settings(parent, on_close))
	lang.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(lang); v.add_child(row2)
	var policy := button(Loc.t("privacy"), "grey", func(): OS.shell_open(PRIVACY), 22); policy.name = "Privacy"; v.add_child(policy)
	v.add_child(button(Loc.t("back"), "yellow", func(): Save.store(); close(v); on_close.call()))
static var _knob_tex: ImageTexture
static func _knob() -> Texture2D:
	if _knob_tex == null:
		var im: Image = load("res://assets/ui/coin.png").get_image()
		if im.is_compressed(): im.decompress()
		im.resize(48, 48, Image.INTERPOLATE_LANCZOS); _knob_tex = ImageTexture.create_from_image(im)
	return _knob_tex
