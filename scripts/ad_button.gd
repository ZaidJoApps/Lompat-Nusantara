class_name AdButton
extends Button
## The WATCH AD button: violet and gold like nothing else in the game, a red play badge, the prize on the right, a slow
## pulse and a shine. It always says WATCH AD above what the player gets.
const TOP := Color("a45cff")
const LOW := Color("6a2bd0")
const GOLD := Color("ffd23c")
var words := ""
var prize: Texture2D
var px := 22                        # height of the big words
var clock := 0.0
var body := UiKit.box(LOW, GOLD, 22, 5)
var gloss := StyleBoxFlat.new()

func setup(text_: String, prize_: Texture2D, size_: int, wide: float) -> AdButton:
	words = text_; prize = prize_; px = size_; custom_minimum_size = Vector2(wide, size_ * 2.9); return self
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in ["normal", "hover", "pressed", "disabled"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
	var f := StyleBoxFlat.new(); f.draw_center = false; f.set_border_width_all(4); f.border_color = Color.WHITE; f.set_corner_radius_all(26); f.set_expand_margin_all(4); add_theme_stylebox_override("focus", f)
	body.set_border_width_all(5); body.border_width_bottom = 10; body.border_blend = false; body.shadow_color = Color(1.0, 0.8, 0.25, 0.5)
	gloss.set_corner_radius_all(14); gloss.anti_aliasing_size = 1.2
func _process(delta: float) -> void:
	clock += delta; pivot_offset = size / 2; scale = Vector2.ONE * (0.97 if button_pressed else 1.0 + 0.022 * sin(clock * 3.6)); queue_redraw()
func star(at: Vector2, r: float) -> void:
	var p := PackedVector2Array()
	for i in 8: p.append(at + Vector2.from_angle(i * PI / 4) * (r if i % 2 == 0 else r * 0.32))
	if r > 0.6: draw_colored_polygon(p, Color(1, 1, 0.88))
func say(s: String, at: Vector2, size_: int, c: Color) -> void:
	draw_string_outline(UiKit.font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, int(size_ * 0.36), Color("2c0f5c")); draw_string(UiKit.font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, c)
func _draw() -> void:
	var h := size.y; var glow := 0.5 + 0.5 * sin(clock * 3.6)
	body.shadow_size = int(6 + 6 * glow); body.bg_color = LOW.lightened(0.1) if is_hovered() else LOW; draw_style_box(body, Rect2(Vector2.ZERO, size))
	gloss.bg_color = TOP; draw_style_box(gloss, Rect2(7, 7, size.x - 14, h * 0.42)); gloss.bg_color = Color(1, 1, 1, 0.22); draw_style_box(gloss, Rect2(14, 9, size.x - 28, h * 0.13))
	var run := fmod(clock, 2.6) / 0.8                                  # the shine
	if run < 1.0:
		var x := lerpf(24, size.x - 58, run); draw_colored_polygon(PackedVector2Array([Vector2(x + 14, 7), Vector2(x + 34, 7), Vector2(x + 20, h - 11), Vector2(x, h - 11)]), Color(1, 1, 1, 0.38 * sin(PI * run)))
	var r := h * 0.33; var c := Vector2(r + 13, h / 2 - 2)               # play badge
	draw_circle(c + Vector2(0, 3), r + 3, Color("2c0f5c")); draw_circle(c, r + 2, Color.WHITE); draw_circle(c, r - 1, Color("f0392b")); draw_circle(c - Vector2(0, r * 0.12), r * 0.8, Color("ff5a45"))
	var t := r * (0.52 + 0.05 * glow); draw_colored_polygon(PackedVector2Array([c + Vector2(-t * 0.7, -t), c + Vector2(-t * 0.7, t), c + Vector2(t * 1.05, 0)]), Color.WHITE)
	var p := h * 0.62; var right := size.x - p - 12 if prize != null else size.x - 14.0
	if prize != null: draw_texture_rect(prize, Rect2(right, (h - p) / 2 - 2 - 2.0 * glow, p, p), false)
	var small := int(px * 0.74); var left := c.x + r + 8; var ad := Loc.t("ad_watch"); var f := UiKit.font(); var mid := (left + right - 2) / 2
	say(ad, Vector2(mid - f.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x / 2, h * 0.38), small, GOLD)
	say(words, Vector2(mid - f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, h * 0.38 + px * 1.02), px, Color.WHITE)
	for i in 4: star([Vector2(8, 6), Vector2(size.x - 10, 10), Vector2(size.x * 0.62, 3), Vector2(size.x - 22, h - 8)][i], h * 0.13 * maxf(0.0, sin(clock * 2.3 + i * 1.7)))
