class_name MazeMap
## Floors and ladders of a maze: where one stands, the way over the ladders, and what can be seen.
const T := 64.0
const UP := 288.0                    # from floor to floor
const BASE := 1600.0                 # y of the street
var segs: Array = []                 # {a, b, y, floor}
var ladders: Array = []              # {x, low, high}
var crates: Array = []               # Rect2
var star := AStar2D.new()
var on := {}                         # segment -> points of the ways on it
static func at(p: Array) -> Vector2: return Vector2(p[0] * T, BASE - p[1] * UP - (p[2] * T if p.size() > 2 else 0.0))
func _init(info: Dictionary) -> void:
	for f in info.floors.size():
		for s in info.floors[f]: on[segs.size()] = []; segs.append({"a": s[0] * T, "b": s[1] * T, "y": BASE - f * UP, "floor": f})
	for l in info.ladders:
		var p := at(l); var i := ladders.size() * 2; ladders.append({"x": p.x, "low": p.y, "high": p.y - UP})
		star.add_point(i, p); star.add_point(i + 1, p - Vector2(0, UP)); star.connect_points(i, i + 1)
		for j in 2:
			var s := seg_at(star.get_point_position(i + j))
			for k in on[s]: star.connect_points(i + j, k)
			on[s].append(i + j)
	for c in info.crates: var p := at(c); crates.append(Rect2(p.x - T / 2, p.y - T, T, T))
func seg_at(p: Vector2) -> int:                                         # the floor under this point
	var best := 0; var y := INF
	for i in segs.size(): var s: Dictionary = segs[i]; if s.y >= p.y - 14.0 and s.y < y and p.x > s.a - 26.0 and p.x < s.b + 26.0: y = s.y; best = i
	return best
func ground(p: Vector2) -> Vector2: var s: Dictionary = segs[seg_at(p)]; return Vector2(clampf(p.x, s.a + 24.0, s.b - 24.0), s.y)
## Points to walk to; `ladder` = the ladder he hangs on now, or -1.
func way(from: Vector2, to: Vector2, ladder := -1) -> Array:
	to = ground(to); var g := seg_at(to); var s := seg_at(from); star.add_point(9000, from); star.add_point(9001, to)
	for k in ([ladder * 2, ladder * 2 + 1] if ladder >= 0 else on[s]): star.connect_points(9000, k)
	for k in on[g]: star.connect_points(9001, k)
	if ladder < 0 and s == g: star.connect_points(9000, 9001)
	var r := Array(star.get_point_path(9000, 9001)); star.remove_point(9000); star.remove_point(9001); r.pop_front(); return r
func ray(p: Vector2, d: Vector2, far: float, floors: Array, boxes: Array) -> float:
	if d.y != 0.0:
		for s in floors: var t: float = (s.y - p.y) / d.y; if t > 0.0 and t < far and p.x + d.x * t > s.a and p.x + d.x * t < s.b: far = t
	for b in boxes:
		if d.x == 0.0: continue
		var t: float = ((b.position.x if d.x > 0.0 else b.end.x) - p.x) / d.x; var y := p.y + d.y * t
		if t > 0.0 and t < far and y > b.position.y and y < b.end.y: far = t
	return far
func clear(a: Vector2, b: Vector2) -> bool: var d := a.distance_to(b); return d < 1.0 or ray(a, (b - a) / d, d, segs, crates) >= d
