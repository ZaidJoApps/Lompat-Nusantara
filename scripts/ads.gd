extends Node
## Every rule about ads lives here. An ad starts ONLY when the player taps a WATCH AD button: never call watch() from
## anything else. No ad ready, no internet or a limit reached = no button (button() returns null).
## `source` shows the ads: a pretend ad on the PC and in tests; Google's come in step 2 of ADS_PLAN.md. A source has
## has_ad() -> bool, show_ad() and the signal closed(earned).
const DAY_LIMIT := 12
const SHOP_LIMIT := 3
const SHOP_COINS := 40
const DOUBLE_FROM := 10              # fewer coins are not worth an ad
var source: Node
var showing := false
var _was_paused := false
var _reward := Callable()
var _after := Callable()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if pretend(OS.is_debug_build(), OS.has_feature("mobile")): use(preload("res://scripts/pretend_ad.gd").new())
## The pretend ad pays without a real ad, so it exists only in debug runs on a computer.
static func pretend(debug: bool, mobile: bool) -> bool: return debug and not mobile
func use(s: Node) -> void:
	if source != null: source.queue_free()
	source = s
	if s != null: add_child(s); s.closed.connect(_closed)

## Limits, kept in the save: {day, all, shop}. A clock that is set back keeps today's numbers.
static func today() -> int: return int(Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system()) / 86400)
func counts(day := today()) -> Dictionary:
	var c: Dictionary = Save.data.ads
	if day > int(c.day): c.all = 0; c.shop = 0
	c.day = day
	return c
func can(place: String) -> bool:
	if showing or source == null or not source.has_ad(): return false
	if not Worlds.WORLDS.any(func(w): return Save.started(w.id)): return false      # first let them play
	var c := counts()
	return int(c.all) < DAY_LIMIT and (place != "shop" or int(c.shop) < SHOP_LIMIT)

## `reward` runs once and only for an ad that was watched; `after` runs always, with true or false.
func watch(place: String, reward: Callable, after := Callable()) -> bool:
	if not can(place): return false
	showing = true; _was_paused = get_tree().paused; get_tree().paused = true; AudioServer.set_bus_mute(0, true)
	_reward = _pay.bind(place, reward); _after = after
	source.show_ad(); return true
func _pay(place: String, reward: Callable) -> void:
	var c := counts(); c.all += 1
	if place == "shop": c.shop += 1
	if reward.is_valid(): reward.call()
	Save.store()
func _closed(earned: bool) -> void:
	if not showing: return                                             # a second answer to the same ad pays nothing
	showing = false; get_tree().paused = _was_paused; AudioServer.set_bus_mute(0, false)
	var r := _reward; var a := _after; _reward = Callable(); _after = Callable()
	if earned: r.call()
	if a.is_valid(): a.call(earned)

## The only way to an ad: a yellow button that says what the player gets, or null.
func button(place: String, text: String, reward: Callable, size := 22, wide := 340.0) -> Button:
	if not can(place): return null
	var b := UiKit.button(text, "yellow", Callable(), size, wide); b.name = "Ad_" + place
	b.icon = preload("res://assets/ui/watch.png"); b.add_theme_constant_override("icon_max_width", int(size * 1.5))
	b.pressed.connect(func(): Sfx.play("click"); watch(place, reward, func(earned: bool): if not earned and is_instance_valid(b): b.visible = can(place)))
	return b
