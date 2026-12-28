extends CanvasLayer
## Sky picture and hills far behind a ride. With assets/world/bg_<art>_mid.png the painted hills are used, until then
## three ranges of tea hills are drawn once and only moved.
const WIDE := 2560.0
var painted: Node
var far: TextureRect
var ranges: Array = []
func setup(art: String) -> void:
	layer = -10
	if ResourceLoader.exists("res://assets/world/bg_%s_mid.png" % art):
		painted = preload("res://scripts/backdrop.gd").new(); add_child(painted); painted.setup("kampung", 1, art); return
	far = UiKit.cover("world/bg_kampung_far"); add_child(far)
	var veil := ColorRect.new(); veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); veil.color = Color(0.85, 0.96, 1.0, 0.28); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(veil)
	for i in 3:
		var n := Node2D.new(); n.draw.connect(_hills.bind(n, i)); add_child(n); ranges.append(n)
func _hills(n: Node2D, i: int) -> void:
	var base: float = [370.0, 450.0, 560.0][i]; var high: float = [70.0, 64.0, 52.0][i]; var c: Color = [Color("9fcfb0"), Color("7cbf83"), Color("5aa862")][i]
	var y := func(x: float) -> float: var u := x / WIDE * TAU; return base + sin(u * 3 + i) * high + sin(u * 5 + i * 2.1) * high * 0.45 + sin(u * 8 + i) * high * 0.2
	var out := RideShape.new()
	for copy in 2:
		var x := 0.0
		while x < WIDE:
			var a: float = y.call(x); var b: float = y.call(x + 32.0); var at := copy * WIDE + x
			draw_quad(out, at, a, b, 0.0, 900.0, c, c.darkened(0.12))
			for row in 7: var d := 26.0 + row * (22.0 + i * 5.0); draw_quad(out, at, a + d, b + d, 0.0, 8.0 + i * 2.0, c.darkened(0.13), c.darkened(0.13))
			draw_quad(out, at, a, b, 0.0, 5.0, c.lightened(0.25), c.lightened(0.25)); x += 32.0
	out.draw(n)
func draw_quad(n: RideShape, x: float, a: float, b: float, t: float, h: float, c: Color, d: Color) -> void: n.quad(Vector2(x, a), Vector2(x + 32.0, b), t, h, c, d)
func follow(x: float) -> void:
	if painted != null: painted.follow(Vector2(x, 360)); return
	for i in ranges.size(): ranges[i].position.x = -fposmod(x * [0.06, 0.14, 0.28][i], WIDE)
