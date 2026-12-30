class_name TimeAttack
## The finished levels against the clock. A level is open here only when it is finished AND may be entered (premium
## worlds!); time_run.gd asks again by itself. Gold = what tests/bot.gd needs, and about a third more.
const GOLD := {"kampung1": 38, "kampung2": 42, "kampung3": 47, "pasar1": 47, "pasar2": 52, "pasar3": 60, "hutan1": 45, "hutan2": 50, "hutan3": 95,
	"pulau1": 58, "pulau2": 56, "pulau3": 53, "pulau4": 110, "gunung1": 56, "gunung2": 60, "gunung3": 70, "gunung4": 135}
const CHEST := 3.0                       # seconds a treasure takes off
static func open(world: String, number: int) -> bool: return GOLD.has(world + str(number)) and Worlds.can_enter(world, number) and Save.level_done(world, number)
static func any() -> bool: return Worlds.WORLDS.any(func(w): return range(1, int(w.levels) + 1).any(func(n): return open(w.id, n)))
static func limit(id: String, medal: int) -> int: return int(ceilf(GOLD[id] * [0.0, 2.0, 1.4, 1.0][medal]))
static func medal(id: String, time: float) -> int:
	for m in [3, 2, 1]: if time <= limit(id, m): return m
	return 0
static func text(t: float) -> String: return "%d:%04.1f" % [int(t) / 60, fmod(floorf(t * 10.0) / 10.0, 60.0)]
