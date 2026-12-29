extends Control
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
	var play := big("adventure", "yellow", "gem", start, next_text())
	var games := big("rides", "green", "angklung", func(): Game.games_back = Game.show_menu; Game.show_rides(), Loc.t("games_d")); UiKit.dot(games)
	for b in [play, games, big("shop", "red", "chest", func(): Game.show_shop(), Loc.t("shop_line"))]: v.add_child(b)
	var small := HBoxContainer.new(); small.alignment = BoxContainer.ALIGNMENT_CENTER; small.add_theme_constant_override("separation", 12); v.add_child(small)
	small.add_child(UiKit.button(Loc.t("settings"), "teal", func(): UiKit.settings(self, build), 22, 220))
	if not OS.has_feature("mobile"): small.add_child(UiKit.button(Loc.t("quit"), "grey", func(): Game.quit(), 22, 150))
	play.grab_focus()
	var coins := HBoxContainer.new(); coins.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); coins.offset_left = -190; coins.offset_top = 18; coins.offset_right = -24
	coins.alignment = BoxContainer.ALIGNMENT_END; coins.add_child(UiKit.icon("ui/coin", 44)); coins.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(coins)

## One of the three big ones: a picture, the word, and a line that says what is behind it.
func big(key: String, look: String, art: String, call: Callable, line: String) -> Button:
	var b := UiKit.button("", look, call, 34, 440); b.name = "Big_" + key; b.custom_minimum_size.y = 104; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row := HBoxContainer.new(); row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); row.offset_left = 20; row.offset_right = -12; row.offset_bottom = -6; row.add_theme_constant_override("separation", 18); row.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(row)
	var pic := UiKit.icon("ui/" + art, 74); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(pic)
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", -4); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(v)
	v.add_child(UiKit.label(Loc.t(key), 34, Color.WHITE, 9)); v.add_child(UiKit.label(line, 18, Color("fff3d6"), 6))
	return b

## The first world that is open and not finished yet; "" = everything done.
func next_world() -> String:
	for w in Worlds.WORLDS: if Worlds.can_enter(w.id) and not Save.is_done(w.id): return w.id
	return ""
func next_text() -> String:
	var w := next_world()
	return Loc.t("adventure_d") if w == "" else "%s, Level %d" % [Loc.t(w), Worlds.next_level(w)]
## ADVENTURE = a new player goes straight into the first level, later the map opens at the next level.
func start() -> void:
	if Ads.playing_started(): Game.show_map(next_world())
	else: Game.play("kampung", 1)

func _process(delta: float) -> void:
	clock += delta
	if is_instance_valid(logo): logo.pivot_offset = logo.size / 2; logo.rotation = sin(clock * 1.3) * 0.018; logo.scale = Vector2.ONE * (1.0 + 0.012 * sin(clock * 2.1))
func go_back() -> void: Game.quit()
