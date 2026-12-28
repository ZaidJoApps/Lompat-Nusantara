extends Node2D
## One piece of the hill, drawn once: a path on top, below it rows of tea bushes or sand with wind ripples; water in every gap.
const LONG := 800.0
const LINE := Color("3a2414")
const SAND := [Color("f7d793"), Color("e9b966"), Color("a9692c")]
const TEA := preload("res://assets/ride/teh_tea.png")
var track: RideTrack
var from := 0.0
var art := "teh"
func _ready() -> void: position.x = from
func _draw() -> void:
	var to := from + LONG; var under := RideShape.new(); var runs: Array = []; var run := PackedVector2Array(); var x := from
	for g in track.gaps:
		if g[1] < from - 40 or g[0] > to + 40: continue
		var y := maxf(track.height(g[0]), track.height(g[1])) + 90.0; var a := Vector2(maxf(g[0], from) - from, y); var b := Vector2(minf(g[1], to) - from, y)
		if b.x > a.x: under.quad(a, b, 0, 700, Color("35a3c6"), Color("1c6f96")); under.quad(a, b, 0, 9, Color("c9f3fb"), Color("c9f3fb")); under.quad(a, b, 26, 31, Color("63c3dc"), Color("63c3dc"))
	while x <= to + 0.1:
		var hole := track.in_gap(x)
		if not hole: run.append(Vector2(x - from, track.height(x)))
		if hole or x >= to:
			if run.size() > 1: runs.append(run)
			run = PackedVector2Array()
		x += 20.0
	for r in runs:
		for i in r.size() - 1: under.quad(r[i], r[i + 1], 0, 26, SAND[0] if art == "pasir" else Color("d9a45f"), SAND[1] if art == "pasir" else Color("b57c3e")); under.quad(r[i], r[i + 1], 26, 640, SAND[1] if art == "pasir" else Color("3f8f3a"), SAND[2] if art == "pasir" else Color("123f2a"))
	if art == "pasir": for r in runs: _ripples(under, r)
	under.draw(self)
	if art == "teh": for r in runs: _tea(r)
	for r in runs:
		var edge := PackedVector2Array(); var light := PackedVector2Array()
		for q in r: edge.append(q + Vector2(0, 26)); light.append(q + Vector2(0, 7))
		draw_polyline(edge, LINE, 3.0, true); draw_polyline(r, LINE, 6.0, true); draw_polyline(light, Color("fff0c0") if art == "pasir" else Color("f6d08c"), 4.0, true)
		if r[0].x > 0.0: draw_line(r[0], r[0] + Vector2(0, 640), LINE, 5.0)
		if r[-1].x < LONG: draw_line(r[-1], r[-1] + Vector2(0, 640), LINE, 5.0)

func _ripples(under: RideShape, r: PackedVector2Array) -> void:           # wind lines in the sand, broken here and there
	var wave := func(x: float, row: int) -> Vector2: return Vector2(0, sin(x * 0.021 + row * 1.9) * 9.0 + sin(x * 0.0083 + row) * 10.0)
	var deep := 62.0
	for row in 9:
		for i in r.size() - 1:
			var a := r[i].x + from; var b := r[i + 1].x + from
			if sin(a * 0.0105 + row * 2.3) < -0.25: continue
			var p: Vector2 = r[i] + wave.call(a, row); var q: Vector2 = r[i + 1] + wave.call(b, row)
			under.quad(p, q, deep, deep + 5.0, Color(0.55, 0.32, 0.12, 0.30), Color(0.55, 0.32, 0.12, 0.30)); under.quad(p, q, deep + 5.0, deep + 9.0, Color(1, 0.92, 0.66, 0.35), Color(1, 0.92, 0.66, 0.35))
		deep += 38.0 + row * 7.0

func _tea(r: PackedVector2Array) -> void:                            # all bushes are the same small picture: one draw call
	var lo := r[0].x + from + (20.0 if r[0].x > 0.0 else 0.0); var hi := r[-1].x + from - (20.0 if r[-1].x < LONG else 0.0)
	var deep := 66.0
	for row in 6:
		var size := Vector2(48, 36) * (1.0 + row * 0.10); var gap := size.x * 0.80; var c := Color.WHITE.lerp(Color(0.42, 0.62, 0.62), row / 5.0)
		var x := ceilf(lo / gap) * gap
		while x < hi: draw_texture_rect(TEA, Rect2(Vector2(x - from, track.height(x) + deep) - size / 2, size), false, c); x += gap
		deep += 54.0 + row * 8.0
