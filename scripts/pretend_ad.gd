extends Node
## Stands in for a real ad on the computer: 5 seconds, then CLOSE gives the reward. Closing earlier gives nothing.
signal closed(earned: bool)
var seconds := 5.0
var left := 0.0
var sheet: CanvasLayer
var words: Label
var shut: Button
func has_ad() -> bool: return true
func show_ad() -> void:
	left = seconds; sheet = CanvasLayer.new(); sheet.layer = 120; add_child(sheet)
	var c := ColorRect.new(); c.color = Color("1b2233"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); sheet.add_child(c)
	var m := CenterContainer.new(); m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 18); m.add_child(v)
	for q in [[Loc.t("ad_test"), 44, Color("ffd95e")], [Loc.t("ad_test_d"), 22, Color.WHITE], ["", 30, Color.WHITE]]: words = UiKit.label(q[0], q[1], q[2], 6); words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(words)
	shut = UiKit.button("X", "grey", end, 26, 80); shut.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); shut.offset_left = -110; shut.offset_right = -24; shut.offset_top = 20; shut.offset_bottom = 78; c.add_child(shut); shut.focus_mode = Control.FOCUS_NONE; _process(0.0)
func end() -> void:
	if sheet == null: return
	var earned := left <= 0.0; sheet.queue_free(); sheet = null; closed.emit(earned)
func _process(delta: float) -> void:
	if sheet == null: return
	left = maxf(0.0, left - delta); words.text = Loc.t("ad_left") % ceili(left) if left > 0.0 else Loc.t("ad_ready")
func _input(e: InputEvent) -> void:                                      # keys do not reach the page behind the ad
	if sheet == null or not (e is InputEventKey or e is InputEventJoypadButton): return
	get_viewport().set_input_as_handled(); if e.is_action_pressed("pause") or e.is_action_pressed("ui_accept") and left <= 0.0: end()
