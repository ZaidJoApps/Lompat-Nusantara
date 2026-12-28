extends Node
## Frame times and draw calls while Bimo runs: Godot --path . res://tests/speed.tscn -- --no-save   (a window, no vsync)
func _ready() -> void:
	Save.enabled = false; Game.host = self; preload("res://tests/bot.gd").all_done(); Sfx.leaving = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for k in ["kampung1", "pulau3", "gunung2", "gunung4"]:
		Game.play(k.left(-1), int(k.right(1))); await get_tree().create_timer(1.0).timeout
		var l = Game.page; l.player.safe = 99.0; var times: Array = []; var draws := 0; var from := Time.get_ticks_msec(); var last := Time.get_ticks_usec()
		Input.action_press("right")
		while Time.get_ticks_msec() - from < 6000:
			await get_tree().process_frame
			var now := Time.get_ticks_usec(); times.append((now - last) / 1000.0); last = now
			draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		Input.action_release("right"); times.sort()
		print("SPEED %s: middle %.1f ms, 99%% under %.1f ms, longest %.1f ms, draw calls up to %d, picture memory %d MB" % [k, times[times.size() / 2], times[int(times.size() * 0.99)], times[-1], draws, int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0)])
	Game.quit()
