extends CanvasLayer
## Night behind the market: the far town as painted, mirrored at the joins, and a big moon.
var view: Control
var cam := Vector2.ZERO
var far: Texture2D = preload("res://assets/maze/town.png")
func _ready() -> void: layer = -10; view = Control.new(); view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); view.mouse_filter = Control.MOUSE_FILTER_IGNORE; view.draw.connect(_paint); add_child(view)
func follow(p: Vector2) -> void: if p.distance_to(cam) > 0.5: cam = p; view.queue_redraw()
func _paint() -> void:
	var s := view.size; var h := s.y * 1.3; var up := clampf((MazeMap.BASE - cam.y) / 1000.0, 0.0, 1.0); var y := lerpf(s.y - h, 0.0, up); var w := h * far.get_width() / far.get_height(); var x := -fposmod(cam.x * 0.10, w * 2.0)
	while x < s.x: view.draw_texture_rect(far, Rect2(x, y, w + 1, h), false); view.draw_texture_rect(far, Rect2(x + w, y, -w - 1, h), false); x += w * 2.0
	var m := Vector2(s.x * 0.80 - cam.x * 0.03, y + h * 0.17); for q in [[84, 0.05], [66, 0.08], [48, 1.0]]: view.draw_circle(m, q[0], Color(1, 0.93, 0.72, q[1]))
	for q in [[-15, -9, 10], [13, 11, 7], [9, -20, 5]]: view.draw_circle(m + Vector2(q[0], q[1]), q[2], Color(0.93, 0.84, 0.60))
