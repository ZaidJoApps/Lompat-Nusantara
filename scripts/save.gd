extends Node
## Campaign save (user://save.json): coins, finished worlds, treasures, settings. Bought worlds are NOT kept here.
signal changed
var path := "user://save.json"
var enabled := true                # tests switch this off, or point `path` at their own file
var data := {}

func _ready() -> void:
	if "--no-save" in OS.get_cmdline_user_args(): enabled = false
	load_game()

func fresh() -> Dictionary:
	return {"version": 3, "goals": [], "stats": {"stomps": 0, "music": 0, "earned": 0, "clean": 0}, "coins": 0, "worlds": {}, "rides": {}, "outfits": ["merah"], "wear": "merah", "skin": "", "hats": [], "hat": "", "seen": ["kampung"], "waiting": [], "daily": {"day": 0, "id": "", "have": 0, "paid": false, "total": 0}, "arena": {"rush": 0, "stars": {}, "times": {}}, "times": {}, "ads": {"day": 0, "all": 0, "shop": 0},
		"settings": {"music": 0.7, "sfx": 0.9, "lang": "id" if OS.get_locale_language() == "id" else "en"}}

func load_game() -> void:
	data = fresh()
	if not enabled or not FileAccess.file_exists(path): return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		DirAccess.rename_absolute(path, path + ".broken")      # keep the damaged file, start clean
		return
	var d: Dictionary = json.data
	data.coins = maxi(0, _num(d.get("coins"), 0))
	if d.get("worlds") is Dictionary:
		for id in d.worlds:
			var w = d.worlds[id]
			if not (w is Dictionary and Worlds.has_world(str(id))): continue
			var levels := {}
			if w.get("levels") is Dictionary:
				for n in w.levels:
					if w.levels[n] is Dictionary and str(n).is_valid_int() and int(n) >= 1 and int(n) <= Worlds.get_world_info(str(id)).levels: levels[str(n)] = _record(w.levels[n])
			elif w.has("done"): levels["3" if id == "hutan" else "1"] = _record(w)      # version 1 had one level per world
			if _num(d.get("version"), 1) == 2 and str(id) in MOVED:              # version 2 had 3 levels in these worlds
				var now := {}
				for n in levels: now[MOVED[str(id)].get(n, n)] = levels[n]
				levels = now
			if not levels.is_empty(): data.worlds[str(id)] = {"levels": levels}
	if d.get("rides") is Dictionary:
		for id in d.rides:
			var w = d.rides[id]
			if w is Dictionary and (RideData.RIDES.has(str(id)) or MazeData.MAZES.has(str(id)) or SurvivalData.has(str(id))): data.rides[str(id)] = {"best": maxi(0, _num(w.get("best"), 0)), "medal": clampi(_num(w.get("medal"), 0), 0, 3), "treasures": clampi(_num(w.get("treasures"), 0), 0, 7), "paid": maxi(0, _num(w.get("paid"), 0))}
	if d.get("times") is Dictionary:                                 # Time Attack: "kampung1" -> seconds
		for id in d.times: if TimeAttack.GOLD.has(str(id)) and d.times[id] is float and d.times[id] > 1.0: data.times[str(id)] = d.times[id]
	if d.get("outfits") is Array:
		for o in d.outfits:
			if not o is String or not Outfits.has(o) or o in data.outfits: continue
			if Outfits.price(o) < 0: data.coins += Outfits.BACK[o]             # paid now: the coins come back
			else: data.outfits.append(o)
	if d.get("wear") is String and (d.wear in data.outfits or Outfits.has(d.wear) and Outfits.is_skin(d.wear)): data.wear = d.wear
	if d.get("skin") is String and Outfits.PREMIUM.has(d.skin): data.skin = d.skin
	if d.get("hats") is Array:
		for o in d.hats:
			if not o is String or not Outfits.HATS.has(o) or o in data.hats: continue
			if Outfits.HATS[o] < 0: data.coins += Outfits.BACK[o]
			else: data.hats.append(o)
	if d.get("hat") is String and (d.hat in data.hats or Outfits.HATS.get(d.hat, 0) < 0): data.hat = d.hat
	if d.get("goals") is Array:
		for g in d.goals: if g is String and Goals.LIST.has(g) and not g in data.goals: data.goals.append(g)
	if d.get("stats") is Dictionary:
		for k in data.stats: data.stats[k] = maxi(0, _num(d.stats.get(k), 0))
	else: data.stats.earned = data.coins                             # an older save: at least what is in the purse now
	if d.get("settings") is Dictionary:
		for k in ["music", "sfx"]:
			if d.settings.get(k) is float: data.settings[k] = clampf(d.settings[k], 0, 1)
		if d.settings.get("lang") is String and d.settings.lang in ["id", "en"]: data.settings.lang = d.settings.lang
	if d.get("ads") is Dictionary:
		for k in data.ads: data.ads[k] = maxi(0, _num(d.ads.get(k), 0))
	if d.get("daily") is Dictionary:
		for k in ["day", "have", "total"]: data.daily[k] = maxi(0, _num(d.daily.get(k), 0))
		if d.daily.get("id") is String and Daily.NEED.has(d.daily.id): data.daily.id = d.daily.id
		data.daily.paid = d.daily.get("paid") is bool and d.daily.paid
	if d.get("arena") is Dictionary:
		data.arena.rush = maxi(0, _num(d.arena.get("rush"), 0))
		for k in Arena.BOSSES:
			if d.arena.get("stars") is Dictionary and d.arena.stars.has(k): data.arena.stars[k] = clampi(_num(d.arena.stars[k], 0), 0, 7)
			if d.arena.get("times") is Dictionary and d.arena.times.get(k) is float and d.arena.times[k] > 0.0: data.arena.times[k] = d.arena.times[k]
	# what the unlock show has already celebrated (an older save: all that is open), and purchases the shop still works on
	if d.get("seen") is Array:
		for o in d.seen: if o is String and (Worlds.has_world(o) or Outfits.has(o)) and not o in data.seen: data.seen.append(o)
	else:
		for w in Worlds.WORLDS: if Worlds.is_free(w.id) and Worlds.can_enter(w.id) and not w.id in data.seen: data.seen.append(w.id)
		for o in data.outfits: if not o in data.seen: data.seen.append(o)
	if d.get("waiting") is Array:
		for o in d.waiting: if o is String and o in Worlds.product_ids() and not o in data.waiting: data.waiting.append(o)

const MOVED := {"pulau": {"3": "4"}, "gunung": {"2": "3", "3": "4"}}      # a new level was put before these
func _record(w: Dictionary) -> Dictionary: return {"done": w.get("done") is bool and w.done, "treasures": clampi(_num(w.get("treasures"), 0), 0, 7), "coins": maxi(0, _num(w.get("coins"), 0)), "paid": maxi(0, _num(w.get("paid"), _num(w.get("coins"), 0)))}
func _num(v, fallback: int) -> int: return int(v) if (v is float or v is int) else fallback

func store() -> void:
	changed.emit()
	if not enabled: return
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)  # write beside, then swap: a crash never leaves half a save
	if f == null: return
	f.store_string(JSON.stringify(data)); f.close()
	DirAccess.rename_absolute(path + ".tmp", path)

const EMPTY := {"done": false, "treasures": 0, "coins": 0, "paid": 0}
func level(id: String, n: int) -> Dictionary:
	return data.worlds[id].levels.get(str(n), EMPTY) if data.worlds.has(id) else EMPTY
func level_done(id: String, n: int) -> bool: return level(id, n).done
func is_done(id: String) -> bool:                              # the whole world
	var many: int = Worlds.get_world_info(id).get("levels", 0)
	for n in many: if not level_done(id, n + 1): return false
	return many > 0
func started(id: String) -> bool:                              # at least one level finished
	if data.worlds.has(id): for n in data.worlds[id].levels: if data.worlds[id].levels[n].done: return true
	return false
func _write(id: String, n: int, w: Dictionary) -> void:
	if not data.worlds.has(id): data.worlds[id] = {"levels": {}}
	data.worlds[id].levels[str(n)] = w
func earn(coins: int) -> void: data.coins += coins; data.stats.earned += coins
func count(what: String) -> void: data.stats[what] += 1; Daily.note(what)               # stored with the next save
## COINS. A level pays each coin once: `paid` remembers the best run that was paid out, so leaving, losing or starting
## again never pays the same coins twice. A finished level that is played again pays half of that run, and a treasure or
## a boss pays its bonus only the first time.
func bank(id: String, n: int, coins: int) -> int:                      # left or lost: only coins beyond the best run
	var w := level(id, n).duplicate(); var got := maxi(0, coins - int(w.get("paid", 0)))
	if got > 0: w.paid = coins; earn(got); _write(id, n, w)
	store(); return got
## `before` = coins this same run was already paid when it was lost and then continued: they are not paid again.
func finish(id: String, n: int, coins: int, treasures: int, bonus := 0, before := 0) -> int:
	var w := level(id, n).duplicate(); var again: bool = w.done
	var got := maxi(0, coins - int(w.get("paid", 0))) + 10 * count_bits(treasures & ~int(w.treasures))
	if again: got = maxi(got, coins / 2 - before + 10 * count_bits(treasures & ~int(w.treasures)))
	else: got += bonus
	w.done = true; w.treasures = int(w.treasures) | treasures; w.coins = maxi(int(w.coins), coins); w.paid = maxi(int(w.get("paid", 0)), coins)
	_write(id, n, w); earn(got); Daily.note("level"); store(); return got
## The slides keep the same rule: a coin is paid once, a finished ride that is played again pays half.
func ride(id: String) -> Dictionary: return data.rides.get(id, {"best": 0, "medal": 0, "treasures": 0, "paid": 0})
func bank_ride(id: String, coins: int) -> int:
	var w := ride(id).duplicate(); var got := maxi(0, coins - int(w.paid))
	if got > 0: w.paid = coins; earn(got); data.rides[id] = w
	store(); return got
func finish_ride(id: String, coins: int, treasures: int, score: int, medal: int, before := 0) -> int:
	var w := ride(id).duplicate(); var extra := 10 * count_bits(treasures & ~int(w.treasures)) + 20 * maxi(0, medal - int(w.medal))
	var got := maxi(maxi(0, coins - int(w.paid)), coins / 2 - before if int(w.medal) > 0 else 0) + extra
	data.rides[id] = {"best": maxi(int(w.best), score), "medal": maxi(int(w.medal), medal), "treasures": int(w.treasures) | treasures, "paid": maxi(int(w.paid), coins)}
	earn(got); Daily.note("maze" if MazeData.MAZES.has(id) else ("slide" if RideData.RIDES.has(id) else "")); store(); return got
## Boss fights: a few coins each time, more for a new record or a new star.
func rush_round(beaten: int) -> int:
	var got := 5 + (10 if beaten > int(data.arena.rush) else 0)
	data.arena.rush = maxi(data.arena.rush, beaten); earn(got); store(); return got
func duel(kind: String, stars: int, time: float) -> int:
	var old: int = data.arena.stars.get(kind, 0); var got := 5 + 20 * count_bits(stars & ~old)
	data.arena.stars[kind] = old | stars; data.arena.times[kind] = minf(time, data.arena.times.get(kind, INF)); earn(got); store(); return got
## Time Attack: keeps the best time and pays 20 coins for every medal that is new.
func timed(id: String, time: float) -> int:
	var old := TimeAttack.medal(id, data.times.get(id, INF)); var got := 20 * maxi(0, TimeAttack.medal(id, time) - old)
	data.times[id] = minf(time, data.times.get(id, INF)); earn(got); store(); return got
## Coins from an ad: they fill the purse, but do not count as collected for the goals.
func gift(coins: int) -> void: data.coins += coins
## With coins. The paid ones (price -1) never come this way.
func buy_outfit(o: String) -> bool:
	if not Outfits.has(o) or o in data.outfits or Outfits.price(o) < 0 or data.coins < Outfits.price(o): return false
	data.coins -= Outfits.price(o); data.outfits.append(o); data.wear = o; data.skin = ""; store(); return true
func wear(o: String) -> void:
	if o in data.outfits or Outfits.has(o) and Outfits.owns(o): data.wear = o; data.skin = ""; store()
func wear_skin(o: String) -> void:                             # a premium skin: only when the shop has confirmed it
	if Outfits.PREMIUM.has(o) and Outfits.owns(o): data.skin = o; store()
func buy_hat(o: String) -> bool:
	if not Outfits.HATS.has(o) or o in data.hats or Outfits.HATS[o] < 0 or data.coins < Outfits.HATS[o]: return false
	data.coins -= Outfits.HATS[o]; data.hats.append(o); data.hat = o; store(); return true
func put_hat(o: String) -> void:                               # "" = no hat
	if o == "" or o in data.hats or Outfits.HATS.has(o) and Outfits.owns(o): data.hat = o; store()
static func count_bits(n: int) -> int: return (n & 1) + ((n >> 1) & 1) + ((n >> 2) & 1)
## finishing a level = 70 %, each of its 3 hidden treasures = 10 %; a world = the average of its levels
func level_percent(id: String, n: int) -> int: return (70 if level_done(id, n) else 0) + 10 * count_bits(int(level(id, n).treasures))
func percent(id: String) -> int:
	var many: int = Worlds.get_world_info(id).get("levels", 0); var sum := 0
	for n in many: sum += level_percent(id, n + 1)
	return sum / many if many > 0 else 0
