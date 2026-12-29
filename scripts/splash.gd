class_name Splash extends Control
## The opening, about four seconds: a gold coin glows in the dark, jumps up and bursts into the sun, the village wakes up, the
## logo drops in and Bimo runs past with everybody after him. Everything is worked out from one clock, so any moment can be
## shown alone (tests/splash_shots). A tap, a key or Android's back goes straight to the menu.
const NIGHT := Color("1b1440")
const END := 4.7
const BURST := 0.85                 # the coin becomes the sun
const DROP := 1.65                  # the logo lands
const RUN_AT := 1.75                # Bimo comes in
const GROUND := 622.0
const COIN := preload("res://assets/ui/coin.png")
const VILLAGE := preload("res://assets/world/bg_kampung_mid.png")
const EARTH := preload("res://assets/world/ground_kampung.png")
const CHASERS := [["chicken", 4, 2, 250.0, 11.0], ["monkey", 4, 2, 470.0, 12.0], ["goose", 4, 3, 690.0, 11.0]]      # picture, columns, rows, behind Bimo, steps a second
var clock := 0.0
var hold := false                   # tests stop the clock
var over := false
var back: Control
var front: Control
var logo: Sprite2D
var bimo: Sprite2D
var studio: Label
var done_sounds := 0
var night: GradientTexture2D
var dawn: GradientTexture2D
var day: GradientTexture2D
var glow: GradientTexture2D
var pics := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP
	for c in CHASERS: pics[c[0]] = load("res://assets/chars/%s.png" % c[0])
	pics.durian = load("res://assets/chars/durian.png")
	night = sky([0.0, 0.7, 1.0], [NIGHT, NIGHT, NIGHT]); dawn = sky([0.0, 0.25, 0.48, 0.68], [Color("3b1f7a"), Color("a8357f"), Color("ff6b4a"), Color("ffc65a")]); day = sky([0.0, 0.26, 0.48, 0.66], [Color("1f9fc4"), Color("74d3cf"), Color("ffe39a"), Color("ff9d5c")])
	glow = GradientTexture2D.new(); glow.fill = GradientTexture2D.FILL_RADIAL; glow.fill_from = Vector2(0.5, 0.5); glow.fill_to = Vector2(1.0, 0.5); glow.width = 256; glow.height = 256; glow.gradient = Gradient.new()
	var o: PackedFloat32Array = []; var q: PackedColorArray = []
	for i in 9: o.append(i / 8.0); q.append(Color(1, 1, 1, pow(1.0 - i / 8.0, 2.0)))
	glow.gradient.offsets = o; glow.gradient.colors = q
	back = sheet(_draw_back)
	logo = Sprite2D.new(); logo.texture = load("res://assets/ui/logo.png"); add_child(logo)
	front = sheet(_draw_front)
	bimo = Sprite2D.new(); add_child(bimo); Outfits.dress(bimo, Outfits.current(), Outfits.hat())
	studio = UiKit.label("ZLAY STUDIO", 24, Color("fff3d6"), 9); studio.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM); studio.grow_horizontal = GROW_DIRECTION_BOTH; studio.offset_top = -50; studio.offset_bottom = -14; add_child(studio)
	show_at(0.0)
func sky(at: Array, colours: Array) -> GradientTexture2D:
	var t := GradientTexture2D.new(); t.width = 4; t.height = 256; t.fill_from = Vector2.ZERO; t.fill_to = Vector2(0, 1); t.gradient = Gradient.new(); t.gradient.offsets = PackedFloat32Array(at); t.gradient.colors = PackedColorArray(colours); return t
func sheet(paint: Callable) -> Control:
	var c := Control.new(); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; c.draw.connect(paint); add_child(c); return c

func _process(delta: float) -> void:
	if hold or over: return
	show_at(clock + minf(delta, 0.05))                                       # a slow first moment never jumps ahead
	for s in [[0.30, "jump", 1.1], [BURST, "gong", 1.25], [1.12, "angklung", 1.0], [DROP, "slam", 1.25], [2.05, "chicken", 1.0], [jump_time(), "big_jump", 1.0], [jump_time() + 0.34, "coin", 1.0], [2.95, "monkey", 1.0]].slice(done_sounds):
		if clock < s[0]: break
		done_sounds += 1; Sfx.play(s[1], s[2])
		if s[1] == "gong": Sfx.song("menu")
	if clock >= END: finish()
func finish() -> void:
	if over or Game.busy: return
	over = true; Game.show_menu()
func go_back() -> void: finish()
func _gui_input(e: InputEvent) -> void: if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and clock > 0.3: finish()
func _unhandled_input(e: InputEvent) -> void: if (e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo() and clock > 0.3: get_viewport().set_input_as_handled(); finish()

static func ease_to(t: float, from: float, long: float) -> float: var k := clampf((t - from) / long, 0.0, 1.0); return 1.0 - pow(1.0 - k, 3.0)
static func bounce_in(t: float, from: float, long: float) -> float: var k := clampf((t - from) / long, 0.0, 1.0) - 1.0; return 1.0 + 2.4 * k * k * k + 1.4 * k * k
func light() -> float: return smoothstep(1.15, 2.2, clock)
func sun() -> Vector2: return Vector2(size.x / 2, 262)
func pace() -> float: return (size.x + 260.0) / 2.0                         # wide screens: faster, the same time
func bimo_x(t: float) -> float: return -110.0 + pace() * (t - RUN_AT)
func jump_time() -> float: return RUN_AT + (size.x / 2 - 120.0 + 110.0) / pace()
func hop(t: float) -> float: var k := clampf((t - jump_time()) / 0.62, 0.0, 1.0); return 4.0 * k * (1.0 - k) * 116.0

func show_at(t: float) -> void:
	clock = t
	var mid := size.x / 2; var k := t - DROP
	logo.visible = k > -0.24; var s := 640.0 / logo.texture.get_width(); var shape := Vector2.ONE
	if k < 0.0: s *= 1.0 + 2.2 * pow(-k / 0.24, 2.0); logo.modulate.a = clampf(1.0 + (k + 0.10) / 0.14, 0.0, 1.0)
	else: var w := exp(-7.0 * k) * cos(k * 24.0) * 0.16; shape = Vector2(1.0 + w, 1.0 - w); logo.modulate.a = 1.0
	logo.position = Vector2(mid, 232); logo.scale = shape * s; logo.rotation = sin(maxf(k, 0.0) * 1.6) * 0.02
	studio.modulate.a = smoothstep(2.0, 2.5, t)
	var up := hop(t); bimo.position = Vector2(bimo_x(t), GROUND - 84.0 - up); bimo.scale = Vector2.ONE * 0.86; bimo.visible = t > RUN_AT
	bimo.frame = (4 if t < jump_time() + 0.31 else 5) if up > 4.0 else 16 + int(t * 15.0) % 8
	bimo.offset.y = 0.0; Outfits.fit(bimo)
	position = Vector2(sin(t * 90.0), cos(t * 71.0)) * 9.0 * exp(-9.0 * k) if k > 0.0 and k < 0.6 else Vector2.ZERO
	back.queue_redraw(); front.queue_redraw()

func blob(on: Control, at: Vector2, r: float, c: Color) -> void: on.draw_texture_rect(glow, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, c)
func _draw_back() -> void:
	var all := Rect2(-20, -20, size.x + 40, size.y + 40); var l := light(); var t := clock; var mid := size.x / 2
	back.draw_texture_rect(night, all, false); if t > BURST: back.draw_texture_rect(dawn, all, false, Color(1, 1, 1, smoothstep(BURST, 1.05, t)))
	if l > 0.0: back.draw_texture_rect(day, all, false, Color(1, 1, 1, l))
	for i in 46:                                                             # the last stars
		var p := Vector2(fposmod(i * 0.6180339, 1.0) * size.x, fposmod(i * 0.3819 + 0.13 * (i % 5), 1.0) * 430.0); var a := smoothstep(0.02, 0.35, t) * (1.0 - smoothstep(BURST, 1.3, t)) * (0.45 + 0.4 * sin(t * 5.0 + i))
		if a > 0.02: back.draw_circle(p, 1.4 + 1.3 * (i % 3) * 0.5, Color(1, 0.95, 0.8, a), true, -1.0, true)
	if t > BURST:
		var o := sun(); var grow := ease_to(t, BURST, 0.55); var far := size.x * 0.75 * grow
		for i in 18:                                                          # turning sun rays
			var a := TAU * i / 18.0 + t * 0.16; var n := 0.085 if i % 2 else 0.055
			back.draw_polygon([o, o + Vector2.from_angle(a - n) * far, o + Vector2.from_angle(a + n) * far], [Color(1, 0.97, 0.72, 0.62), Color(1, 0.85, 0.45, 0.0), Color(1, 0.85, 0.45, 0.0)])
		blob(back, o, 470.0 * grow, Color(1, 0.86, 0.42, 0.9)); blob(back, o, 250.0 * grow, Color(1, 0.99, 0.86, 1.0))
	for i in 3: hills(i, l)
	var h := 372.0; var w := h * VILLAGE.get_width() / VILLAGE.get_height(); var y := GROUND - h * bounce_in(t, 0.95, 0.6) + 30.0
	var tint := Color(0.42, 0.20, 0.42).lerp(Color(1.0, 0.95, 0.90), l)
	if t > 0.95: tiles(VILLAGE, w, h, y, tint)
	var e := 250.0; tiles(EARTH, e * EARTH.get_width() / EARTH.get_height(), e, size.y + 30.0 - (size.y + 30.0 - GROUND + 14.0) * ease_to(t, BURST, 0.45), Color(0.34, 0.16, 0.36).lerp(Color.WHITE, l))
	if t > BURST:                                                            # coins fly out of the burst
		var b := t - BURST
		for i in 26:                
			var a := TAU * i / 26.0 + 0.4 * (i % 3); var v := Vector2.from_angle(a) * (330.0 + 150.0 * (i % 4)); var p := sun() + v * b + Vector2(0, 620.0 * b * b)
			if b < 1.5 and p.y < size.y + 40: var r := 11.0 + 5.0 * (i % 3); var turn := maxf(absf(cos(b * 9.0 + i)), 0.12); back.draw_texture_rect(COIN, Rect2(p.x - r * turn, p.y - r, r * 2 * turn, r * 2), false)
## The picture stands in the middle, its mirrored neighbours close the sides.
func tiles(p: Texture2D, w: float, h: float, y: float, tint: Color) -> void:
	for i in range(-2, 3):
		var x := size.x / 2 + (i - 0.5) * w
		if x < size.x and x + w > 0.0: back.draw_texture_rect(p, Rect2(floorf(x), y, (-w if i % 2 else w) - (1.0 if i % 2 else -1.0), h), false, tint)
func hills(i: int, l: float) -> void:                                      # three rows of volcanoes, the far one pale
	var up := bounce_in(clock, BURST + 0.07 * i, 0.6); if clock < BURST + 0.07 * i: return
	var c: Color = [Color("8d7fc4"), Color("5f86b8"), Color("3f8f8a")][i]; c = Color("5a2a78").darkened(0.18 * i).lerp(c.lerp(Color("ffcf9a"), 0.22), l); var pts: PackedVector2Array = []
	var peaks: Array = [[-0.31, 250.0, 0.20], [0.33, 285.0, 0.23]] if i == 0 else ([[-0.47, 190.0, 0.20], [0.12, 130.0, 0.24], [0.50, 200.0, 0.18]] if i == 1 else [[-0.18, 105.0, 0.30], [0.27, 120.0, 0.30]])
	for n in 65:
		var u := n / 64.0 - 0.5; var high := 60.0
		for p in peaks: var d: float = absf(u - p[0]) / p[2]; high = maxf(high, 60.0 + p[1] * (minf(pow(maxf(0.0, 1.0 - d), 1.55), 0.86) if i < 2 else maxf(0.0, cos(minf(d, 1.0) * PI / 2))))
		pts.append(Vector2(size.x / 2 + u * (size.x + 60.0), GROUND + 10.0 - high * up))
	pts.append(Vector2(size.x + 40, size.y + 30)); pts.append(Vector2(-40, size.y + 30)); back.draw_colored_polygon(pts, c); back.draw_polyline(pts.slice(0, 65), c.lerp(Color("fff0c0"), 0.35 * l), 3.0, true)

func _draw_front() -> void:
	var t := clock; var mid := size.x / 2
	if t < BURST:                                                            # the coin: glows, ducks, jumps
		var j := clampf((t - 0.30) / (BURST - 0.30), 0.0, 1.0); var at := Vector2(mid, 360.0 + (18.0 * sin(clampf((t - 0.12) / 0.18, 0.0, 1.0) * PI) if t < 0.30 else 0.0)).lerp(sun(), 1.0 - pow(1.0 - j, 2.0))
		blob(front, at, 300.0 + 170.0 * j, Color(1, 0.745, 0.314, 0.55 + 0.35 * j)); var r := 56.0 * (1.0 + 0.35 * j); var turn := absf(cos(j * TAU * 1.5)); front.draw_texture_rect(COIN, Rect2(at.x - r * maxf(turn, 0.08), at.y - r, r * 2 * maxf(turn, 0.08), r * 2), false)
	else:
		var b := t - BURST; var f := exp(-9.0 * b); if f > 0.02: front.draw_rect(Rect2(-20, -20, size.x + 40, size.y + 40), Color(1, 0.84, 0.42, 0.95 * f))
	var k := t - DROP
	if k > 0.0:                                                              # sparkles round the logo
		for i in 12:
			var life := fposmod(k * 0.8 + i * 0.37, 1.0); var p := Vector2(mid, 232) + Vector2(cos(i * 2.4) * (335.0 + 40.0 * (i % 3)), sin(i * 2.4) * (165.0 + 20.0 * (i % 2)))
			star(p, 17.0 * sin(life * PI) * minf(1.0, k * 4.0))
		if k < 0.5: front.draw_arc(Vector2(mid, 232), 260.0 + 900.0 * k, 0, TAU, 72, Color(1, 1, 0.85, 0.7 * (1.0 - k * 2.0)), 16.0 * (1.0 - k * 2.0) + 1.0, true)
	if t < RUN_AT: return
	for i in 5:                                                              # the coins he jumps for
		var tt := jump_time() + 0.11 + 0.10 * i; var p := Vector2(bimo_x(tt) + 50.0, GROUND - 104.0 - hop(tt))
		if t < tt: var turn := maxf(absf(cos(t * 5.0 + i * 0.5)), 0.12); front.draw_texture_rect(COIN, Rect2(p.x - 19 * turn, p.y - 19, 38 * turn, 38), false)
		elif t < tt + 0.3: star(p - Vector2(0, 60.0 * (t - tt)), 24.0 * (1.0 - (t - tt) / 0.3))
	shadow(bimo_x(t), 56.0 - hop(t) * 0.2)
	for c in CHASERS:
		var x: float = bimo_x(t) - c[3]; var p: Texture2D = pics[c[0]]; var cell := Vector2(p.get_width() / float(c[1]), p.get_height() / float(c[2])); var n := int(t * c[4]) % 4; var big := cell * (166.0 / cell.y); shadow(x, 52.0)
		front.draw_texture_rect_region(p, Rect2(Vector2(x - big.x / 2, GROUND - big.y + 6.0), big), Rect2(Vector2(n % c[1], n / c[1]) * cell, cell))
	var x := bimo_x(t) - 940.0; var d: Texture2D = pics.durian; var cell := Vector2(d.get_width() / 4.0, d.get_height()); shadow(x, 58.0)
	front.draw_set_transform(Vector2(x, GROUND - 70.0 - absf(sin(t * 8.0)) * 22.0), t * 7.0, Vector2.ONE * 0.94); front.draw_texture_rect_region(d, Rect2(-cell / 2, cell), Rect2(cell * Vector2(1, 0), cell)); front.draw_set_transform(Vector2.ZERO)
	for i in 7:                                                              # dust behind the feet
		var a := fposmod(t * 3.0 + i / 7.0, 1.0); var from: float = [0.0, 250.0, 470.0, 690.0, 940.0, 250.0, 470.0][i]
		if from > 0.0 or hop(t) < 2.0: front.draw_circle(Vector2(bimo_x(t) - from - 44.0 - 80.0 * a, GROUND - 6.0 - 20.0 * a), 5.0 + 11.0 * a, Color(1, 0.95, 0.82, 0.55 * (1.0 - a)), true, -1.0, true)
func shadow(x: float, r: float) -> void: front.draw_set_transform(Vector2(x, GROUND + 2.0), 0.0, Vector2(1.0, 0.2)); front.draw_circle(Vector2.ZERO, r, Color(0.1, 0.05, 0.1, 0.28), true, -1.0, true); front.draw_set_transform(Vector2.ZERO)
func star(p: Vector2, r: float) -> void:
	if r < 1.0: return
	var q: PackedVector2Array = []
	for i in 8: q.append(p + Vector2.from_angle(i * PI / 4) * (r if i % 2 == 0 else r * 0.24))
	front.draw_colored_polygon(q, Color(1, 1, 0.88, 0.95))
