class_name SurvivalData
## Survival Rush: the places, the medals and the pieces of road. The road is put together while Bimo runs: every piece
## starts and ends on flat floor (h 0), so any piece fits behind any other. Units are tiles, like in LevelData; every
## piece must be passable at a run, without waiting. `level` = 1 easy, 2, 3 hard. Enemy "E" = one of the place's own.
const PLACES := {
	"kampung": {"needs": "", "metres": 0, "enemies": ["chicken", "chicken", "goose"], "plats": ["p_bamboo", "p_wood", "p_grass"]},
	"pasar": {"needs": "kampung", "metres": 200, "enemies": ["monkey", "chicken", "durian"], "plats": ["p_awning", "p_shelf", "p_wood"]},
	"hutan": {"needs": "pasar", "metres": 300, "enemies": ["monkey", "durian", "chicken"], "plats": ["p_moss", "p_stone", "p_stone2"]}}
const MEDALS := [150, 350, 700]          # metres: bronze, silver, gold
const START := {"length": 20, "ground": [[0, 20, 0]], "coins": [[13, 1, 5, "line"]]}
const REST := {"length": 13, "ground": [[0, 13, 0]]}      # with a power or a heart in the middle
const FAST := [0, 1, 2, 3, 5, 6, 10, 11]      # wide floors: these come while the sambal makes Bimo run 500
const PIECES := [
	{"level": 1, "length": 17, "ground": [[0, 17, 0]], "coins": [[4, 1, 4, "line"]], "enemies": [["E", 12, 0]]},
	{"level": 1, "length": 18, "ground": [[0, 7, 0], [9.5, 18, 0]], "coins": [[6.8, 2, 4, "arc"], [12, 1, 3, "line"]]},
	{"level": 1, "length": 18, "ground": [[0, 6, 0], [6, 12, 1], [12, 18, 0]], "coins": [[7, 2, 4, "line"]]},
	{"level": 1, "length": 20, "ground": [[0, 20, 0]], "crates": [[7, 0], [13, 0], [14, 0]], "coins": [[6, 2.2, 3, "arc"], [12.5, 2.2, 3, "arc"]]},
	{"level": 1, "length": 21, "ground": [[0, 6, 0], [8.5, 12.5, 0], [15, 21, 0]], "coins": [[5.8, 2, 3, "arc"], [12.3, 2, 3, "arc"]]},
	{"level": 1, "length": 20, "ground": [[0, 5, 0], [5, 9, 1], [9, 14, 2], [14, 20, 0]], "coins": [[6, 2, 2, "line"], [10, 3, 3, "line"]]},
	{"level": 1, "length": 18, "ground": [[0, 18, 0]], "bounce": [[7, 0]], "coins": [[8.5, 5, 4, "arc"]]},
	{"level": 2, "length": 24, "ground": [[0, 6, 0], [17.5, 24, 0]], "plats": [[7.6, 0.5, 3.2, 0], [12.5, 0.8, 3.2, 1]], "coins": [[8, 1.7, 2, "line"], [13, 2, 2, "line"]]},
	{"level": 2, "length": 24, "ground": [[0, 6, 0], [17, 24, 0]], "crumbs": [[7.6, 0.6, 2.8, 1], [12.2, 0.9, 2.8, 1]], "coins": [[8, 1.8, 2, "line"], [12.8, 2.1, 2, "line"]]},
	{"level": 2, "length": 22, "ground": [[0, 22, 0]], "spikes": [[7, 0, 1.6], [14, 0, 1.6]], "coins": [[6.6, 2.2, 3, "arc"], [13.6, 2.2, 3, "arc"]]},
	{"level": 2, "length": 24, "ground": [[0, 24, 0]], "enemies": [["E", 9, 0], ["E", 17, 0]], "coins": [[11, 1, 4, "line"]]},
	{"level": 2, "length": 23, "ground": [[0, 7, 0], [7, 15, 2], [15, 23, 0]], "coins": [[9, 3, 4, "line"]], "crates": [[19, 0]]},
	{"level": 2, "length": 23, "ground": [[0, 6, 0], [9, 16, 1], [18.5, 23, 0]], "coins": [[5.9, 2.4, 4, "arc"], [11, 2, 3, "line"]]},
	{"level": 3, "length": 28, "ground": [[0, 6, 0], [9, 17, 0], [20.2, 28, 0]], "enemies": [["E", 14, 0]], "coins": [[6, 2.2, 3, "arc"], [17, 2.2, 3, "arc"]]},
	{"level": 3, "length": 31, "ground": [[0, 6, 0], [24, 31, 0]], "plats": [[8, 0.6, 2.8, 0], [13.2, 1.3, 2.8, 2], [18.6, 0.7, 2.8, 1]], "coins": [[8.4, 1.8, 2, "line"], [13.6, 2.5, 2, "line"], [19, 1.9, 2, "line"]]},
	{"level": 3, "length": 27, "ground": [[0, 27, 0]], "crates": [[6, 0], [19, 0], [19, 1]], "spikes": [[11.5, 0, 2.4]], "coins": [[11.2, 2.4, 3, "arc"], [18.4, 3.4, 3, "arc"]]},
	{"level": 3, "length": 28, "ground": [[0, 5, 0], [5, 8.5, 2], [11, 16, 3], [18.6, 22.5, 1], [22.5, 28, 0]], "coins": [[6, 3, 2, "line"], [12, 4, 3, "line"], [19.5, 2, 2, "line"]]},
	{"level": 3, "length": 30, "ground": [[0, 6, 0], [21.5, 30, 0]], "crumbs": [[7.8, 0.6, 2.8, 1], [12.4, 1.1, 2.8, 1], [17, 0.8, 2.8, 1]], "enemies": [["E", 27, 0]], "coins": [[8.2, 1.8, 2, "line"], [12.8, 2.3, 2, "line"], [17.4, 2, 2, "line"]]}]
static func has(id: String) -> bool: return id.begins_with("run_") and PLACES.has(id.substr(4))
static func metres(world: String) -> int: return int(Save.ride("run_" + world).best)
static func best() -> int: return PLACES.keys().map(metres).max()
static func medal(m: int) -> int: return MEDALS.filter(func(q): return m >= q).size()
## The first place opens with the first finished level, the others with metres. All three belong to free worlds.
static func open(world: String) -> bool:
	if not PLACES.has(world) or not Worlds.is_free(world): return false
	return Save.started("kampung") if PLACES[world].needs == "" else metres(PLACES[world].needs) >= PLACES[world].metres
## How fast the durian rolls after so many metres. Bimo runs 340: the durian starts a little slower, is faster than he is
## after about 100 m, and then only sambal (500, it comes every 6 pieces) wins the distance back.
static func speed(m: float) -> float: return 348.0 - 26.0 * exp(-m / 80.0) + maxf(0.0, m - 150.0) * 0.028
