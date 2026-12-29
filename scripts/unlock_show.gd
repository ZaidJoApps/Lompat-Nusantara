class_name UnlockShow extends CanvasLayer
## The big moment when something is unlocked. Clothes, skins, hats: a chest drops, shakes, bursts, and Bimo spins out of the
## light in the new look. Worlds: a chained golden lock breaks and the picture of the world gets its colours. It only shows
## what is already owned: it never unlocks anything itself. A tap skips to the end.
const TINT := {"pulau": Color("35d0d8"), "gunung": Color("ff7a2e"), "pasar": Color("ffb03a"), "hutan": Color("7ed957"), "garuda": Color("ff5a3c"), "golden": Color("ffd23c"), "maze_malam": Color("ffb03a"), "maze_candi": Color("7ed957"), "guardian": Color("6fd08a")}
static var now: UnlockShow
var queue: Array = []               # {kind: outfit / hat / premium / world / maze, id, paid: real money, coins: with coins}
var item := {}
var box: Control
var mid: Node2D
var rays: Node2D
var bits: Node2D
var prize: Node2D
var body: Sprite2D
var flash: ColorRect
var tw: Tween
var clock := 0.0
var ready_now := false
var quick := false
var power := 0.0                    # brightness of the rays
var shake := 0.0
var rain := 0.0
var sparks: Array = []              # [pos, speed, life, whole life, colour, size, kind, turn]
var tint := Color.WHITE
var broken := 0.0
var coin: Texture2D = preload("res://assets/ui/coin.png")

static func start(list: Array) -> void:
	if list.is_empty() or not is_instance_valid(Game.host): return
	if is_instance_valid(now): now.queue.append_array(list); return
	now = UnlockShow.new(); now.queue = list.duplicate(); Game.host.add_child(now)
## What was opened by playing and not celebrated yet, and purchases that were pending and are confirmed now.
static func due(worlds: bool) -> Array:
	var r: Array = []
	for w in Worlds.WORLDS: if worlds and not w.premium and Worlds.can_enter(w.id) and not w.id in Save.data.seen: Save.data.seen.append(w.id); r.append({"kind": "world", "id": w.id})
	for p in Save.data.waiting.duplicate(): if Worlds.owned.has(p): Save.data.waiting.erase(p); r.append_array(of_product(p))
	if not r.is_empty(): Save.store()
	return r
## The answer of the shop to a purchase. Only a product the shop has confirmed is celebrated.
static func bought(product: String, result: String) -> void:
	if result == "pending" and not product in Save.data.waiting: Save.data.waiting.append(product); Save.store()
	if result == "ok" and Worlds.owned.has(product):
		if product in Save.data.waiting: Save.data.waiting.erase(product); Save.store()
		start(of_product(product))
static func of_product(product: String) -> Array:
	var r: Array = []
	for s in Outfits.PREMIUM: if Outfits.PREMIUM[s].product == product: r.append({"kind": "premium", "id": s, "paid": true})
	for t in Worlds.goods(): if Worlds.goods()[t] == product and not Outfits.PREMIUM.has(t): r.append({"kind": "maze" if t.begins_with("maze_") else ("hat" if Outfits.HATS.has(t) else "outfit"), "id": t, "paid": true})
	for w in Worlds.WORLDS: if w.premium and (w.product == product or product == Worlds.BUNDLE): r.append({"kind": "world", "id": w.id, "paid": true})
	return r

func _ready() -> void: layer = 60; process_mode = Node.PROCESS_MODE_ALWAYS; Sfx.duck(true); next()
func next() -> void:
	if tw != null: tw.kill()
	for c in get_children(): remove_child(c); c.queue_free()
	if queue.is_empty(): close(); return
	item = queue.pop_front(); ready_now = false; quick = false; power = 0.0; shake = 0.0; rain = 0.0; broken = 0.0; sparks.clear(); clock = 0.0
	var world: bool = item.kind in ["world", "maze"]; tint = TINT.get(item.id, Color("ffd23c")); if item.kind == "outfit": tint = Outfits.LIST[item.id].shirt.lerp(Color("ffe27a"), 0.35)
	box = Control.new(); box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); box.mouse_filter = Control.MOUSE_FILTER_STOP; box.gui_input.connect(_tap); add_child(box)
	var dark := ColorRect.new(); dark.color = Color(tint.r * 0.10, tint.g * 0.10, tint.b * 0.14 + 0.05, 0.90); dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(dark); dark.modulate.a = 0.0
	mid = Node2D.new(); box.add_child(mid); place(); box.resized.connect(place)
	rays = Node2D.new(); rays.draw.connect(_draw_rays); mid.add_child(rays)
	prize = Node2D.new(); mid.add_child(prize)
	var chest := Node2D.new(); mid.add_child(chest); var lid := Sprite2D.new(); chest.add_child(lid)
	bits = Node2D.new(); bits.draw.connect(_draw_bits); mid.add_child(bits)
	flash = ColorRect.new(); flash.color = Color(1, 0.97, 0.86); flash.modulate.a = 0.0; flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(flash)
	tw = create_tween(); tw.tween_property(dark, "modulate:a", 1.0, 0.25)
	if world: postcard(); lid.hide(); chest.draw.connect(_draw_lock.bind(chest))
	else: lid.texture = load("res://assets/ui/chest.png"); lid.scale = Vector2.ONE * 230.0 / lid.texture.get_width(); dress()
	var rest := Vector2(0, 10) if world else Vector2(0, 130); chest.position = Vector2(0, -620); chest.scale = Vector2(0.9, 1.15)
	tw.parallel().tween_property(chest, "position", rest, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		sound("slam"); shake = 14.0
		if world: ring_of(rest, 16)
		else: puff(rest + Vector2(0, 80), 14))
	tw.tween_property(chest, "scale", Vector2(1.25, 0.78), 0.07); tw.tween_property(chest, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if item.get("coins", false):                                        # the price flies from the purse into the chest
		for i in 9: tw.tween_callback(pay.bind(rest)); tw.tween_interval(0.05)
		tw.tween_interval(0.35)
	for i in 3:                                                         # it wants to get out
		var a := 0.07 + 0.05 * i
		tw.tween_callback(func(): sound("rattle", 0.85 + 0.18 * i); shake = 5.0 + 5.0 * i; power = 0.12 + 0.10 * i; for k in 6 + 4 * i: spark(rest + Vector2(randf_range(-70, 70), randf_range(-60, 40)), Vector2(randf_range(-160, 160), randf_range(-330, -90)), 0.6, tint.lightened(0.4), 7, 1))
		for s in [1.0, -1.0, 0.7, -0.7, 0.0]: tw.tween_property(chest, "rotation", a * s, 0.05)
		tw.tween_property(chest, "scale", Vector2.ONE * (1.05 + 0.06 * i), 0.05); tw.tween_interval(0.16 - 0.04 * i)
	tw.tween_property(chest, "scale", Vector2(1.3, 0.75), 0.12)
	tw.tween_callback(func(): burst(rest); if not world: lid.texture = load("res://assets/ui/chest_open.png"); chest.scale = Vector2(0.85, 1.25))
	if world:
		var old := prize.get_child(0); tw.tween_property(self, "broken", 1.0, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(old, "modulate", Color.WHITE, 0.30); tw.parallel().tween_property(prize, "scale", Vector2.ONE * 1.12, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.parallel().tween_property(prize, "position:y", -35.0, 0.45)
		tw.tween_callback(chest.hide); tw.tween_callback(hero)
	else:
		tw.tween_property(chest, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var hat: bool = item.kind == "hat"; prize.visible = false; prize.position = rest; tw.tween_callback(prize.show)
		tw.tween_property(prize, "position", Vector2(0, -20), 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_method(func(k: float): prize.scale = Vector2(cos((1.0 - k) * (0.0 if hat else 6.0) * PI), 1.0) * lerpf(0.25, 1.0, k), 0.0, 1.0, 0.95)
		tw.parallel().tween_property(chest, "position:y", 520.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.35)
		if hat: for s in body.get_children(): var y: float = s.position.y; s.position.y = y - 560.0; tw.parallel().tween_property(s, "position:y", y, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.75)
		tw.tween_callback(func(): body.modulate = Color.WHITE; flash.modulate.a = 0.65; sound("power" if not hat else "land"); shake = 9.0; ring_of(Vector2(0, -20), 26))
		tw.tween_property(prize, "scale", Vector2(1.25, 0.8), 0.07); tw.tween_property(prize, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(titles)
	tw.tween_interval(0.55); tw.tween_callback(func(): rain = 2.6; sound("fanfare" if item.get("paid", false) or world else "win"); poses())
	if item.get("paid", false):                                          # a real purchase gets fireworks
		for p in [Vector2(-430, -190), Vector2(430, -210), Vector2(-380, 60), Vector2(400, 30), Vector2(0, -270)]: tw.tween_callback(func(): sound("pop", 0.7); ring_of(p, 34); ring_of(p, 18)); tw.tween_interval(0.22)
	tw.tween_callback(buttons)

func place() -> void: mid.position = box.size / 2 + Vector2(0, 6); mid.scale = Vector2.ONE * minf(1.0, box.size.y / 720.0)
func sound(n: String, pitch := 1.0) -> void: if not quick: Sfx.play(n, pitch)
func _tap(e: InputEvent) -> void: if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed and clock > 0.5: skip()
func _unhandled_key_input(e: InputEvent) -> void: if e.is_pressed() and not e.is_echo() and clock > 0.5 and not ready_now: get_viewport().set_input_as_handled(); skip()
func skip() -> void:
	if ready_now or tw == null or not tw.is_running(): return
	quick = true; Sfx.play("fanfare" if item.get("paid", false) else "win"); tw.custom_step(20.0); quick = false

func dress() -> void:
	body = Sprite2D.new(); prize.add_child(body); body.scale = Vector2.ONE * 1.45
	if item.kind == "hat": Outfits.dress(body, Outfits.clothes(), item.id)
	else: Outfits.dress(body, item.id, Outfits.hat() if item.kind == "outfit" else ""); body.modulate = Color(0.03, 0.02, 0.10)
	Outfits.fit(body)
func postcard() -> void:
	var card := Node2D.new(); prize.add_child(card); card.modulate = Color(0.20, 0.20, 0.30); prize.scale = Vector2.ONE * 0.85
	var p := PanelContainer.new(); var s := UiKit.box(Color.WHITE, UiKit.BROWN, 22, 0); s.set_content_margin_all(14); s.set_border_width_all(6); p.add_theme_stylebox_override("panel", s); p.position = Vector2(-300, -165); p.size = Vector2(600, 330); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(p)
	for n in ["far", "mid"]: var t := TextureRect.new(); t.texture = load("res://assets/world/bg_%s_%s.png" % [{"maze_malam": "pasar", "maze_candi": "hutan"}.get(item.id, item.id), n]); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if n == "far" else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.clip_contents = true; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(t)
func hero() -> void:                                                     # Bimo jumps in front of the picture
	body = Sprite2D.new(); prize.add_child(body); Outfits.dress(body, Outfits.current(), Outfits.hat()); body.frame = 10; body.scale = Vector2.ONE * 0.95; body.position = Vector2(-215, 420); Outfits.fit(body)
	var t := body.create_tween(); t.tween_property(body, "position", Vector2(-205, 20), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_property(body, "position", Vector2(-200, 78), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	sound("big_jump")
func poses() -> void:
	var t := body.create_tween().set_loops()
	for f in [0, 0, 14, 14, 14, 14]: t.tween_callback(func(): body.frame = f; Outfits.fit(body)); t.tween_interval(0.32)
func titles() -> void:
	var head := UiKit.label(Loc.t("u_" + item.kind), 40, tint.lerp(Color.WHITE, 0.45), 14); head.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); head.grow_horizontal = Control.GROW_DIRECTION_BOTH; head.offset_top = 22; box.add_child(head)
	head.pivot_offset = head.get_minimum_size() / 2; head.scale = Vector2.ONE * 3.0; head.modulate.a = 0.0; var h := head.create_tween().set_parallel(); h.tween_property(head, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); h.tween_property(head, "modulate:a", 1.0, 0.1)
	var word := Loc.t(item.id).to_upper(); var px := 62; var f := UiKit.font(); var x := -f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2      # letter by letter
	for i in word.length():
		var l := UiKit.label(word[i], px, Color("ffe27a"), 18); l.position = Vector2(x, 166); x += f.get_string_size(word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x; mid.add_child(l)
		l.pivot_offset = l.get_minimum_size() / 2; l.scale = Vector2.ZERO; var t := l.create_tween(); t.tween_interval(0.0 if quick else 0.04 * i); t.tween_property(l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func buttons() -> void:
	ready_now = true; var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 20); row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); row.grow_horizontal = Control.GROW_DIRECTION_BOTH; row.grow_vertical = Control.GROW_DIRECTION_BEGIN; row.offset_bottom = -18; box.add_child(row)
	if item.get("paid", false): var l := UiKit.label(Loc.t("u_thanks"), 22, Color.WHITE, 8); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); l.grow_horizontal = Control.GROW_DIRECTION_BOTH; l.offset_top = 78; box.add_child(l)
	var id: String = item.id; var go: Callable; var word := "wear"
	match item.kind:
		"world": word = "play"; go = func(): queue.clear(); close(); Game.play(id, Worlds.next_level(id))
		"maze": word = "m_go"; go = func(): queue.clear(); close(); Game.play_maze(id.trim_prefix("maze_"))
		"hat": go = func(): Save.put_hat(id); Sfx.play("power"); next()
		"premium": go = func(): Save.wear_skin(id); Sfx.play("power"); next()
		"outfit": go = func(): Save.wear(id); Sfx.play("power"); next()
	var worn: bool = item.kind == "hat" and Outfits.hat() == id or item.kind == "outfit" and Outfits.current() == id
	var b: Button = UiKit.button(Loc.t("u_great"), "yellow", next, 30, 260) if worn else UiKit.button(Loc.t(word), "green", go, 30, 240); row.add_child(b)
	if not worn: row.add_child(UiKit.button(Loc.t("u_later"), "teal", next, 24, 170))
	b.grab_focus.call_deferred()
func close() -> void:
	if now == self: now = null
	Sfx.duck(false); queue_free()
	for f in ["build", "refresh"]: if is_instance_valid(Game.page) and Game.page.has_method(f): Game.page.call(f)
func _exit_tree() -> void: if now == self: now = null; Sfx.duck(false)

func pay(to: Vector2) -> void:
	var c := Sprite2D.new(); c.texture = coin; c.scale = Vector2.ONE * 0.42; mid.add_child(c); var a := Vector2(219, 46) - mid.position; c.position = a; var up := Vector2(randf_range(-120, 60), randf_range(-150, -40))
	var t := c.create_tween(); t.tween_method(func(k: float): c.position = a.lerp(to, k) + up * sin(k * PI); c.scale.x = 0.42 * cos(k * 9.0), 0.0, 1.0, 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(func(): sound("coin", 1.0 + randf() * 0.2); c.queue_free())
func burst(at: Vector2) -> void:
	sound("burst"); flash.modulate.a = 0.68; shake = 26.0; power = 1.0; ring_of(at, 40)
	for i in 70: spark(at, Vector2.from_angle(randf_range(-PI, 0)) * randf_range(180, 820), randf_range(0.9, 1.7), paint(i), randf_range(9, 16), 0)
	for i in 14: spark(at, Vector2(randf_range(-420, 420), randf_range(-780, -320)), 1.7, Color.WHITE, 40, 2)
func paint(i: int) -> Color: return [tint, Color("ffd83d"), Color("ff5a48"), Color("4fc3f7"), Color("7ed957"), tint.lightened(0.4)][i % 6]
func puff(at: Vector2, n: int) -> void: for i in n: spark(at + Vector2(randf_range(-90, 90), 0), Vector2(randf_range(-260, 260), randf_range(-90, -10)), 0.5, Color(1, 1, 1, 0.5), randf_range(12, 22), 3)
func ring_of(at: Vector2, n: int) -> void: for i in n: spark(at, Vector2.from_angle(TAU * i / n) * randf_range(300, 420), 0.8, paint(i), 13, 1)
func spark(at: Vector2, v: Vector2, life: float, c: Color, size: float, kind: int) -> void: if sparks.size() < 320: sparks.append([at, v, life, life, c, size, kind, randf() * TAU])

func _process(delta: float) -> void:
	if not is_instance_valid(mid): return
	clock += delta; shake = move_toward(shake, 0.0, delta * 46.0); flash.modulate.a = move_toward(flash.modulate.a, 0.0, delta * 3.0)
	place(); mid.position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	if rain > 0.0: rain -= delta; for i in 2: spark(Vector2(randf_range(-760, 760), -400), Vector2(randf_range(-40, 40), randf_range(120, 260)), 3.0, paint(randi() % 6), randf_range(9, 15), 0)
	for s in sparks: s[2] -= delta; s[0] += s[1] * delta; s[7] += delta * 7.0; s[1] = Vector2(s[1].x * (1.0 - delta * 1.2), s[1].y * (1.0 - delta * (2.2 if s[6] == 1 else 0.6)) + ([520.0, 90.0, 980.0, 0.0][s[6]]) * delta)
	sparks = sparks.filter(func(s): return s[2] > 0.0)
	rays.queue_redraw(); bits.queue_redraw()
	if item.kind == "world" and mid.get_child_count() > 2 and broken < 1.0: mid.get_child(2).queue_redraw()
func _draw_rays() -> void:
	if power <= 0.0: return
	var beat := 1.0 + sin(clock * 3.0) * 0.05
	for ring in 2:
		var n := 14 if ring == 0 else 9; var long := (760.0 if ring == 0 else 520.0) * beat
		for i in n:
			var a := TAU * i / n + clock * (0.22 if ring == 0 else -0.34); var w := TAU / n * 0.27; var c := Color(tint.lightened(0.25 if ring == 0 else 0.6), 0.34 * power); var o := Color(c, 0.0)
			rays.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - w) * long, Vector2.from_angle(a + w) * long]), PackedColorArray([c, o, o]))
	for i in 5: rays.draw_circle(Vector2.ZERO, (70.0 + i * 46.0) * beat, Color(tint.lightened(0.5), 0.10 * power))
func _draw_bits() -> void:
	for s in sparks:
		var c := Color(s[4], s[4].a * minf(1.0, s[2] / s[3] * 2.5)); bits.draw_set_transform(s[0], s[7] if s[6] != 3 else 0.0, Vector2(1, cos(s[7] * 1.3)) if s[6] == 0 else Vector2.ONE); var z: float = s[5]
		match s[6]:
			0: bits.draw_rect(Rect2(-z / 2, -z / 3, z, z * 0.66), c)
			1: bits.draw_colored_polygon(PackedVector2Array([Vector2(0, -z), Vector2(z * 0.32, -z * 0.32), Vector2(z, 0), Vector2(z * 0.32, z * 0.32), Vector2(0, z), Vector2(-z * 0.32, z * 0.32), Vector2(-z, 0), Vector2(-z * 0.32, -z * 0.32)]), c)
			2: bits.draw_texture_rect(coin, Rect2(-z / 2, -z / 2, z, z), false, c)
			3: bits.draw_circle(Vector2.ZERO, z * (1.4 - 0.6 * s[2] / s[3]), c)
	bits.draw_set_transform(Vector2.ZERO)
func _draw_lock(c: Node2D) -> void:                                       # two chains, a golden lock; `broken` 0..1 throws the parts away
	var a := 1.0 - smoothstep(0.55, 1.0, broken); var k := broken
	for side in [-1.0, 1.0]:
		for i in 17:
			var t := (i - 8) / 8.0; var out := Vector2(t * 330.0, t * 185.0 * side); var p := out * (1.0 + k * 0.9) + Vector2(0, k * k * 420.0); c.draw_set_transform(p, atan2(185.0 * side, 330.0) + k * 5.0 * t, Vector2(1.0, 0.62 if i % 2 == 0 else 0.30))
			c.draw_arc(Vector2.ZERO, 21, 0, TAU, 18, Color("3b3f4d", a), 15); c.draw_arc(Vector2.ZERO, 21, 0, TAU, 18, Color("aeb6c6", a), 8)
	c.draw_set_transform(Vector2(k * 60.0, -k * 330.0 + k * k * 160.0), k * 2.4); c.draw_arc(Vector2(0, -38), 56, PI, TAU, 24, Color(UiKit.BROWN, a), 36); c.draw_arc(Vector2(0, -38), 56, PI, TAU, 24, Color("d9dfea", a), 23)
	for x in [-56.0, 56.0]: c.draw_line(Vector2(x, -38), Vector2(x, 0), Color(UiKit.BROWN, a), 36); c.draw_line(Vector2(x, -38), Vector2(x, 0), Color("d9dfea", a), 23)
	for side in [-1.0, 1.0]:
		c.draw_set_transform(Vector2(side * k * 420.0, k * k * 480.0 - k * 130.0), side * k * 3.0)
		var crack := [Vector2(0, -24), Vector2(12, 14), Vector2(-12, 50), Vector2(8, 88), Vector2(0, 128)]; var p := PackedVector2Array([Vector2(side * 84, -24), Vector2(side * 100, -8), Vector2(side * 100, 112), Vector2(side * 84, 128)]); crack.reverse(); for q in crack: p.append(q)
		c.draw_colored_polygon(p, Color("ffc531", a)); c.draw_colored_polygon(PackedVector2Array([Vector2(side * 100, 84), Vector2(side * 100, 112), Vector2(side * 84, 128), Vector2(0, 128), Vector2(4, 100)]), Color("d08a12", a)); c.draw_line(Vector2(side * 14, -10), Vector2(side * 80, -10), Color("fff0b0", a), 9)
		var edge := PackedVector2Array([Vector2(0, -24), p[0], p[1], p[2], p[3], Vector2(0, 128)]); c.draw_polyline(edge, Color(UiKit.BROWN, a), 9)
	c.draw_set_transform(Vector2.ZERO)
	if k <= 0.0: c.draw_circle(Vector2(0, 42), 20, UiKit.BROWN); c.draw_colored_polygon(PackedVector2Array([Vector2(-9, 48), Vector2(9, 48), Vector2(15, 92), Vector2(-15, 92)]), UiKit.BROWN)
