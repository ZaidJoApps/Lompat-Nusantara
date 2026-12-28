class_name MazeGrid
## Tiles of a maze: walls, ways between tiles, and what can be seen from where.
const T := 96.0
var size: Vector2i
var walls := {}
var star := AStarGrid2D.new()
func _init(info: Dictionary) -> void:
	size = info.size; star.region = Rect2i(Vector2i.ZERO, size); star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER; star.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN; star.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN; star.update()
	for x in size.x: for y in size.y: if x == 0 or y == 0 or x == size.x - 1 or y == size.y - 1: wall(Vector2i(x, y))
	for b in info.blocks: for x in b[2]: for y in b[3]: wall(Vector2i(b[0] + x, b[1] + y))
func wall(t: Vector2i) -> void: walls[t] = true; star.set_point_solid(t)
func solid(t: Vector2i) -> bool: return walls.has(t) or t.x < 0 or t.y < 0 or t.x >= size.x or t.y >= size.y
static func tile(p: Vector2) -> Vector2i: return Vector2i((p / T).floor())
static func mid(t: Vector2i) -> Vector2: return (Vector2(t) + Vector2(0.5, 0.5)) * T
func way(a: Vector2i, b: Vector2i) -> Array: return [] if solid(a) or solid(b) else star.get_id_path(a, b)
func free_beside(t: Vector2i, near: Vector2) -> Vector2i:                 # the floor tile beside a wall tile
	var best := Vector2i(-1, -1); var d := INF
	for n in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if not solid(t + n) and mid(t + n).distance_to(near) < d: d = mid(t + n).distance_to(near); best = t + n
	return best
## How far one can look from p in this direction (tile by tile, no physics).
func ray(p: Vector2, dir: Vector2, far: float) -> float:
	var t := tile(p); var step := Vector2i(signi(int(signf(dir.x))), signi(int(signf(dir.y)))); var dx := INF if absf(dir.x) < 0.0001 else T / absf(dir.x); var dy := INF if absf(dir.y) < 0.0001 else T / absf(dir.y)
	var nx := INF if dx == INF else (((t.x + 1) * T - p.x) if step.x > 0 else (p.x - t.x * T)) / absf(dir.x); var ny := INF if dy == INF else (((t.y + 1) * T - p.y) if step.y > 0 else (p.y - t.y * T)) / absf(dir.y)
	while true:
		var d := minf(nx, ny)
		if d >= far: return far
		if nx < ny: t.x += step.x; nx += dx
		else: t.y += step.y; ny += dy
		if solid(t): return d
	return far
func clear(a: Vector2, b: Vector2) -> bool: var d := a.distance_to(b); return d < 1.0 or ray(a, (b - a) / d, d) >= d
## Pushes a round body out of the walls; at a corner it slides around.
func push_out(p: Vector2, r: float) -> Vector2:
	var t := tile(p)
	for y in range(-1, 2):
		for x in range(-1, 2):
			var q := t + Vector2i(x, y); if not solid(q): continue
			var near := p.clamp(Vector2(q) * T, Vector2(q + Vector2i.ONE) * T); var d := p.distance_to(near)
			if d < r and d > 0.001: p = near + (p - near) / d * r
	return p
