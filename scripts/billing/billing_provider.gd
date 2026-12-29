class_name BillingProvider extends Node
## The shop behind Worlds. This base class is the "no shop" version (PC, or a build without Google Play Billing):
## nothing can be bought and nothing is ever unlocked. Real shops extend it (google_play_provider.gd).
signal purchases_verified(products: PackedStringArray)     # the shop's full list of paid products: the only source of ownership
signal purchase_result(product: String, result: String)    # ok / pending / cancel / error / unavailable
signal restore_done(found: bool, answered: bool)
signal prices_changed
func start(_products: PackedStringArray) -> void: pass
func keeps_receipts() -> bool: return false              # true = a real shop whose confirmed answer may be remembered
func available() -> bool: return false                   # the shop is there and has answered
func sells(_product: String) -> bool: return available()  # this product exists in the shop
func price(_product: String) -> String: return ""
func buy(product: String) -> void: purchase_result.emit.call_deferred(product, "unavailable")
func restore() -> void: restore_done.emit.call_deferred(false, false)
