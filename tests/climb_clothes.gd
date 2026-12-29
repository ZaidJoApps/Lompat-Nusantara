extends Node2D
## All clothes and hats on the ladder pictures, side by side: Godot --path . res://tests/climb_clothes.tscn -- --no-save --out=<folder>
func _ready() -> void:
	var out := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	Save.enabled = false; var hats: Array = [""] + Outfits.HATS.keys(); var n := 0; RenderingServer.set_default_clear_color(Color("7896aa"))
	for id in Outfits.LIST:
		for k in 2:
			var i: int = n % 14; var p := preload("res://scripts/maze_player.gd"); var f: int = p.CLIMBING[[0, 4][k]]; var at: Array = p.HEADS[f]; var s := Sprite2D.new()
			s.texture = load("res://assets/maze/bimo.png"); s.hframes = 8; s.vframes = 3; s.frame = f; s.scale = Vector2.ONE * 0.75; s.position = Vector2(95 + (i % 7) * 182, 180 + (i / 7) * 180 + k * 360 - 60); add_child(s)
			s.material = Outfits.material(id); if s.material != null: s.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png")); s.material.set_shader_parameter("head", Vector2(at[0], at[1]))
			if k == 1:
				Outfits.put_on(s, hats[i % hats.size()])
				for c in s.get_children(): c.position = Vector2(at[0] - 136, at[1] - 128 + 5); c.rotation = deg_to_rad(at[2])
			var l := Label.new(); l.text = id + (" + " + hats[i % hats.size()] if k == 1 else ""); l.position = s.position + Vector2(-80, 72); add_child(l)
		n += 1
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/clothes.png"); get_tree().quit()
