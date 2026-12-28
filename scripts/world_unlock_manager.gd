extends Node
## WORLD UNLOCK MANAGER (autoload "Worlds"): the one place that knows which worlds exist, which are free, which are
## premium, and who may enter. Add a premium world = add one entry to WORLDS (and its product id in Play Console).
## OWNERSHIP comes only from the billing provider's verified answer and lives in memory: a save file can never
## unlock a premium world. The provider is asked on every start and on RESTORE.
signal ownership_changed
signal purchase_finished(product: String, result: String)      # ok / pending / cancel / error / unavailable
signal restore_finished(found: bool, answered: bool)
const BUNDLE := "lompat_nusantara_full_bundle"
## levels = how many playable levels exist. A world with 0 levels is shown as COMING SOON and cannot be bought.
const WORLDS := [
	{"id": "kampung", "premium": false, "levels": 3, "needs": "", "product": ""},
	{"id": "pasar", "premium": false, "levels": 3, "needs": "kampung", "product": ""},
	{"id": "hutan", "premium": false, "levels": 3, "needs": "pasar", "product": ""},
	{"id": "pulau", "premium": true, "levels": 3, "needs": "", "product": "lompat_pulau_legenda"},
	{"id": "gunung", "premium": true, "levels": 3, "needs": "", "product": "lompat_gunung_membara"},
]
const GOOGLE := preload("res://scripts/billing/google_play_provider.gd")
var provider: BillingProvider
var owned := {}                    # product id -> true, only from a verified provider answer

func _ready() -> void:
	set_provider(TesterProvider.new() if TesterProvider.allowed() else (GOOGLE.new() if GOOGLE.supported() else BillingProvider.new()))

func set_provider(p: BillingProvider) -> void:
	if provider != null: provider.queue_free()
	provider = p
	owned.clear()
	add_child(p)
	p.purchases_verified.connect(_on_verified)
	p.purchase_result.connect(func(product, result): purchase_finished.emit(product, result))
	p.restore_done.connect(func(found, answered): restore_finished.emit(found, answered))
	p.prices_changed.connect(func(): ownership_changed.emit())
	p.start(product_ids())

func product_ids() -> PackedStringArray:
	var ids := PackedStringArray([BUNDLE])
	for w in WORLDS:
		if w.product != "": ids.append(w.product)
	return ids

func get_world_info(id: String) -> Dictionary:
	for w in WORLDS:
		if w.id == id: return w
	return {}
func has_world(id: String) -> bool: return not get_world_info(id).is_empty()
func is_free(id: String) -> bool: return has_world(id) and not get_world_info(id).premium
func is_premium(id: String) -> bool: return has_world(id) and get_world_info(id).premium
func is_owned(id: String) -> bool:
	if is_free(id): return true
	return is_premium(id) and (owned.has(get_world_info(id).product) or owned.has(BUNDLE))
func is_ready_to_play(id: String) -> bool: return has_world(id) and get_world_info(id).levels > 0
## The access check used before every level launch.
func can_enter(id: String, level := 1) -> bool:
	if not is_ready_to_play(id) or not is_owned(id) or level < 1 or level > get_world_info(id).levels: return false
	if level > 1: return can_enter(id) and (Save.level_done(id, level - 1) or Save.level_done(id, level))
	var needs: String = get_world_info(id).needs
	return needs == "" or Save.is_done(needs) or Save.started(id)      # a world that was open once stays open
## The first open level that is not finished yet (all finished: the last one).
func next_level(id: String) -> int:
	for n in get_world_info(id).levels: if can_enter(id, n + 1) and not Save.level_done(id, n + 1): return n + 1
	return maxi(1, get_world_info(id).levels)

func can_buy(id: String) -> bool: return is_premium(id) and is_ready_to_play(id) and not is_owned(id) and provider.available()
func can_buy_bundle() -> bool:
	for w in WORLDS:
		if w.premium and w.levels == 0: return false               # never sell a bundle with an unfinished world
	return provider.available() and not owned.has(BUNDLE)
## Is there a real shop on this device? (Without one a premium world is only shown as COMING SOON.)
func has_shop() -> bool: return provider.available() or GOOGLE.supported()
func price(product: String) -> String: return provider.price(product)
func buy(id: String) -> void:
	if can_buy(id): provider.buy(get_world_info(id).product)
	else: purchase_finished.emit.call_deferred(get_world_info(id).get("product", ""), "unavailable")
func buy_bundle() -> void:
	if can_buy_bundle(): provider.buy(BUNDLE)
	else: purchase_finished.emit.call_deferred(BUNDLE, "unavailable")
func restore() -> void: provider.restore()

func _on_verified(products: PackedStringArray) -> void:
	owned.clear()
	for p in products:
		if p in product_ids(): owned[p] = true
	ownership_changed.emit()
