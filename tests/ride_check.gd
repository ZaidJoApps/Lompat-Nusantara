extends Node
## The slides: every gap can be jumped, every treasure and coin can be reached, a bot rides to the gate with real keys.
## Godot --headless --fixed-fps 60 --path . res://tests/ride_check.tscn -- --no-save [--shots=<folder>]
@export var only := ""                     # one ride only, so that several checks can run side by side
var bad := 0
const EYES := [0.30, 0.30, 0.23, 0.38, 0.0]                          # seconds before a thing
func ok(what: String, good: bool) -> void:
	if not good: bad += 1
	print("  ok   " if good else "  FAIL ", what)

## Rides from x to the end x with one jump at `at` (and flips / dives not used); calls look(rider) every step.
func run(t: RideTrack, x: float, speed: float, at: float, to: float, spring: float, look: Callable) -> bool:
	var r := RideRider.new(t, x); r.vel = r.vel.normalized() * speed; var done := false; var sprung := false
	while r.pos.x < to:
		var p := not done and r.pos.x >= at
		if p: done = true
		r.step(1.0 / 60.0, p, false, false)
		if spring > 0 and not sprung and absf(r.pos.x - spring) < 36.0 and t.height(r.pos.x) - r.pos.y < 58.0: sprung = true; r.bounce(1180.0)
		if r.fell: return false
		if look.call(r): return true
	return not look.is_null() and false

func _ready() -> void:
	Save.enabled = false; Game.host = self
	for id in RideData.RIDES:
		if only != "" and id != only: continue
		var t := RideTrack.new(RideData.RIDES[id]); print("RIDE ", id, ": ", int(t.length), " px, ", t.things.filter(func(q): return q.kind == "coin").size(), " coins, ", t.gaps.size(), " gaps, falls ", int(t.height(t.length) - t.height(0)))
		for g in t.gaps:                                                  # slow and fast, how many take-off places work?
			for v in [430.0, 600.0, 800.0]:
				var works := 0
				for k in 16: if run(t, g[0] - 620.0, v, g[0] - 200.0 + k * 15.0, g[1] + 500.0, 0.0, func(r): return r.ground and r.pos.x > g[1]): works += 1
				if works < 6: ok("gap at %d with speed %d: %d of 16 take-off places" % [g[0], v, works], false)
		ok("gaps can be jumped", bad == 0); var missed := 0
		for q in t.things:
			if q.kind not in ["coin", "chest", "heart", "sambal"]: continue
			var spring := 0.0
			for m in t.things: if m.kind == "mushroom" and q.x > m.x - 60 and q.x < m.x + 800: spring = m.x
			var hit := false
			for v in [450.0, 650.0, 850.0]:
				for k in 26:
					if hit: break
					hit = run(t, q.x - 1100.0, v, q.x - 1000.0 + k * 42.0, q.x + 60.0, spring, func(r): return Rect2(r.pos.x - 24, r.pos.y - 82, 48, 78).grow(26.0).has_point(q.pos))
			if not hit: missed += 1; if q.kind != "coin": ok("%s at %d can be reached" % [q.kind, q.x], false)
		ok("coins that nobody can reach: %d" % missed, missed == 0)
		for i in t.things.size():                                         # time to see and react between two obstacles
			var q: Dictionary = t.things[i]
			if t.in_gap(q.x) and q.kind in ["rock", "basket", "goose", "log", "bar", "mushroom"]: ok("%s at %d stands in a gap" % [q.kind, q.x], false)
		for skill in 5: await bot(id, skill)
	print("RIDE CHECK: ", bad, " failures"); Game.quit(bad)

## 0 = plain, 1 = also flips on big jumps, 2 = reacts late, 3 = reacts early, 4 = never touches anything
func bot(id: String, skill: int) -> void:
	var before: Node = Game.page
	while Game.busy: await get_tree().process_frame
	Game.play_ride(id)
	while Game.busy or not (is_instance_valid(Game.page) and not is_same(before, Game.page)): await get_tree().process_frame
	while not (is_instance_valid(Game.page) and "rider" in Game.page and Game.page.rider != null): await get_tree().process_frame
	var g = Game.page; var t: RideTrack = g.track; var time := 0.0; var falls := 0; var old := 3; var log := ""
	while not g.over and time < 150.0:
		await get_tree().physics_frame
		time += 1.0 / 60.0; var r: RideRider = g.rider; var v := r.vel.x; var jump := false; var duck := false; var hold := false
		if skill < 4:
			for q in t.things:
				if q.gone or q.x < r.pos.x - 60 or q.x > r.pos.x + 900: continue
				if g.SOLID.has(q.kind) and r.ground and r.boost <= 0.0 and q.x - r.pos.x < v * EYES[skill] and q.x > r.pos.x: jump = true
				if q.kind == "bar" and q.x - r.pos.x < v * EYES[skill] + 60: duck = true
			for h in t.gaps: if r.ground and h[0] > r.pos.x and h[0] - r.pos.x < v * 0.05 + 20.0: jump = true
			if skill == 1 and not r.ground and (r.flipping or r.time_left() > 0.95): hold = true
		for a in [["jump", jump or hold], ["duck", duck]]:
			if a[1]: Input.action_press(a[0])
			else: Input.action_release(a[0])
		if g.hearts < old: falls += 1; log += " %d %s," % [r.pos.x, g.last_hit]
		old = g.hearts
	for a in ["jump", "duck"]: Input.action_release(a)
	print("BOT %d: %s after %.0f s, x %d of %d, hits %d at%s, score %d, coins %d, treasures %d, medal %d" % [skill, "arrived" if g.won else "out", time, g.rider.pos.x, t.gate_x, falls, log, g.score, g.coins, g.treasures, g.medal])
	if skill < 4: ok("bot %d arrives" % skill, g.won)
	else: ok("doing nothing does not win", not g.won)
	for i in 110: await get_tree().physics_frame
	ok("the end board is shown", g.shown)
