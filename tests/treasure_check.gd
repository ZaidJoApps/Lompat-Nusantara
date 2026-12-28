extends Node
## Every hidden treasure must be reachable: Bimo starts on the floor below and climbs with real jumps.
const ROUTES := [   # world, start x, start h, power, [x, h] of each step, bit
	["kampung1", 23.5, 1, "", [[26, 3.5], [30.4, 6]], 1], ["kampung1", 65, 0, "spring", [[68.5, 4.6], [73.3, 6.6]], 2], ["kampung1", 94, 1, "music", [[96.5, 4], [101.2, 6.4]], 4],
	["pasar1", 22, 0, "", [[24.7, 2.8], [29.2, 4.8], [33.4, 6.8]], 1], ["pasar1", 84.5, 0, "", [[85.7, 2.8], [90.2, 4.8], [95.2, 6.6]], 2], ["pasar1", 139.5, 1, "music", [[141.5, 4], [146.6, 6.6]], 4],
	["hutan3", 25.6, 1, "", [[27.6, 3.8], [32.2, 5.8], [36.6, 7.6]], 1], ["hutan3", 104.2, 2, "music", [[106.6, 5], [111.4, 7.4]], 2], ["hutan3", 122.4, 1, "music", [[123.8, 3.8], [128.4, 6.2]], 4],
	["kampung2", 17, 0, "", [[21, 2.8], [25.5, 4.8], [30, 6.8]], 1], ["kampung2", 62.8, 0, "", [[69.2, 5.6], [73.5, 7.4]], 2], ["kampung2", 122.2, 1, "music", [[125.5, 3.9], [130.4, 6.3]], 4],
	["kampung3", 23.5, 2, "", [[26.5, 4.8], [31, 6.8]], 1], ["kampung3", 62.6, 1, "spring", [[66.5, 5.6], [71.4, 7.6]], 2], ["kampung3", 119, 0, "music", [[122.5, 3], [127.4, 5.4]], 4],
	["pasar2", 57, 0, "", [[60.2, 2.8], [64.7, 4.8], [69, 6.8]], 1], ["pasar2", 79.4, 2, "music", [[82.5, 5], [87.4, 7.4]], 2], ["pasar2", 110.4, 1, "spring", [[114.5, 5.6], [119.4, 7.6]], 4],
	["pasar3", 23, 0, "", [[25.7, 2.8], [30.2, 4.8], [34.5, 6.8]], 1], ["pasar3", 75.2, 0, "music", [[77.5, 3], [82.3, 5.4]], 2], ["pasar3", 134.4, 0, "spring", [[138.5, 4.6], [143.4, 6.6]], 4],
	["hutan1", 47.2, 1, "", [[49.6, 3.8], [54.1, 5.8]], 1], ["hutan1", 71.4, 0, "music", [[75.6, 3], [80.5, 5.4]], 2], ["hutan1", 126.8, 1, "", [[132.1, 6.4], [136.8, 8.2]], 4],
	["hutan2", 31.2, 1, "", [[33.6, 3.8], [38.2, 5.8]], 1], ["hutan2", 71, 6, "music", [[74.1, 9], [78.8, 11.2]], 2], ["hutan2", 120.8, 1, "spring", [[124.5, 5.6], [129.3, 7.8]], 4],
	["pulau1", 19.4, 0, "", [[22.5, 2.8], [27, 4.8], [31.7, 6.8]], 1], ["pulau1", 47.2, 0, "", [[53.2, 5.6], [57.5, 7.4]], 2], ["pulau1", 123.4, 2, "music", [[126.5, 4.9], [131.4, 7.3]], 4],
	["pulau2", 21.4, 2, "", [[24.5, 4.8], [29.2, 6.8]], 1], ["pulau2", 73.4, 2, "music", [[76.5, 5], [81.6, 7.4]], 2], ["pulau2", 120.8, 1, "spring", [[124.5, 5.6], [129.6, 7.8]], 4],
	["pulau3", 31, 2, "", [[34.5, 4.8], [39.2, 6.8]], 1], ["pulau3", 67, 2, "music", [[70.9, 5], [75.9, 7.4]], 2], ["pulau3", 115.6, 2, "spring", [[119.7, 6.6], [124.8, 8.8]], 4],
	["gunung2", 27.4, 2, "music", [[30.5, 5], [35.5, 7.4]], 1], ["gunung2", 57, 1, "", [[60, 3.8], [65, 5.8]], 2], ["gunung2", 111, 1, "spring", [[114.5, 5.6], [119.6, 7.8]], 4],
	["pulau4", 17.3, 1, "", [[20, 3.8], [25, 5.8]], 1], ["pulau4", 42.8, 0, "", [[48.2, 5.6], [52.5, 7.4]], 2], ["pulau4", 91, 1, "music", [[94.5, 3.9], [99.4, 6.3]], 4],
	["gunung1", 17.3, 1, "", [[20, 3.8], [25, 5.8]], 1], ["gunung1", 93.4, 0, "music", [[97.5, 3], [102.8, 5.4]], 2], ["gunung1", 133.3, 2, "spring", [[137, 6.6], [142.1, 8.8]], 4],
	["gunung3", 25.4, 2, "", [[28.5, 4.8], [33.2, 6.8]], 1], ["gunung3", 71.4, 3, "music", [[74.5, 6], [79.6, 8.4]], 2], ["gunung3", 100.8, 1, "spring", [[104.5, 5.6], [109.6, 7.8]], 4],
	["gunung4", 23.4, 2, "", [[26.5, 4.8], [31.2, 6.8]], 1], ["gunung4", 69.4, 1, "music", [[73, 3.9], [77.9, 6.3]], 2], ["gunung4", 109.3, 2, "spring", [[113, 6.6], [118.1, 8.8]], 4]]
var level: Node
var held := 0                     # frames the jump key was wanted on the floor (let go for a moment every sixth)
var n := -1
var step := 0
var t := 0.0
var bad := 0
func _ready() -> void:
	process_physics_priority = -10
	Save.enabled = false; Game.host = self
	preload("res://tests/bot.gd").all_done()
	next()
func press(a: String, on: bool) -> void:
	if on != Input.is_action_pressed(a): 
		if on: Input.action_press(a)
		else: Input.action_release(a)
func next() -> void:
	for a in ["left", "right", "jump"]: press(a, false)
	n += 1; step = 0; t = 0.0
	if level != null: level.queue_free(); level = null
	if n >= ROUTES.size(): print("TREASURE CHECK: %d failures" % bad); Game.quit(mini(bad, 1)); return
	level = Game.LEVEL.instantiate(); level.world = ROUTES[n][0].left(-1); level.number = int(ROUTES[n][0].right(1)); add_child(level)
	for e in level.enemies: e.queue_free()
	level.player.place(level.at(ROUTES[n][1], ROUTES[n][2]) - Vector2(0, 2))
	if ROUTES[n][3] == "spring": level.player.give_power("spring")
func _physics_process(delta: float) -> void:
	if level == null: return
	var r: Array = ROUTES[n]; var p: Player = level.player
	t += delta
	if t < 0.15: return
	if r[3] == "music" and p.shake_wait <= 0.0: Input.action_press("special")
	else: Input.action_release("special")
	if level.treasures & r[5]: print("  ok   ", r[0], " treasure ", r[5], " %.1f s" % t); next(); return
	if t > 14.0: bad += 1; print("  FAIL ", r[0], " treasure ", r[5], " at step ", step, " ", p.position / 64); next(); return
	var goal: Vector2 = level.at(r[4][step][0], r[4][step][1])
	if p.is_on_floor() and absf(p.position.y - goal.y) < 6 and step < r[4].size() - 1: step += 1; goal = level.at(r[4][step][0], r[4][step][1])
	if p.is_on_floor() and step > 0 and p.position.y > level.at(0, r[4][step - 1][1]).y + 20: step = 0; goal = level.at(r[4][0][0], r[4][0][1]); print('  (fell down, climbs again)')
	var gap := goal.x - p.position.x
	press("right", gap > 12); press("left", gap < -12)
	var edge := false
	if p.is_on_floor():
		edge = true
		for q in level.solids: if absf(q.position.y - p.position.y) < 6 and p.position.x + signf(gap) * 34 > q.position.x and p.position.x + signf(gap) * 34 < q.end.x: edge = false
		for q in level.get_children():
			if q is StaticBody2D and q.get_child_count() == 2 and q.get_child(1) is Sprite2D and absf(q.position.y - p.position.y) < 6 and absf(p.position.x + signf(gap) * 30 - q.position.x) < q.get_child(0).shape.size.x / 2: edge = false
	var want := absf(gap) < 100 or edge
	if goal.y > p.position.y - 6: want = false
	held = held + 1 if p.is_on_floor() and want else 0
	if p.is_on_floor(): press("jump", want and held % 6 != 5)
	else: press("jump", p.velocity.y < 0)
