extends "res://tests/survival_check.gd"
## Pictures of the durian over steps, water and crates: Godot --path . res://tests/durian_steps.tscn -- --no-save --out=<folder>
func _ready() -> void:
	var out := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	Save.enabled = false; Save.data.settings.music = 0.0; Save.data.settings.sfx = 0.0; Sfx.apply(); Game.host = self; all_done(); process_physics_priority = -10
	Game.play_survival("kampung"); while Game.busy or not is_instance_valid(Game.page) or not "beast" in Game.page: await get_tree().physics_frame
	level = Game.page; for q in [level.parts]: pass
	level.plan = [16, 7, 3, 11]; var from: float = level.road; var n := 0; var jumpy := 0.0; var old := 0.0
	for i in 60 * 30:
		level.player.hearts = 3; run(level.player); await get_tree().physics_frame
		if level.beast.position.x / 64.0 > from - 3 and i % 26 == 0 and n < 24:
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/d_%02d.png" % n); n += 1
		if level.state == "roll": level.beast.position.x = maxf(level.beast.position.x, level.player.position.x - 420.0); jumpy = maxf(jumpy, absf(level.beast.position.y - old) if old != 0.0 else 0.0); old = level.beast.position.y
		if n == 24 or level.over: break
	for a in ["left", "right", "jump"]: press(a, false)
	print("largest step in height in one frame: ", jumpy); Game.quit(0)
