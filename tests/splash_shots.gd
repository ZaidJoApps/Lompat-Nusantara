extends Node
## Pictures of the opening at chosen moments: Godot --path . --resolution 1600x720 res://tests/splash_shots.tscn -- --no-save --out=<folder> --name=w
func _ready() -> void:
	var out := ""; var tag := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--name="): tag = a.substr(7)
	Save.enabled = false; Game.shade.modulate.a = 0.0; var s := Splash.new(); s.hold = true; add_child(s); await get_tree().process_frame
	for t in [0.0, 0.5, 0.8, 0.92, 1.1, 1.3, 1.7, 2.1, 2.5, 2.8, 3.2, 3.7, 4.3]:
		s.show_at(t); await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [out, tag, int(t * 100)])
	Game.quit()
