class_name RideTrack
## The hill of a ride: smooth height and slope for every x, the gaps, and the list of things on it.
const STEP := 16.0
var heights := PackedFloat32Array()
var length := 0.0
var gaps: Array = []                 # [from, to]
var things: Array = []               # {kind, x, h, pos, n}
var gate_x := 0.0
var hints: Array = []                # [from, text key]

func _init(ride: Dictionary) -> void:
	var px := PackedFloat32Array([-800.0, 0.0]); var py := PackedFloat32Array([330.0, 380.0]); var x := 0.0; var y := 380.0
	for name in ride.pieces:
		var p: Dictionary = RideData.PIECES[name]
		if RideData.HINTS.has(name) and not hints.any(func(h): return h[1] == RideData.HINTS[name]): hints.append([x, RideData.HINTS[name]])
		for t in p.i: _thing(t, x)
		for k in p.k: x += k[0]; y += k[1]; px.append(x); py.append(y)
	length = x; px.append(x + 800.0); py.append(y)
	# a smooth curve through the points (Hermite, slope = middle of both neighbours, no overshoot at a crest)
	var m := PackedFloat32Array(); m.resize(px.size())
	for i in range(1, px.size() - 1):
		var a := (py[i] - py[i - 1]) / (px[i] - px[i - 1]); var b := (py[i + 1] - py[i]) / (px[i + 1] - px[i])
		m[i] = 0.0 if a * b < 0.0 else (a + b) / 2.0
	m[0] = m[1]; var s := 0; var at := px[0]
	while at < px[-1]:
		while at >= px[s + 1]: s += 1
		var w := px[s + 1] - px[s]; var u := (at - px[s]) / w; var u2 := u * u; var u3 := u2 * u
		heights.append((2 * u3 - 3 * u2 + 1) * py[s] + (u3 - 2 * u2 + u) * w * m[s] + (3 * u2 - 2 * u3) * py[s + 1] + (u3 - u2) * w * m[s + 1])
		at += STEP
	for t in things: t.pos = Vector2(t.x, height(t.x) - t.h)
	things.sort_custom(func(a, b): return a.x < b.x)

func _thing(t: Array, from: float) -> void:
	var x: float = from + t[1]
	match t[0]:
		"gap": gaps.append([x, x + t[2]])
		"line": for i in t[2]: _add("coin", x + i * 58.0, t[3] if t.size() > 3 else 46.0)
		"arc": for i in t[2]: var u: float = (i - (t[2] - 1) / 2.0) / (t[2] / 2.0); _add("coin", x + u * t[2] * 34.0, 46.0 + (t[3] - 46.0) * (1.0 - u * u))
		"gate": gate_x = x
		_: _add(t[0], x, t[2] if t.size() > 2 else 0.0)
func _add(kind: String, x: float, h: float) -> void: things.append({"kind": kind, "x": x, "h": h, "pos": Vector2.ZERO, "gone": false})

func height(x: float) -> float:
	var f := clampf((x + 800.0) / STEP, 0.0, heights.size() - 2.001); var i := int(f)
	return lerpf(heights[i], heights[i + 1], f - i)
func slope(x: float) -> float: return (height(x + 14.0) - height(x - 14.0)) / 28.0
func in_gap(x: float) -> bool:
	for g in gaps: if x > g[0] and x < g[1]: return true
	return false
func gap_at(x: float) -> Array:                                    # the last gap that began before x
	var r: Array = []
	for g in gaps: if g[0] < x: r = g
	return r
