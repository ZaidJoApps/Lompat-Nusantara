class_name TesterProvider extends BillingProvider
## TEST BUILDS ONLY: opens the premium worlds and skins so that they can be played before they exist in Google Play. It sells
## nothing and shows no payment. Worlds uses it only in a debug build exported with the feature "premium_test"
## (export preset "Android Debug"); a release build can never reach it.
static func allowed() -> bool: return OS.is_debug_build() and (OS.has_feature("premium_test") or "--tester" in OS.get_cmdline_user_args())
var ids := PackedStringArray()
var open := true
func start(all: PackedStringArray) -> void: ids = all; purchases_verified.emit(ids)
## Everything paid open, or closed as a player sees it who has bought nothing.
func turn() -> void: open = not open; purchases_verified.emit(ids if open else PackedStringArray())
static func button() -> Button:
	var t := Worlds.provider as TesterProvider; var b := UiKit.button(Loc.t("tester_open" if t == null or t.open else "tester_closed"), "teal", func(): if t != null: t.turn.call_deferred(), 17, 560)
	b.name = "Tester"; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.custom_minimum_size.y = 36; return b
