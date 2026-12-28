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
	logo = UiKit.icon("ui/logo", 250); logo.custom_minimum_size = Vector2(480, 232)
	v.add_child(logo)
	var play := UiKit.button(Loc.t("play"), "yellow", start, 40, 340)
	for b in [play, UiKit.button(Loc.t("worlds"), "green", func(): Game.show_map(), 28, 340), UiKit.button(Loc.t("shop"), "red", func(): Game.show_shop(), 28, 340), UiKit.button(Loc.t("settings"), "teal", func(): UiKit.settings(self, build), 28, 340)]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(b)
	if not OS.has_feature("mobile"):
		var q := UiKit.button(Loc.t("quit"), "grey", func(): Game.quit(), 20, 180); q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(q)
	play.grab_focus()
	var coins := HBoxContainer.new(); coins.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); coins.offset_left = -190; coins.offset_top = 18; coins.offset_right = -24
	coins.alignment = BoxContainer.ALIGNMENT_END; coins.add_child(UiKit.icon("ui/coin", 44)); coins.add_child(UiKit.label(str(int(Save.data.coins)), 30)); add_child(coins)

## PLAY = straight into the first free world that is not finished yet; everything done = the map.
func start() -> void:
	for w in Worlds.WORLDS:
		if Worlds.can_enter(w.id) and not Save.is_done(w.id): Game.play(w.id, Worlds.next_level(w.id)); return
	Game.show_map()

func _process(delta: float) -> void:
	clock += delta
	if is_instance_valid(logo): logo.pivot_offset = logo.size / 2; logo.rotation = sin(clock * 1.3) * 0.018; logo.scale = Vector2.ONE * (1.0 + 0.012 * sin(clock * 2.1))
func go_back() -> void: Game.quit()
