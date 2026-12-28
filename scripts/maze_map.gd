class_name MazeMap
## Floors and ladders of a maze: where one stands, the way over the ladders, and what can be seen.
const T := 64.0
const LOW := 288.0                   # the first floor of every building is made to lie at this height, so bridges fit
const BASE := 1600.0                 # y of the street
var segs: Array = []                 # {a, b, y}
var ladders: Array = []              # {x, low, high, kind}
var crates: Array = []               # Rect2
var walls: Array = []                # Rect2: they stop feet, light and paper balls
var boxes: Array = []                # crates and walls
const ROW := 240.0                   # a maze of rows: floor to floor
var rows := false
var houses: Array = []               # {name, at, scale}
var star := AStar2D.new()
var on := {}                         # segment -> points of the ways on it
func at(p: Array) -> Vector2:
	if rows: return Vector2(p[0], BASE - p[1] * ROW)
	var ys: Array = []
	for s in segs: if p[0] >= s.a and p[0] <= s.b and not s.y in ys: ys.append(s.y)
	ys.sort(); return Vector2(p[0], ys[clampi(ys.size() - 1 - int(p[1]), 0, ys.size() - 1)])
func _init(info: Dictionary) -> void:
	rows = info.has("rows")
	if rows:
		for i in info.rows.size():
			var y: float = BASE - i * ROW; var row: Array = info.rows[i]
			for s in row: segs.append({"a": float(s[0]), "b": float(s[1]), "y": y})
			walls.append(Rect2(-900, y - ROW, 900 + row[0][0], ROW)); walls.append(Rect2(row[-1][1], y - ROW, 4000 - row[-1][1], ROW))
		for w in info.walls: walls.append(Rect2(w[1], BASE - (w[0] + 1) * ROW, 48, ROW))
	else: segs.append({"a": 0.0, "b": float(info.wide), "y": BASE})
	for b in info.buildings:
		var h: Dictionary = MazeData.HOUSE[b[0]]; var first: Array = h.floors[1 if b[0] == "tea" else 0]; var k := Vector2(MazeData.SCALE, LOW / (h.base - first[2])); houses.append({"name": b[0], "at": Vector2(b[1], BASE - h.base * k.y), "scale": k})
		for f in h.floors:
			var y: float = roundf((h.base - f[2]) * k.y); if absf(y - 590.0) < 12.0: y = 590.0
			segs.append({"a": b[1] + f[0] * k.x, "b": b[1] + f[1] * k.x, "y": BASE - y})
	for b in info.bridges:                                             # a bridge and the floors it joins become one floor
		var s := {"a": float(b[0]), "b": float(b[1]), "y": BASE - b[2]}
		for q in segs.duplicate():
			if absf(q.y - s.y) < 1.0 and q.a < s.b and q.b > s.a: s.a = minf(s.a, q.a); s.b = maxf(s.b, q.b); segs.erase(q)
		segs.append(s)
	for i in segs.size(): on[i] = []
	for l in info.ladders:
		var p := at(l); var low := ground(p + Vector2(0, 30)).y; var i := ladders.size() * 2; ladders.append({"x": p.x, "low": low, "high": p.y, "kind": l[2]})
		star.add_point(i, Vector2(p.x, low)); star.add_point(i + 1, p); star.connect_points(i, i + 1)
		for j in 2:
			var s := seg_at(star.get_point_position(i + j))
			for k in on[s]: star.connect_points(i + j, k)
			on[s].append(i + j)
	for c in info.crates: var p := at(c); crates.append(Rect2(p.x - T / 2, p.y - T, T, T))
	boxes = crates + walls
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
func clear(a: Vector2, b: Vector2) -> bool: var d := a.distance_to(b); return d < 1.0 or ray(a, (b - a) / d, d, segs, boxes) >= d
