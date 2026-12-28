class_name Arena
## Boss Rush and boss duels: who may be fought, how fast they get, what counts. A boss is open only when the player has
## beaten him in his own world, and that world is still his (premium worlds!). boss_arena.gd asks again by itself.
const BOSSES := {"durian": {"world": "hutan", "level": 3, "fast": 50}, "crab": {"world": "pulau", "level": 4, "fast": 60}, "giant": {"world": "gunung", "level": 4, "fast": 70}}
const MEDALS := [3, 5, 8]                # bosses beaten in one rush: bronze, silver, gold
static func open(kind: String) -> bool:
	if not BOSSES.has(kind): return false
	var b: Dictionary = BOSSES[kind]
	return Worlds.can_enter(b.world, b.level) and Save.level_done(b.world, b.level)
static func order() -> Array: return BOSSES.keys().filter(open)
static func of_round(n: int) -> String: var o := order(); return "" if o.is_empty() else o[(n - 1) % o.size()]
static func tempo(n: int) -> float: return minf(1.0 + 0.07 * (n - 1), 1.5)
static func medal(beaten: int) -> int: return MEDALS.filter(func(m): return beaten >= m).size()
