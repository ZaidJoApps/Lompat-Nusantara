extends CanvasLayer
## Night behind the market: stars, a big moon, and the roofs of the town far away.
var view: Control
var cam := Vector2.ZERO
var far: Texture2D = preload("res://assets/world/bg_pasar_far.png")
func _ready() -> void: layer = -10; view = Control.new(); view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); view.mouse_filter = Control.MOUSE_FILTER_IGNORE; view.draw.connect(_paint); add_child(view)
func follow(p: Vector2) -> void: if p.distance_to(cam) > 0.5: cam = p; view.queue_redraw()
func _paint() -> void:
	var s := view.size; var up := (MazeMap.BASE - cam.y) * 0.12; var w := s.y * 1.25 * far.get_width() / far.get_height(); var x := -fposmod(cam.x * 0.08, w * 2.0)
	view.draw_rect(Rect2(Vector2.ZERO, s), Color("1b2350"))
	while x < s.x: view.draw_texture_rect(far, Rect2(x, -170 + up, w + 1, s.y * 1.25), false, Color(0.34, 0.38, 0.66)); view.draw_texture_rect(far, Rect2(x + w, -170 + up, -w - 1, s.y * 1.25), false, Color(0.34, 0.38, 0.66)); x += w * 2.0
	view.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), Vector2(s.x, 420), Vector2(0, 420)]), PackedColorArray([Color("131a42"), Color("131a42"), Color(0.07, 0.1, 0.26, 0), Color(0.07, 0.1, 0.26, 0)]))
	for i in 46: view.draw_circle(Vector2(fposmod(i * 211.7 - cam.x * 0.02, s.x), fmod(i * 97.3, 330.0) + up * 0.5), 1.2 + i % 3 * 0.7, Color(1, 0.96, 0.8, 0.35 + i % 4 * 0.15))
	var m := Vector2(s.x * 0.76 - cam.x * 0.02, 150 + up * 0.6); for q in [[92, 0.08], [72, 0.12], [52, 1.0]]: view.draw_circle(m, q[0], Color(1, 0.93, 0.70, q[1]))
	for q in [[-16, -10, 11], [14, 12, 8], [10, -22, 5]]: view.draw_circle(m + Vector2(q[0], q[1]), q[2], Color(0.93, 0.83, 0.56))
