extends Node2D
## The lost temple, cut open: rock with mossy bricks, rooms in lamp light, grassy floors, ladders. Drawn once.
var map: MazeMap
var info: Dictionary
var pics := {}
const ROOMS := [Color("3c5a66"), Color("4a6468"), Color("5f6a58"), Color("73684a"), Color("806844"), Color("8c7048")]      # the deeper, the cooler
func tex(n: String) -> Texture2D:
	if not pics.has(n): pics[n] = load("res://assets/%s.png" % n)
	return pics[n]
func brick(r: Rect2, c: Color) -> void:                                   # the mossy wall, always in the same place: no seams
	var g := tex("world/ground_hutan"); var y := r.position.y
	while y < r.end.y - 0.1:
		var v := fposmod(y, 384.0); var h := minf(384.0 - v, r.end.y - y); var up := int(floorf(y / 384.0)) % 2 != 0; var x := r.position.x
		while x < r.end.x - 0.1:
			var u := fposmod(x + 700.0 * floorf(y / 384.0), 2008.0); var w := minf(2008.0 - u, r.end.x - x)
			draw_texture_rect_region(g, Rect2(x, y, w, h), Rect2(u, 64 + ((384.0 - v - h) if up else v), w, h), c); x += w
		y += h
func fade(r: Rect2, a: Color, b: Color, down := true) -> void:
	var p := r.position; var q := r.end; draw_polygon(PackedVector2Array([p, Vector2(q.x, p.y), q, Vector2(p.x, q.y)]), PackedColorArray([a, a, b, b] if down else [a, b, b, a]))
func _draw() -> void:
	var g := tex("world/ground_hutan"); draw_texture_rect(tex("world/bg_hutan_far"), Rect2(-900, -1100, 4900, 1500), false)
	for q in [["banana", 420, 230], ["bush", 700, 90], ["ruinpillar", 980, 170], ["fern", 1130, 100], ["arch", 1500, 200], ["banana", 1950, 210], ["hibiscus", 2200, 100], ["guardian", 2560, 170], ["fern", 2790, 110], ["banana", -260, 220], ["bush", 3300, 120]]:
		var t := tex("world/" + q[0]); var w: float = q[2] * t.get_width() / t.get_height(); draw_texture_rect(t, Rect2(q[1], 172 - q[2], w, q[2]), false)
	brick(Rect2(-900, 140, 4900, 2300), Color(0.80, 0.86, 0.84))
	for q in [["guardian", 150, 1520, 270], ["crystals", 420, 1330, 90], ["jar", 480, 1660, 80], ["crystals", 2700, 1290, 120], ["ruinpillar", 2850, 1610, 230], ["crystals", 2420, 1640, 90]]:      # old things lie in the rock
		var t := tex("world/" + q[0]); var w: float = q[3] * t.get_width() / t.get_height(); draw_texture_rect(t, Rect2(q[1], q[2] - q[3], w, q[3]), false, Color(0.55, 0.62, 0.60, 0.75))
	for i in info.rows.size():
		var y: float = MazeMap.BASE - i * MazeMap.ROW; var row: Array = info.rows[i]; var up: float = y - MazeMap.ROW + (32.0 if i < info.rows.size() - 1 else 0.0); var c: Color = ROOMS[i]
		var cuts: Array = info.walls.filter(func(w): return w[0] == i).map(func(w): return float(w[1])); cuts.sort(); var x := float(row[0][0])
		for e in cuts + [float(row[-1][1])]:
			var r := Rect2(x, up, e - x, y - up + 8.0); draw_rect(r, c); brick(r, Color(0.9, 0.95, 0.9, 0.34))
			fade(Rect2(r.position, Vector2(r.size.x, 70)), Color(0.03, 0.05, 0.06, 0.62), Color(0.03, 0.05, 0.06, 0.0)); fade(Rect2(x, up, 46, r.size.y), Color(0.03, 0.05, 0.06, 0.5), Color(0.03, 0.05, 0.06, 0.0), false); fade(Rect2(e - 46, up, 46, r.size.y), Color(0.03, 0.05, 0.06, 0.0), Color(0.03, 0.05, 0.06, 0.5), false)
			draw_rect(r, Color("10201c"), false, 7.0); x = e + 48.0
	for s in map.segs:                                                     # floors: grass on stone
		var h := 32.0; var u := fposmod(s.a * 0.7, 700.0); var w: float = s.b - s.a
		brick(Rect2(s.a, s.y, w, h), Color(1.05, 1.1, 1.05)); draw_line(Vector2(s.a, s.y + h), Vector2(s.b, s.y + h), Color("10201c"), 7.0)
		draw_texture_rect_region(g, Rect2(s.a, s.y - 17, w, 34), Rect2(u, 0, minf(w * 2.35, 2008.0 - u), 80))
	var u2 := 0.0
	while u2 < 4900.0: draw_texture_rect_region(g, Rect2(-900 + u2, 132, 2008, 80), Rect2(0, 0, 2008, 80)); u2 += 2008.0
	for l in map.ladders: draw_rect(Rect2(l.x - 36, l.high - 2, 72, 40), Color("14211d")); ladder(l)       # an opening in the floor
func ladder(l: Dictionary) -> void:
	var t := tex("maze/ladder_" + l.kind); var k := 62.0 / t.get_width(); var top: float = l.high - 30.0; var h: float = l.low + 2.0 - top
	draw_texture_rect_region(t, Rect2(l.x - 31, top, 62, h), Rect2(0, 20, t.get_width(), minf(h / k, t.get_height() - 40.0)))
