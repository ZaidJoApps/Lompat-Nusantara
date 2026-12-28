class_name Daily
## One small task a day and a card with 7 stamps. A missed day costs nothing: the stamps stay. The day comes from the
## phone; a clock that is set back brings no new task.
const NEED := {"coins": 60, "stomps": 10, "clean": 1, "level": 2, "chest": 2, "slide": 1, "maze": 1, "music": 3, "boss": 1}
const PAY := 50
const CARD := 7
const CARD_PAY := 150                    # on top, for the seventh stamp
static var on := not ("--no-save" in OS.get_cmdline_user_args())     # tests count coins; they switch it on themselves
static func task(day := Ads.today()) -> Dictionary:
	var q: Dictionary = Save.data.daily
	if day > int(q.day) or not NEED.has(q.id):
		var list := NEED.keys().filter(func(k): return k != "boss" or not Arena.order().is_empty())
		q.id = list[(day * 7) % list.size()]; q.have = 0; q.paid = false
	q.day = day
	return q
static func stamps() -> int: var q := task(); return 0 if q.total == 0 else ((int(q.total) - 1) % CARD + 1 if q.paid else int(q.total) % CARD)
static func note(what: String, n := 1) -> void:
	if not on: return
	var q := task()
	if q.paid or q.id != what: return
	q.have += n
	if q.have < NEED[what]: return
	q.paid = true; q.total += 1
	var pay := PAY + (CARD_PAY if int(q.total) % CARD == 0 else 0)
	Save.earn(pay); Save.store(); Sfx.play("chest"); Game.toast(Loc.t("d_done") % pay)
