extends Node
## Frame times and draw calls while Bimo runs: Godot --path . res://tests/speed.tscn -- --no-save   (a window, no vsync)
func _ready() -> void:
	Save.enabled = false; Game.host = self; preload("res://tests/bot.gd").all_done(); Sfx.leaving = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var only := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): only = a.trim_prefix("--only=")
	for k in LevelData.L if only == "" else only.split(","):
		if k == "ride": continue
		var t0 := Time.get_ticks_msec(); var worst := 0; var before := t0; Game.play(k.left(-1), int(k.right(1)))
		while Time.get_ticks_msec() - t0 < 900: await get_tree().process_frame; worst = maxi(worst, Time.get_ticks_msec() - before); before = Time.get_ticks_msec()
		var l = Game.page; l.player.safe = 99.0; var times: Array = []; var draws := 0; var from := Time.get_ticks_msec(); var last := Time.get_ticks_usec()
		Input.action_press("right")
		while Time.get_ticks_msec() - from < 2600:
			await get_tree().process_frame
			var now := Time.get_ticks_usec(); times.append((now - last) / 1000.0); last = now
			draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		Input.action_release("right"); times.sort()
		print("SPEED %s: middle %.1f ms, 99%% under %.1f ms, longest %.1f ms, over 16 ms: %d, opening %d ms, draw calls up to %d, picture memory %d MB" % [k, times[times.size() / 2], times[int(times.size() * 0.99)], times[-1], times.filter(func(t): return t > 16.0).size(), worst, draws, int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)])
	if only == "" or "ride" in only:
		for id in ["malam", "candi", "teh", "pasir"]: await slide(id)
	Game.quit()

func slide(id: String) -> void:
		if MazeData.MAZES.has(id): Game.play_maze(id)
		else: Game.play_ride(id)
		await get_tree().create_timer(1.0).timeout; var l = Game.page; var times: Array = []; var draws := 0; var last := Time.get_ticks_usec(); var from := Time.get_ticks_msec()
		while Time.get_ticks_msec() - from < 12000:
			l.safe = 9.0; if MazeData.MAZES.has(id): Input.action_press("right" if times.size() % 400 < 250 else "go_up")
			await get_tree().process_frame
			var now := Time.get_ticks_usec(); times.append((now - last) / 1000.0); last = now; draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		for a in ["right", "go_up"]: Input.action_release(a)
		times.sort(); print("SPEED ride ", id, ": middle %.1f ms, 99%% under %.1f ms, longest %.1f ms, over 16 ms: %d, draw calls up to %d" % [times[times.size() / 2], times[int(times.size() * 0.99)], times[-1], times.filter(func(t): return t > 16.0).size(), draws])
