extends Node2D
## The painted market that never moves: a row of shops behind every floor, plank floors on posts, tiled roofs, ladders.
## part 0 = shops far behind, 1 = posts, floors and ladders.
var map: MazeMap
var part := 0
const WOOD := Color("7a4a26")
const INK := Color("35200f")
const FLOORS := ["", "p_wood", "p_shelf", "p_bamboo"]
const LINE := {"p_wood": 9.0, "p_shelf": 8.0, "p_bamboo": 22.0}
var pics := {}                      # keeps the pictures alive: a drawing alone does not
func tex(n: String) -> Texture2D:
	if not pics.has(n): pics[n] = load("res://assets/world/%s.png" % n)
	return pics[n]
func _draw() -> void:
	if part == 0:
		for i in map.segs.size(): var s: Dictionary = map.segs[i]; if s.floor < 4: shops(s.a - 20.0, s.b + 20.0, s.y + 8.0, i, s.floor)
		return
	var top: int = map.segs[-1].floor
	for i in map.segs.size():
		var s: Dictionary = map.segs[i]; if s.floor == 0: continue
		var n := maxi(2, roundi((s.b - s.a) / 330.0) + 1)                # posts down to the next floor below
		for j in n: var x: float = lerpf(s.a + 14.0, s.b - 14.0, float(j) / (n - 1)); var y := s.y as float; post(x, y, map.segs[map.seg_at(Vector2(x, y + 30.0))].y)
		shade(s.a, s.b, s.y + 14.0)
	for s in map.segs:
		if s.floor == 0:
			var t := tex("ground_pasar"); texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; draw_texture_rect_region(t, Rect2(s.a - 400, s.y - 20, s.b - s.a + 800, t.get_height()), Rect2(0, 0, s.b - s.a + 800, t.get_height()))
		elif s.floor == top: tiles(s.a, s.b, s.y)
		else:
			var name: String = FLOORS[s.floor]; var t := tex(name); var n := roundi((s.b - s.a) / 224.0); var w: float = (s.b - s.a) / n; var k := w / t.get_width()
			for j in n: draw_texture_rect(t, Rect2(s.a + j * w, s.y - LINE[name] * k, w + 1.0, t.get_height() * k), false)
	for l in map.ladders: ladder(l)
func quad(t: Texture2D, d: Rect2, u: Rect2, a: float, b: float, c: Color) -> void:
	var z := Vector2(t.get_size()); draw_polygon(PackedVector2Array([d.position, Vector2(d.end.x, d.position.y), d.end, Vector2(d.position.x, d.end.y)]), PackedColorArray([Color(c, a), Color(c, b), Color(c, b), Color(c, a)]), PackedVector2Array([u.position / z, Vector2(u.end.x, u.position.y) / z, u.end / z, Vector2(u.position.x, u.end.y) / z]), t)
func shops(a: float, b: float, y: float, i: int, f: int) -> void:
	var house := i % 3 == 2; var t := tex("bg_kampung_mid" if house else "bg_pasar_mid"); var base := 440.0 if house else 372.0; var k := (0.63 if house else 0.76); var w := t.get_width() * k; var c := Color(0.50, 0.50, 0.68)
	var x := a; var u := (i * 397) % t.get_width() * k; var fade := 0.0 if f == 0 else 90.0; var cuts := [a + fade, b - fade]
	while x < b - 0.5:
		var odd := posmod(int(u / w), 2) == 1; var in_tile := fmod(u, w); var e := minf(b, x + w - in_tile)
		for q in cuts: if q > x + 0.5 and q < e: e = q
		var u0 := in_tile / k; var u1 := (in_tile + e - x) / k; if odd: u0 = t.get_width() - u0; u1 = t.get_width() - u1
		var al := func(p: float) -> float: return 1.0 if fade == 0.0 else clampf(minf(p - a, b - p) / fade, 0.0, 1.0)
		quad(t, Rect2(x, y - base * k, e - x, base * k), Rect2(u0, 0, u1 - u0, base), al.call(x), al.call(e), c); u += e - x; x = e
func post(x: float, a: float, b: float) -> void: draw_rect(Rect2(x - 9, a, 18, b - a), INK); draw_rect(Rect2(x - 6, a, 12, b - a), WOOD); draw_rect(Rect2(x - 6, a, 4, b - a), WOOD.lightened(0.18)); draw_rect(Rect2(x - 14, b - 10, 28, 10), INK)
func shade(a: float, b: float, y: float) -> void: draw_polygon(PackedVector2Array([Vector2(a, y), Vector2(b, y), Vector2(b, y + 70), Vector2(a, y + 70)]), PackedColorArray([Color(0.05, 0.03, 0.12, 0.6), Color(0.05, 0.03, 0.12, 0.6), Color(0.05, 0.03, 0.12, 0), Color(0.05, 0.03, 0.12, 0)]))
func tiles(a: float, b: float, y: float) -> void:                       # a clay roof with an overhang
	var c := Color("c2532f"); draw_rect(Rect2(a - 14, y - 2, b - a + 28, 62), INK)
	for row in 3:
		var w := 32.0; var x := a - 12 - (w / 2 if row == 1 else 0.0)
		while x < b + 12:
			var l := maxf(x, a - 12); var r := minf(x + w - 3, b + 12); if r > l + 2: draw_rect(Rect2(l, y + 8 + row * 16, r - l, 12), c.darkened(row * 0.08)); draw_rect(Rect2(l, y + 8 + row * 16, r - l, 4), c.lightened(0.16)); draw_circle(Vector2((l + r) / 2, y + 20 + row * 16), (r - l) / 2, c.darkened(row * 0.08))
			x += w
	draw_rect(Rect2(a - 18, y - 4, b - a + 36, 13), INK); draw_rect(Rect2(a - 15, y - 1, b - a + 30, 7), Color("e07a4a"))
func ladder(l: Dictionary) -> void:
	var c := Color("d9a441"); var y: float = l.low - 14.0
	while y > l.high + 2.0: draw_rect(Rect2(l.x - 24, y - 5, 48, 11), INK); draw_rect(Rect2(l.x - 22, y - 3, 44, 7), c.darkened(0.12)); y -= 26.0
	for s in [-1, 1]:
		draw_rect(Rect2(l.x + s * 24 - 7, l.high - 34, 14, l.low - l.high + 34), INK); draw_rect(Rect2(l.x + s * 24 - 5, l.high - 32, 10, l.low - l.high + 30), c); draw_rect(Rect2(l.x + s * 24 - 5, l.high - 32, 3, l.low - l.high + 30), c.lightened(0.35))
		y = l.low - 40.0
		while y > l.high - 20.0: draw_rect(Rect2(l.x + s * 24 - 7, y, 14, 4), c.darkened(0.45)); y -= 58.0
