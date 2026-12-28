extends Node2D
## The painted market that never moves: the street, six buildings, two bridges, ladders. All floors one walks on are floors
## of the painted buildings (maze_data.gd), nothing is repeated.
var map: MazeMap
var info: Dictionary
var pics := {}                      # keeps the pictures alive: a drawing alone does not
func tex(n: String) -> Texture2D:
	if not pics.has(n): pics[n] = load("res://assets/%s.png" % n)
	return pics[n]
func _draw() -> void:
	var y := MazeMap.BASE
	for h in map.houses:                                                # a soft shadow where a building touches the ground
		var w: float = tex("maze/b_" + h.name).get_width() * h.scale.x; draw_rect(Rect2(h.at.x + 30, y - 12, w - 60, 14), Color(0.04, 0.03, 0.08, 0.5))
	for b in info.bridges:
		var t := tex("maze/" + b[3]); var k: float = float(b[1] - b[0]) / t.get_width(); var line := 150.0 if b[3] == "bridge_rope" else 24.0      # where one walks in the picture
		draw_texture_rect(t, Rect2(b[0], y - b[2] - line * k, b[1] - b[0], t.get_height() * k), false)
	for h in map.houses: var t := tex("maze/b_" + h.name); draw_texture_rect(t, Rect2(h.at, Vector2(t.get_size()) * h.scale), false)
	var g := tex("world/ground_pasar"); texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; draw_texture_rect_region(g, Rect2(-400, y - 20, info.wide + 800, g.get_height()), Rect2(0, 0, info.wide + 800, g.get_height()))
	for l in map.ladders: ladder(l)
func ladder(l: Dictionary) -> void:                                      # the painted ladder, as often as it needs, cut between two rungs
	var t := tex("maze/ladder_" + l.kind); var k := 62.0 / t.get_width(); var top: float = l.high - 36.0; var y: float = l.low + 2.0; var piece := t.get_height() - 40.0
	while y > top + 1.0:
		var h := minf(piece * k, y - top); draw_texture_rect_region(t, Rect2(l.x - 31, y - h, 62, h), Rect2(0, 20 + piece - h / k, t.get_width(), h / k)); y -= h
