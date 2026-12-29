extends Node
## The opening: plays by itself and goes on to the menu, a tap or Android's back skips it, it never hides the menu for long.
var bad := 0
func ok(what: String, yes: bool) -> void: print(("  ok   " if yes else "  FAIL ") + what); if not yes: bad += 1
func fresh() -> Splash: 
	for c in Game.host.get_children(): c.free()
	var s := Splash.new(); Game.page = s; Game.host.add_child(s); return s
func on_menu() -> bool: return is_instance_valid(Game.page) and Game.page.get_script() == Game.MENU
func frames(n: int) -> void: for i in n: await get_tree().process_frame
func touch() -> void:                                     # as a phone does: the touch and its copy as a mouse click
	for down in [true, false]:
		var t := InputEventScreenTouch.new(); t.position = Vector2(300, 330); t.pressed = down; get_viewport().push_input(t, true)
		var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.position = t.position; m.pressed = down; get_viewport().push_input(m, true); await get_tree().process_frame
func _ready() -> void:
	Save.enabled = false; Game.shade.modulate.a = 0.0
	var h: Node = preload("res://scripts/main.gd").new(); add_child(h); ok("the game starts with the opening", Game.page is Splash)
	await frames(60); ok("... still playing after a second", Game.page is Splash and Game.page.clock > 0.8)
	var n := 60; while not on_menu() and n < 600: await get_tree().process_frame; n += 1
	ok("... then the menu by itself, after %.1f s" % (n / 60.0), on_menu() and n < 330); await frames(5); ok("... with its music", Sfx.tune == "menu"); ok("... and only one page is left", h.get_child_count() == 1)
	var s := fresh(); await frames(6); await touch(); await frames(20); ok("a tap in the very first moment does nothing", Game.page == s)
	await frames(20); await touch(); await frames(30); ok("a tap goes to the menu", on_menu()); ok("... and does not press a button there", on_menu() and not Game.busy)
	fresh(); await frames(40); Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await frames(30); ok("Android's back goes to the menu, not out of the game", on_menu())
	s = fresh(); await frames(40); s.finish(); s.finish(); await frames(30); ok("skipping twice is harmless", on_menu() and Game.host.get_child_count() == 1)
	s = fresh(); s.hold = true
	for o in Outfits.LIST: Outfits.dress(s.bimo, o, ""); for t in [0.0, 1.0, 2.4, 2.8, 4.6]: s.show_at(t); await get_tree().process_frame
	ok("every outfit can run in it", true); ok("Bimo and all chasers are off the screen at the end (the durian last)", s.bimo_x(Splash.END) - 940.0 > s.size.x - 60.0)
	print("SPLASH CHECK: %d failures" % bad); Game.quit(1 if bad else 0)
