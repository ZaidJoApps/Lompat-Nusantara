extends CanvasLayer
## Two painted layers behind the level (sky far, village near). Each picture is repeated mirrored, so the joins match.
var far: Texture2D
var mid: Texture2D
var view: Control

const LIGHT := [Color(0.90, 0.97, 1.0, 0.16), Color(1.0, 0.86, 0.55, 0.22), Color(0.95, 0.52, 0.42, 0.26)]      # morning, afternoon, sunset
var light := LIGHT[0]
var floor_tint := Color("2f4a33")
func setup(world: String, number := 1, art := "") -> void:
	light = LIGHT[mini(number, 3) - 1]
	if world == "pulau": floor_tint = Color("c79a5c")
	if world == "gunung": light = [Color(0.95, 0.75, 0.6, 0.20), Color(0.55, 0.65, 0.95, 0.20), Color(0.55, 0.65, 0.95, 0.20), Color(1.0, 0.42, 0.25, 0.24)][number - 1]; floor_tint = Color("2a1c1c")
	if art == "karang": light = Color(0.80, 0.97, 1.0, 0.38); floor_tint = Color("d9b88a")
	if art == "gua": light = Color(0.20, 0.10, 0.16, 0.18); floor_tint = Color("241a1a")
	if art == "desa": floor_tint = Color("3bbdc0")
	if art == "teh": light = Color(0.90, 0.97, 1.0, 0.42); floor_tint = Color("4f7f3c")
	if art == "pasir": light = Color(1.0, 0.94, 0.80, 0.48); floor_tint = Color("d9a868")
	layer = -10
	far = load(own(world, art, "far"))
	mid = load(own(world, art, "mid"))
	view = Control.new()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.draw.connect(_paint)
	add_child(view)

## A level with its own background uses it as soon as the picture exists.
static func own(world: String, art: String, part: String) -> String:
	var p := "res://assets/world/bg_%s_%s.png" % [art, part]
	return p if art != "" and ResourceLoader.exists(p) else "res://assets/world/bg_%s_%s.png" % [world, part]

var cam := Vector2.ZERO
func follow(center: Vector2) -> void:
	if center == cam: return
	cam = center
	view.queue_redraw()

func _paint() -> void:
	var s := view.size
	var up := 360.0 - cam.y                                     # how far the camera climbed
	var h := s.y + 150.0
	strip(far, Vector2(h * far.get_width() / far.get_height(), h), cam.x * 0.08, -110.0 + minf(90.0, up * 0.10), Color.WHITE)
	var mh := 560.0
	strip(mid, Vector2(mh * mid.get_width() / mid.get_height(), mh), cam.x * 0.42, s.y - mh - 40.0 + up * 0.45, Color(0.96, 0.98, 1.0))
	view.draw_rect(Rect2(0, s.y - 40.0 + up * 0.45 - 1.0, s.x, 200), floor_tint)
	view.draw_rect(Rect2(Vector2.ZERO, s), light)       # light haze: the play layer stands out

func strip(t: Texture2D, size: Vector2, shift: float, y: float, tint: Color) -> void:
	var i := int(floorf(shift / size.x))
	var x := i * size.x - shift
	while x < view.size.x:
		var r := Rect2(floorf(x), y, ceilf(size.x) + 1.0, size.y)
		if posmod(i, 2) == 1: view.draw_texture_rect(t, Rect2(r.position, Vector2(-r.size.x, r.size.y)), false, tint)      # negative width = mirrored
		else: view.draw_texture_rect(t, r, false, tint)
		x += size.x; i += 1
