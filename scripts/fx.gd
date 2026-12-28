extends Node2D
## Every small effect of a level in one node and one drawing pass (dust, coin sparkles, stars, floating words).
const FONT_SIZE := 26
var bits: Array = []           # [pos, vel, life, full life, colour, size, kind]
var words: Array = []          # [pos, life, text]
var rings: Array = []          # [pos, life]
var font: Font

func _ready() -> void:
	z_index = 20
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	font = UiKit.font()

func add(at: Vector2, v: Vector2, life: float, c: Color, size: float, kind := 0) -> void:
	if bits.size() < 160: bits.append([at, v, life, life, c, size, kind])
func dust(at: Vector2, n: int) -> void:
	for i in n: add(at + Vector2(randf_range(-16, 16), -4), Vector2(randf_range(-90, 90), randf_range(-70, -15)), randf_range(0.25, 0.45), Color(1, 0.95, 0.82, 0.75), randf_range(5, 9))
func burst(at: Vector2, c: Color, n: int) -> void:
	for i in n: add(at, Vector2.from_angle(TAU * i / n + randf() * 0.4) * randf_range(120, 290), randf_range(0.3, 0.55), c, randf_range(5, 9), 1)
func star(at: Vector2) -> void: add(at, Vector2(randf_range(-30, 30), -60), 0.7, Color("ffd83d"), 11, 1)
func flame(at: Vector2) -> void: add(at + Vector2(randf_range(-6, 6), randf_range(-10, 10)), Vector2(0, -90), 0.4, Color("ff7a1f") if randf() < 0.6 else Color("ffd23d"), randf_range(7, 13))
func leaf(at: Vector2) -> void: add(at + Vector2(randf_range(-14, 14), 0), Vector2(randf_range(-40, 40), 50), 0.5, Color("7ed957"), randf_range(5, 9), 1)
func text(at: Vector2, s: String) -> void: words.append([at, 1.0, s])
func ring(at: Vector2) -> void: rings.append([at, 0.6])

func _process(delta: float) -> void:
	if bits.is_empty() and words.is_empty() and rings.is_empty(): return
	for b in bits: b[0] += b[1] * delta; b[2] -= delta; b[1] *= 1.0 - 2.2 * delta
	bits = bits.filter(func(b): return b[2] > 0.0)
	for w in words: w[0].y -= 55.0 * delta; w[1] -= delta
	words = words.filter(func(w): return w[1] > 0.0)
	for r in rings: r[1] -= delta
	rings = rings.filter(func(r): return r[1] > 0.0)
	queue_redraw()

func _draw() -> void:
	for r in rings:
		var k: float = 1.0 - r[1] / 0.6
		for i in 3: draw_arc(r[0], 280.0 * k * (1.0 - i * 0.2), 0, TAU, 40, Color([Color("ffd83d"), Color("fff3c0"), Color("7ed957")][i], 1.0 - k), 9.0 - i * 2)
	for b in bits:
		var k: float = b[2] / b[3]
		var c := Color(b[4], b[4].a * minf(1.0, k * 2.0))
		if b[6] == 0: draw_circle(b[0], b[5] * (0.5 + 0.5 * k), c)
		else:
			var s: float = b[5] * (0.4 + 0.6 * k)
			draw_set_transform(b[0])                                    # far from 0 the small numbers of a star would get lost
			draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s * 0.35, -s * 0.35), Vector2(s, 0), Vector2(s * 0.35, s * 0.35), Vector2(0, s), Vector2(-s * 0.35, s * 0.35), Vector2(-s, 0), Vector2(-s * 0.35, -s * 0.35)]), c)
			draw_set_transform(Vector2.ZERO)
	for w in words:
		var x: float = font.get_string_size(w[2], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var at: Vector2 = w[0] - Vector2(x / 2, 0)
		draw_string_outline(font, at, w[2], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, 9, Color(0.24, 0.12, 0.05, minf(1, w[1] * 2)))
		draw_string(font, at, w[2], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color(1, 0.93, 0.55, minf(1, w[1] * 2)))
