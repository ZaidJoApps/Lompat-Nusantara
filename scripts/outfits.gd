class_name Outfits
## Bimo's clothes: the painted shirt, headband and shorts get other colours (chars/bimo_mask.png marks them), the
## shading of the painting stays. The plain ones are bought with collected coins.
const LIST := {
	"merah": {"price": 0, "shirt": Color("d63a2e"), "shorts": Color("e9dcb4")},
	"laut": {"price": 300, "shirt": Color("2388d8"), "shorts": Color("f0ece0")},
	"padi": {"price": 300, "shirt": Color("4fae3a"), "shorts": Color("8a6238")},
	"kunyit": {"price": 500, "shirt": Color("f2a416"), "shorts": Color("31567c")},
	"manggis": {"price": 500, "shirt": Color("8b3fae"), "shorts": Color("dfe6c8")},
	"malam": {"price": 800, "shirt": Color("343a52"), "shorts": Color("c23a34")},
	"kelapa": {"price": 800, "shirt": Color("f3eedf"), "shorts": Color("3b9c8c")},
	"emas": {"price": 1500, "shirt": Color("ffd23c"), "shorts": Color("fff0b0")},
	# batik and other printed skins: real money only (price -1), owned = Worlds.has()
	"kawung": {"price": -1, "shirt": Color("7a4522"), "shorts": Color("e8d6a8"), "ink": Color("f2dfae"), "pattern": 1},
	"parang": {"price": -1, "shirt": Color("f0e0b8"), "shorts": Color("5a3218"), "ink": Color("6b3a1c"), "pattern": 2},
	"ombak": {"price": -1, "shirt": Color("1f6fc0"), "shorts": Color("123f78"), "ink": Color("e4f6ff"), "pattern": 3},
	"harimau": {"price": -1, "shirt": Color("f2902a"), "shorts": Color("40291c"), "ink": Color("3a2016"), "pattern": 4},
	"rajadurian": {"price": -1, "shirt": Color("7d9a2c"), "shorts": Color("5a4420"), "ink": Color("d9dc5a"), "pattern": 5},
	"pemburu": {"price": -1, "shirt": Color("17605a"), "shorts": Color("3a2a4e"), "ink": Color("ffd23c"), "pattern": 6}}
static func is_skin(id: String) -> bool: return LIST[id].has("pattern")
## Premium skins: complete own paintings, cosmetic only. Owned = the shop has confirmed the product (Worlds.owned), so
## the save only remembers which one was chosen. `hat` = a hat of the player fits on this head.
const PREMIUM := {
	"garuda": {"product": "lompat_skin_garuda", "hat": false},
	"golden": {"product": "lompat_skin_golden", "hat": true},
	"guardian": {"product": "lompat_skin_guardian", "hat": false}}
static func owns(id: String) -> bool: return Worlds.has(id)
## What Bimo really wears now: the chosen premium skin if it is owned, else his clothes.
static func current() -> String: return Save.data.skin if owns(Save.data.skin) else clothes()
static func clothes() -> String: return Save.data.wear if Save.data.wear in Save.data.outfits or owns(Save.data.wear) else "merah"
static func hat() -> String: return Save.data.hat if Save.data.hat in Save.data.hats or owns(Save.data.hat) else ""
## Were sold for coins or won with a goal before they became paid: these coins are given back (Save.load_game).
const BACK := {"kawung": 300, "parang": 350, "ombak": 400, "harimau": 100, "rajadurian": 100, "pemburu": 200, "caping": 100, "pantai": 150, "koki": 200, "blangkon": 250, "helm": 400, "mahkota": 800}
static func dress(body: Sprite2D, id: String, hat: String) -> void:
	body.hframes = 8; body.vframes = 3
	body.texture = load("res://assets/chars/skin_%s.png" % id) if PREMIUM.has(id) else Player.TEX
	body.material = null if PREMIUM.has(id) else material(id)
	put_on(body, hat if not PREMIUM.has(id) or PREMIUM[id].hat else "")
const SHADER := preload("res://scripts/outfit.gdshader")
const MASK := preload("res://assets/chars/bimo_mask.png")
static func has(id: String) -> bool: return LIST.has(id)
static func price(id: String) -> int: return LIST[id].price
static func material(id: String) -> ShaderMaterial:
	if id == "merah" or not has(id): return null                 # the painting itself
	var m := ShaderMaterial.new(); m.shader = SHADER
	m.set_shader_parameter("mask", MASK); m.set_shader_parameter("shirt", LIST[id].shirt); m.set_shader_parameter("shorts", LIST[id].shorts)
	if is_skin(id): m.set_shader_parameter("ink", LIST[id].ink); m.set_shader_parameter("pattern", LIST[id].pattern)
	return m

## Hats: price in coins (-1 = real money), and the place of the headband in each of Bimo's 24 drawings [x, y, tilt in degrees].
const HATS := {"pancing": 400, "peci": 600, "caping": -1, "blangkon": -1, "pantai": -1, "koki": -1, "helm": -1, "mahkota": -1}
const HAT_ROW := ["caping", "blangkon", "peci", "pancing", "koki", "helm", "pantai", "mahkota"]      # order in the picture
const HAT_TEX := preload("res://assets/chars/hats.png")            # upper row = in front of the head, lower row = behind it
const HEAD := [[147, 70, -3], [148, 70, -3], [139, 66, -9], [146, 102, 2], [140, 74, -6], [147, 90, -3], [150, 98, 3], [156, 107, 0],
	[117, 86, -12], [146, 118, -9], [147, 85, -4], [148, 74, -5], [130, 70, -6], [141, 72, -4], [152, 72, -4], [136, 68, -3],
	[147, 73, -3], [148, 73, -3], [149, 73, -3], [149, 82, -3], [149, 73, -3], [148, 73, -3], [150, 72, -3], [147, 80, -3]]
## Puts a hat on a Bimo sprite (two children: the near rim over the head, the far rim behind it).
static func put_on(body: Sprite2D, hat: String) -> void:
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	if not HATS.has(hat): return
	for row in 2:
		var s := Sprite2D.new(); s.texture = HAT_TEX; s.hframes = 8; s.vframes = 2; s.frame = row * 8 + HAT_ROW.find(hat)
		s.offset.y = -32; s.show_behind_parent = row == 1; body.add_child(s)
static func fit(body: Sprite2D) -> void:                             # after every change of drawing or direction
	var at: Array = HEAD[body.frame]
	if body.material != null: body.material.set_shader_parameter("head", Vector2(at[0], at[1]))
	if body.get_child_count() == 0: return
	var side := -1.0 if body.flip_h else 1.0
	for s in body.get_children(): s.position = body.offset + Vector2((at[0] - 136) * side, at[1] - 128 + 5); s.rotation = deg_to_rad(at[2]) * side; s.flip_h = body.flip_h
