class_name RideShape
## Collects many small coloured quads and draws them as ONE shape (each single polygon would be a draw call of its own).
var points := PackedVector2Array()
var colors := PackedColorArray()
var index := PackedInt32Array()
func quad(a: Vector2, b: Vector2, h1: float, h2: float, c: Color, d: Color) -> void:      # between two points of a curve, from h1 to h2 below it
	var n := points.size()
	points.append_array([a + Vector2(0, h1), b + Vector2(0, h1), b + Vector2(0, h2), a + Vector2(0, h2)]); colors.append_array([c, c, d, d])
	index.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
func draw(on: CanvasItem) -> void:
	if not points.is_empty(): RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), index, points, colors)
