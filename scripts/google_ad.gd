extends Node
## Google's rewarded ads for ads.gd: always asked for as "made for children" (rating G, no personal ads, no ad ID, so no
## consent question either). This project knows only Google's TEST numbers. Loads one ad in the background, never shows one.
signal closed(earned: bool)
signal came                             # an ad is ready
const AGAIN := [10.0, 20.0, 40.0, 60.0]  # seconds between tries without internet
const OLD := 3300.0                      # Google's ads are valid for an hour
const LOST := 8.0                        # tapped, but no ad appeared: give the game back
var google: Node
var state := ""                          # "" idle, "load", "ready", "open", "show"
var clock := 0.0
var fails := 0
var earned := false
var sheet: CanvasLayer
func _init(plugin: Node = null) -> void: google = plugin
func _ready() -> void:
	if google == null: google = load("res://addons/AdmobPlugin/Admob.gd").new()
	google.is_real = false; google.child_directed = 1; google.max_ad_content_rating = 0; google.personalization_state = 2; google.first_party_id_enabled = false
	google.initialization_completed.connect(func(_s): fetch())
	google.rewarded_ad_loaded.connect(func(_a, _b): if state == "load": state = "ready"; clock = 0.0; fails = 0; came.emit())
	google.rewarded_ad_failed_to_load.connect(func(_a, _b): failed())
	google.rewarded_ad_showed_full_screen_content.connect(func(_a): if state == "open": state = "show")
	google.rewarded_ad_user_earned_reward.connect(func(_a, _b): earned = state in ["open", "show"])
	google.rewarded_ad_dismissed_full_screen_content.connect(func(_a): end())
	google.rewarded_ad_failed_to_show_full_screen_content.connect(func(_a, _b): earned = false; end())
	add_child(google)
func has_ad() -> bool: return state == "ready" and clock < OLD
func show_ad() -> void:
	state = "open"; clock = 0.0; earned = false; cover(true)
	for i in 3: await get_tree().process_frame                             # the black must be on the screen first: behind the ad the game draws no more
	if state == "open": google.show_rewarded_ad()
## Google's ad leaves the strip beside a phone's camera hole free. Without this the game could be seen there.
func cover(on: bool) -> void:
	if sheet != null: sheet.queue_free(); sheet = null
	if not on: return
	sheet = CanvasLayer.new(); sheet.layer = 120; add_child(sheet)
	var c := ColorRect.new(); c.color = Color.BLACK; c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); sheet.add_child(c)
func fetch() -> void: state = "load"; clock = 0.0; google.load_rewarded_ad()
func failed() -> void:
	if state == "load": state = ""; clock = 0.0; fails += 1
func end() -> void:
	if state != "open" and state != "show": return
	state = ""; clock = 100.0; cover(false); closed.emit(earned)
func _process(delta: float) -> void:
	clock += delta
	match state:
		"load": if clock > 60.0: failed()
		"ready": if clock > OLD: google.remove_rewarded_ad(); fetch()
		"open": if clock > LOST: google.remove_rewarded_ad(); earned = false; end()
		"": 
			# nothing goes to Google before the first finished level
			if not Ads.playing_started() or clock < (0.0 if fails == 0 else AGAIN[mini(fails, 4) - 1]): return
			if google.is_initialization_completed: fetch()
			else: state = "load"; clock = 0.0; google.initialize()
