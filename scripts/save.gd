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
	return {"version": 2, "coins": 0, "worlds": {}, "outfits": ["merah"], "wear": "merah", "hats": [], "hat": "",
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
					if w.levels[n] is Dictionary and str(n) in ["1", "2", "3"]: levels[str(n)] = _record(w.levels[n])
			elif w.has("done"): levels["3" if id == "hutan" else "1"] = _record(w)      # version 1 had one level per world
			if not levels.is_empty(): data.worlds[str(id)] = {"levels": levels}
	if d.get("outfits") is Array:
		for o in d.outfits: if o is String and Outfits.has(o) and not o in data.outfits: data.outfits.append(o)
	if d.get("wear") is String and d.wear in data.outfits: data.wear = d.wear
	if d.get("hats") is Array:
		for o in d.hats: if o is String and Outfits.HATS.has(o) and not o in data.hats: data.hats.append(o)
	if d.get("hat") is String and d.hat in data.hats: data.hat = d.hat
	if d.get("settings") is Dictionary:
		for k in ["music", "sfx"]:
			if d.settings.get(k) is float: data.settings[k] = clampf(d.settings[k], 0, 1)
		if d.settings.get("lang") is String and d.settings.lang in ["id", "en"]: data.settings.lang = d.settings.lang

func _record(w: Dictionary) -> Dictionary: return {"done": w.get("done") is bool and w.done, "treasures": clampi(_num(w.get("treasures"), 0), 0, 7), "coins": maxi(0, _num(w.get("coins"), 0))}
func _num(v, fallback: int) -> int: return int(v) if (v is float or v is int) else fallback

func store() -> void:
	changed.emit()
	if not enabled: return
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)  # write beside, then swap: a crash never leaves half a save
	if f == null: return
	f.store_string(JSON.stringify(data)); f.close()
	DirAccess.rename_absolute(path + ".tmp", path)

const EMPTY := {"done": false, "treasures": 0, "coins": 0}
func level(id: String, n: int) -> Dictionary:
	return data.worlds[id].levels.get(str(n), EMPTY) if data.worlds.has(id) else EMPTY
func level_done(id: String, n: int) -> bool: return level(id, n).done
func is_done(id: String) -> bool:                              # the whole world
	var many: int = Worlds.get_world_info(id).get("levels", 0)
	for n in many: if not level_done(id, n + 1): return false
	return many > 0
func started(id: String) -> bool: return data.worlds.has(id)
func bank(coins: int) -> void:
	if coins > 0: data.coins += coins; store()
func finish(id: String, n: int, coins: int, treasures: int) -> void:
	var w := level(id, n).duplicate()
	w.done = true; w.treasures = int(w.treasures) | treasures; w.coins = maxi(int(w.coins), coins)
	if not data.worlds.has(id): data.worlds[id] = {"levels": {}}
	data.worlds[id].levels[str(n)] = w
	data.coins += coins
	store()
## Coins only: outfits are never sold for real money.
func buy_outfit(o: String) -> bool:
	if not Outfits.has(o) or o in data.outfits or data.coins < Outfits.price(o): return false
	data.coins -= Outfits.price(o); data.outfits.append(o); data.wear = o; store(); return true
func wear(o: String) -> void:
	if o in data.outfits: data.wear = o; store()
func buy_hat(o: String) -> bool:
	if not Outfits.HATS.has(o) or o in data.hats or data.coins < Outfits.HATS[o]: return false
	data.coins -= Outfits.HATS[o]; data.hats.append(o); data.hat = o; store(); return true
func put_hat(o: String) -> void:                               # "" = no hat
	if o == "" or o in data.hats: data.hat = o; store()
static func count_bits(n: int) -> int: return (n & 1) + ((n >> 1) & 1) + ((n >> 2) & 1)
## finishing a level = 70 %, each of its 3 hidden treasures = 10 %; a world = the average of its levels
func level_percent(id: String, n: int) -> int: return (70 if level_done(id, n) else 0) + 10 * count_bits(int(level(id, n).treasures))
func percent(id: String) -> int:
	var many: int = Worlds.get_world_info(id).get("levels", 0); var sum := 0
	for n in many: sum += level_percent(id, n + 1)
	return sum / many if many > 0 else 0
