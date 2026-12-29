extends BillingProvider
## Google Play Billing through the GodotGooglePlayBilling plugin (addons/GodotGooglePlayBilling). Used only on an
## Android build that contains the plugin. Real products must first exist in Play Console.
const CLIENT := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
const RETRY := 15.0
const RESTORE_WAIT := 12.0
var client: Node
var products := PackedStringArray()
var details := {}
var prices := {}
var paid := {}
var buying := ""
var restoring := 0.0
var retry := 0.0
var answered := false                                      # Google Play has told us what is on sale
var asking := false                                       # 'already owned': waiting for the list of purchases

static func supported() -> bool: return Engine.has_singleton("GodotGooglePlayBilling") and ResourceLoader.exists(CLIENT)

func start(ids: PackedStringArray) -> void:
	products = ids
	if client == null: client = load(CLIENT).new()                # a test brings its own
	add_child(client)
	client.connected.connect(_on_connected)
	client.disconnected.connect(func(): retry = RETRY; prices_changed.emit())
	client.connect_error.connect(func(_c, _m): retry = RETRY; _end_restore(false))
	client.query_product_details_response.connect(_on_details)
	client.query_purchases_response.connect(_on_purchases)
	client.on_purchase_updated.connect(_on_updated)
	_connect()

func _connect() -> void:
	if client.get_connection_state() in [0, 3]: client.start_connection()
func keeps_receipts() -> bool: return true
func available() -> bool: return client != null and client.is_ready() and answered
func sells(product: String) -> bool: return available() and details.has(product) and price(product) != ""
func price(product: String) -> String: return prices.get(product, "")

func buy(product: String) -> void:
	if buying != "": return
	if not client.is_ready() or not details.has(product):
		_connect(); purchase_result.emit.call_deferred(product, "error"); return
	buying = product
	var code := int(client.purchase(product).get("response_code", 0))
	if code == 7: asking = true; client.query_purchases(0)                       # already owned: the answer to this decides
	elif code != 0: _answer("error")

func restore() -> void:
	restoring = RESTORE_WAIT
	if client.is_ready(): client.query_purchases(0)
	else: _connect()
## Back in the game: a payment may have been finished, or given back, outside of it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and client != null and buying == "" and client.is_ready(): client.query_purchases(0)

func _process(delta: float) -> void:
	if restoring > 0.0:
		restoring -= delta
		if restoring <= 0.0: restore_done.emit(false, false)
	if retry > 0.0:
		retry -= delta
		if retry <= 0.0:
			if client.is_ready(): _on_connected()
			else: _connect()

func _end_restore(answered: bool) -> void:
	if restoring > 0.0: restoring = 0.0; restore_done.emit(not paid.is_empty(), answered)
func _answer(result: String) -> void:
	var p := buying
	buying = ""
	if p != "": purchase_result.emit(p, result)

func _on_connected() -> void:
	client.query_product_details(products, 0)
	client.query_purchases(0)

func _on_details(r: Dictionary) -> void:
	if int(r.get("response_code", -1)) != 0: retry = RETRY; return
	answered = true; details.clear(); prices.clear()
	for d in r.get("product_details", []):
		var id := str(d.get("product_id", ""))
		if not id in products: continue
		details[id] = true
		var offers: Array = d.get("one_time_purchase_offer_details_list", [])
		if not offers.is_empty(): prices[id] = str(offers[0].get("formatted_price", ""))
	prices_changed.emit()

func _accept(p: Dictionary) -> void:                             # only state 1 = PURCHASED; 2 = PENDING unlocks nothing
	for id in p.get("product_ids", []):
		if str(id) in products: paid[str(id)] = true
	if not bool(p.get("is_acknowledged", false)): client.acknowledge_purchase(str(p.get("purchase_token", "")))

func _on_purchases(r: Dictionary) -> void:
	if int(r.get("response_code", -1)) != 0: _end_restore(false); _asked("error"); return
	paid.clear()                                                   # a refunded product is no longer in the list
	for p in r.get("purchases", []):
		if int(p.get("purchase_state", 0)) == 1: _accept(p)
	purchases_verified.emit(PackedStringArray(paid.keys()))
	_end_restore(true)
	if buying in paid: asking = false; _answer("ok")
	else: _asked("error")
func _asked(result: String) -> void: if asking: asking = false; _answer(result)

func _on_updated(r: Dictionary) -> void:
	var code := int(r.get("response_code", -1))
	if code == 0:
		for p in r.get("purchases", []):
			var state := int(p.get("purchase_state", 0))
			if state == 1: _accept(p)
			if buying in p.get("product_ids", []): 
				if state == 1: purchases_verified.emit(PackedStringArray(paid.keys())); _answer("ok")
				elif state == 2: _answer("pending")
	elif code == 1: _answer("cancel")
	elif code == 7: asking = true; client.query_purchases(0)
	else: _answer("error")
