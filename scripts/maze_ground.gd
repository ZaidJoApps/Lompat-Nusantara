extends Node2D
## Drawing of the maze that never changes. row -1 = the floor; else the market platforms of this row, seen from above
## with a front side. The node stands at the lower edge of its row, so people in front and behind are sorted right.
const RISE := 24.0
var grid: MazeGrid
var row := -1
func _draw() -> void:
	var t := MazeGrid.T
	if row < 0:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; draw_texture_rect(preload("res://assets/maze/floor.png"), Rect2(Vector2.ZERO, Vector2(grid.size) * t), true)
		for w in grid.walls: if not grid.solid(w + Vector2i.DOWN): draw_rect(Rect2(w.x * t, (w.y + 1) * t, t, 16), Color(0, 0, 0.05, 0.28))
		return
	var x := 0
	while x < grid.size.x:
		if not grid.solid(Vector2i(x, row)): x += 1; continue
		var edge := func(q: int) -> bool: return row == 0 or row == grid.size.y - 1 or q == 0 or q == grid.size.x - 1
		var from := x; var out: bool = edge.call(x)
		while x < grid.size.x and grid.solid(Vector2i(x, row)) and edge.call(x) == out: x += 1
		var r := Rect2(from * t, -t - RISE, (x - from) * t, t); var top := Color("8c4a36") if out else Color("b98149"); var ink := Color("3a2014")
		draw_rect(r, top)
		for i in 4: draw_rect(Rect2(r.position.x, r.position.y + i * t / 4, r.size.x, 2), top.darkened(0.28)); draw_rect(Rect2(r.position.x, r.position.y + i * t / 4 + 2, r.size.x, 2), top.lightened(0.12))
		for i in int(r.size.x / 48): draw_rect(Rect2(r.position.x + i * 48 + (24 if i % 2 else 0), r.position.y + (i * 7 % 4) * t / 4, 2, t / 4), top.darkened(0.28))
		if row < grid.size.y - 1 and not grid.solid(Vector2i(from, row + 1)) or row == grid.size.y - 1 or range(from, x).any(func(q): return not grid.solid(Vector2i(q, row + 1))):
			for q in range(from, x):
				if row < grid.size.y - 1 and grid.solid(Vector2i(q, row + 1)): continue
				var f := Rect2(q * t, -RISE, t, RISE); draw_rect(f, top.darkened(0.42)); draw_rect(Rect2(f.position, Vector2(t, 3)), ink)
				for i in 4: draw_rect(Rect2(f.position.x + i * 24, f.position.y, 2, RISE), top.darkened(0.6))
				draw_rect(Rect2(f.position.x, -3, t, 3), ink)
		for q in range(from, x):                                       # dark rim where the platform ends
			if not grid.solid(Vector2i(q, row - 1)) and row > 0: draw_rect(Rect2(q * t, r.position.y, t, 4), ink)
			if q > 0 and not grid.solid(Vector2i(q - 1, row)): draw_rect(Rect2(q * t, r.position.y, 4, t + RISE), ink)
			if q < grid.size.x - 1 and not grid.solid(Vector2i(q + 1, row)): draw_rect(Rect2((q + 1) * t - 4, r.position.y, 4, t + RISE), ink)
