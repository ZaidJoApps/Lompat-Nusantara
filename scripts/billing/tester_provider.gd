class_name TesterProvider extends BillingProvider
## TEST BUILDS ONLY: opens the premium worlds so that they can be played before they exist in Google Play. It sells
## nothing and shows no payment. Worlds uses it only in a debug build exported with the feature "premium_test"
## (export preset "Android Debug"); a release build can never reach it.
static func allowed() -> bool: return OS.is_debug_build() and OS.has_feature("premium_test")
func start(_ids: PackedStringArray) -> void: purchases_verified.emit(PackedStringArray([Worlds.BUNDLE]))
