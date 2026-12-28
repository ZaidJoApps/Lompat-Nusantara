extends CanvasLayer
## Page router: menu -> world map -> level, with a short fade. EVERY level launch goes through play(), which asks
## Worlds.can_enter(); level.gd asks again by itself, so opening the level scene directly does not help either.
const MENU := preload("res://scripts/main_menu.gd")
const MAP := preload("res://scripts/world_map.gd")
const SHOP := preload("res://scripts/shop.gd")
const LEVEL := preload("res://scenes/level.tscn")
var host: Node
var page: Node
var shade: ColorRect
var busy := false

func _ready() -> void:
	get_tree().auto_accept_quit = false            # closing the window goes through quit(), coins of a running level are kept
	get_tree().quit_on_go_back = false             # Android back = one page back
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	shade = ColorRect.new()
	shade.color = Color("0d3a45"); shade.modulate.a = 0.0
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

func show_menu(fade := true) -> void: _swap(func(): return MENU.new(), fade)
func show_shop() -> void: _swap(func(): return SHOP.new())
func show_map(focus := "") -> void:
	_swap(func():
		var m := MAP.new()
		m.focus = focus
		return m)

func play(world: String, number := 1) -> bool:
	if not Worlds.can_enter(world, number): return false
	_swap(func():
		var l := LEVEL.instantiate()
		l.world = world; l.number = number
		return l)
	return true

func show_rides() -> void: _swap(func(): return preload("res://scripts/ride_menu.gd").new())
func play_ride(id: String) -> bool:
	if not RideData.RIDES.has(id): return false
	_swap(func():
		var r := preload("res://scripts/ride.gd").new()
		r.ride = id
		return r)
	return true

func play_maze(id: String) -> bool:
	if not MazeData.MAZES.has(id): return false
	_swap(func():
		var m := preload("res://scripts/maze.gd").new()
		m.ride = id
		return m)
	return true

func _swap(make: Callable, fade := true) -> void:
	if busy: return
	busy = true
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	if fade: await create_tween().tween_property(shade, "modulate:a", 1.0, 0.18).finished
	else: shade.modulate.a = 1.0
	if is_instance_valid(UnlockShow.now): UnlockShow.now.free()
	if is_instance_valid(page): page.free()
	get_tree().paused = false
	Sfx.ambience("")
	page = make.call()
	host.add_child(page)
	await get_tree().process_frame
	busy = false
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(shade, "modulate:a", 0.0, 0.25)

## Leaving: stop the sounds first and give the mixer a moment to let go of them.
func quit(code := 0) -> void:
	Sfx.silence()
	for i in 4: await get_tree().process_frame; OS.delay_msec(30)
	get_tree().quit(code)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(page) and "hud" in page and page.hud != null and not page.over: page.hud.leave()
		quit()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and Ads.showing: return             # the ad has its own way out
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(UnlockShow.now):
		if UnlockShow.now.ready_now: UnlockShow.now.next()
		else: UnlockShow.now.skip()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(page) and page.has_method("go_back"): page.go_back()
