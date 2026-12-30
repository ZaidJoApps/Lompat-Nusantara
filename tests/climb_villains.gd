extends Node
## Pictures of the villains on a ladder: Godot --path . res://tests/climb_villains.tscn -- --no-save --out=<folder>
func _ready() -> void:
	var out := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply(); Game.host = self; Worlds.owned["lompat_maze_malam"] = true
	Game.play_maze("malam"); while Game.busy or not is_instance_valid(Game.page) or not "villains" in Game.page: await get_tree().process_frame
	var m = Game.page; m.safe = 999.0; var bad := 0; var l: Dictionary = m.map.ladders[0]; var use: Array = []
	for k in ["guard", "thief", "chaser"]: use.append(m.villains.filter(func(v): return v.kind == k)[0])
	for v in m.villains: if not v in use: v.queue_free()
	m.villains = use; m.player.place(Vector2(l.x + 170, l.low))
	for i in 60: await get_tree().physics_frame
	for v in use:
		for u in use: u.position = Vector2(3000, l.low); u.path = []; u.route = [u.position, u.position]; u.state = "calm"; u.time = -99.0; u.ladder = -1
		v.position = Vector2(l.x, l.low); v.path = [Vector2(l.x, l.high)]; v.route = [Vector2(l.x, l.high), Vector2(l.x, l.high)]; v.climbed = 0.0; m.safe = 999.0
		var strip := Image.create(6 * 180, 220, false, Image.FORMAT_RGB8); for i in 25: await get_tree().physics_frame
		var seen := []
		for i in 6:
			await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var at: Vector2 = v.get_global_transform_with_canvas().origin * (im.get_width() / 1280.0)
			strip.blit_rect(im, Rect2i(Vector2i(at) - Vector2i(90, 170), Vector2i(180, 220)), Vector2i(i * 180, 0)); seen.append(v.back.frame)
			if not v.back.visible or v.sprite.visible: bad += 1
			for k in 8: await get_tree().physics_frame
		for i in 400: if v.ladder >= 0 or not v.path.is_empty(): await get_tree().physics_frame
		for i in 3: await get_tree().process_frame
		if v.back.visible or absf(v.position.y - l.high) > 2.0: bad += 1
		print(v.kind, " frames ", seen, " at the top ", v.position.y == l.high); strip.save_png(out + "/vill_%s.png" % v.kind)
	print("VILLAINS ON LADDERS: ", bad, " failures"); Game.quit(bad)
