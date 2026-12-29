extends Node
## Pictures of Bimo on the ladders: Godot --path . res://tests/climb_shots.tscn -- --no-save --out=<folder>
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply(); Game.host = self
	for m in MazeData.MAZES: Worlds.owned["lompat_maze_" + m] = true
	var runs := [["malam", "garuda", "", 0, "go_up"], ["malam", "golden", "", 5, "go_down"], ["malam", "golden", "peci", 0, "go_up"], ["malam", "guardian", "", 0, "go_up"], ["malam", "merah", "", 0, "go_up"]]
	for a in OS.get_cmdline_user_args(): if a.begins_with("--run="): runs = [runs[int(a.substr(6))]]
	for r in runs.size():
		var q: Array = runs[r]; var skin: bool = Outfits.PREMIUM.has(q[1]); if skin: Worlds.owned[Outfits.PREMIUM[q[1]].product] = true
		Save.data.skin = q[1] if skin else ""; Save.data.outfits = ["merah"]; Save.data.wear = "merah"; Save.data.hats = [q[2]]; Save.data.hat = q[2]
		var before: Node = Game.page; Game.play_maze(q[0]); while Game.busy or is_same(before, Game.page) or not is_instance_valid(Game.page): await get_tree().process_frame
		var m = Game.page; var p = m.player; for v in m.villains: v.queue_free()
		m.villains = []; var l: Dictionary = m.map.ladders[q[3]]; p.place(Vector2(l.x, l.low if q[4] == "go_up" else l.high)); for i in 90: await get_tree().physics_frame
		var strip := Image.create(8 * 160, 180, false, Image.FORMAT_RGB8); Input.action_press(q[4]); for i in 14: await get_tree().physics_frame
		for i in 8:
			await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var at: Vector2 = p.get_global_transform_with_canvas().origin * (im.get_width() / 1280.0)
			strip.blit_rect(im, Rect2i(Vector2i(at) - Vector2i(80, 150), Vector2i(160, 180)), Vector2i(i * 160, 0))
			for k in 3: await get_tree().physics_frame
		Input.action_release(q[4]); strip.save_png(out + "/climb_%s%s.png" % [q[1], q[2]])
	Game.quit(0)
