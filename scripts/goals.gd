class_name Goals
## Achievements. Each pays once: coins or a skin. Progress is read from the save, so older players get theirs at once.
const LIST := {
	"g_world": {"need": 1, "coins": 50}, "g_clean": {"need": 1, "coins": 50}, "g_music": {"need": 25, "coins": 50}, "g_chest": {"need": 9, "coins": 100},
	"g_coins": {"need": 1000, "coins": 100}, "g_stomp": {"need": 50, "skin": "harimau"}, "g_durian": {"need": 1, "skin": "rajadurian"}, "g_hunter": {"need": 27, "skin": "pemburu"},
	"g_crab": {"need": 1, "coins": 100}, "g_giant": {"need": 1, "coins": 100},
	"g_rush": {"need": 3, "coins": 100}, "g_daily": {"need": 7, "coins": 100}}
static func progress(id: String) -> int:
	match id:
		"g_world": return int(Save.is_done("kampung"))
		"g_clean": return Save.data.stats.clean
		"g_music": return Save.data.stats.music
		"g_stomp": return Save.data.stats.stomps
		"g_coins": return Save.data.stats.earned
		"g_durian": return int(Save.level_done("hutan", 3))
		"g_rush": return Save.data.arena.rush
		"g_daily": return Save.data.daily.total
		"g_crab": return int(Save.level_done("pulau", 4))
		"g_giant": return int(Save.level_done("gunung", 4))
	var sum := 0                                                   # treasures found; the hunter needs all of the free worlds
	for w in Save.data.worlds: if id == "g_chest" or Worlds.is_free(w):
		for n in Save.data.worlds[w].levels: sum += Save.count_bits(int(Save.data.worlds[w].levels[n].treasures))
	return sum
static func done(id: String) -> bool: return id in Save.data.goals
## Pays every goal that has just been reached and returns their names.
static func check() -> Array:
	var fresh: Array = []
	for id in LIST:
		if done(id) or progress(id) < LIST[id].need: continue
		Save.data.goals.append(id); fresh.append(id); Save.data.coins += int(LIST[id].get("coins", 0))
		var s: String = LIST[id].get("skin", "")
		if s != "" and not s in Save.data.outfits: Save.data.outfits.append(s)
	if not fresh.is_empty(): Save.store()
	return fresh
static func of_skin(skin: String) -> String:
	for id in LIST: if LIST[id].get("skin", "") == skin: return id
	return ""
