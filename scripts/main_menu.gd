extends Control
const WIDE := 380.0                 # all five buttons stand in one column
var logo: TextureRect
var clock := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sfx.song("menu")
	build()

func build() -> void:
	for c in get_children(): c.queue_free()
	add_child(UiKit.cover("ui/menu"))
	var v := VBoxContainer.new()
	v.anchor_top = 0.0; v.anchor_bottom = 1.0; v.offset_left = 60; v.offset_right = 540; v.offset_top = 14; v.offset_bottom = -14
	v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 9)
	add_child(v)
	logo = UiKit.icon("ui/logo", 230); logo.custom_minimum_size = Vector2(480, 216)
	v.add_child(logo)
	var play := big("adventure", "yellow", "gem", start)
	var games := big("rides", "green", "angklung", func(): Game.games_back = Game.show_menu; Game.show_rides()); UiKit.dot(games)
	for b in [play, games, big("shop", "red", "chest", func(): Game.show_shop())]: v.add_child(b)
	for q in [["settings", "teal", func(): UiKit.settings(self, build)], ["quit", "grey", func(): Game.quit()]]:
		var b: Button = UiKit.button(Loc.t(q[0]), q[1], q[2], 28, WIDE); b.custom_minimum_size.y = 62; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(b)
	play.grab_focus()
	var coins := HBoxContainer.new(); coins.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); coins.offset_left = -190; coins.offset_top = 18; coins.offset_right = -24
	coins.alignment = BoxContainer.ALIGNMENT_END; coins.add_child(UiKit.icon("ui/coin", 44)); coins.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(coins)

## One of the first three: a picture and the word.
func big(key: String, look: String, art: String, call: Callable) -> Button:
	var b := UiKit.button("", look, call, 34, WIDE); b.name = "Big_" + key; b.custom_minimum_size.y = 84; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row := HBoxContainer.new(); row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); row.offset_left = 20; row.offset_right = -12; row.offset_bottom = -6; row.add_theme_constant_override("separation", 16); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(row)
	var pic := UiKit.icon("ui/" + art, 60); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(pic)
	var word := UiKit.label(Loc.t(key), 32, Color.WHITE, 11); word.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(word)
	return b

## The first world that is open and not finished yet; "" = everything done.
func next_world() -> String:
	for w in Worlds.WORLDS: if Worlds.can_enter(w.id) and not Save.is_done(w.id): return w.id
	return ""
## ADVENTURE = a new player goes straight into the first level, later the map opens at the next level.
func start() -> void:
	if Ads.playing_started(): Game.show_map(next_world())
	else: Game.play("kampung", 1)

func _process(delta: float) -> void:
	clock += delta
	if is_instance_valid(logo): logo.pivot_offset = logo.size / 2; logo.rotation = sin(clock * 1.3) * 0.018; logo.scale = Vector2.ONE * (1.0 + 0.012 * sin(clock * 2.1))
func go_back() -> void: Game.quit()
