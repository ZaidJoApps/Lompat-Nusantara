extends Player
## Bimo in the maze: runs and jumps as always, climbs ladders, drops through thin floors, and has the pop-gun instead of
## the angklung. The maze pictures (climbing, shooting) are a second sprite; premium skins have only climbing pictures (tools/climb_rig.py skins).
const CLIMB := 230.0
const HEADS := {4: [132, 89, -2.5], 5: [132, 89, -2.3], 6: [134, 89, -0.8], 7: [138, 89, 1.2], 20: [140, 89, 2.5], 21: [139, 89, 2.3], 22: [137, 89, 0.8], 23: [134, 89, -1.2], 14: [112, 74, 0], 15: [96, 72, 0], 16: [105, 76, 0], 19: [96, 73, 0]}      # the headband in the maze pictures
const CLIMBING := [4, 5, 6, 7, 20, 21, 22, 23]      # one hand after the other (tools/climb_rig.py); backwards on the way down
var ladder := -1
var drop := 0.0
var climbed := 0.0
const FEET := {14: 10.0, 15: 27.0, 16: 15.0, 19: 24.5}      # so that his feet stay where they are in the other drawings
var alt: Sprite2D
var tube: Sprite2D
var back: Sprite2D                      # a premium skin on the ladder
const BACK_HEADS := [[132, 94, -2.5], [132, 94, -2.3], [134, 94, -0.8], [137, 94, 1.2], [139, 94, 2.5], [139, 94, 2.3], [137, 94, 0.8], [134, 94, -1.2]]      # the golden headband
func _ready() -> void:
	super._ready(); collision_mask = 5; deep = INF
	alt = Sprite2D.new(); alt.texture = load("res://assets/maze/bimo.png"); alt.hframes = 8; alt.vframes = 3; alt.offset.y = -116; alt.scale = Vector2.ONE * 0.5; alt.visible = false; add_child(alt)
	alt.material = Outfits.material(Outfits.clothes())
	if alt.material != null: alt.material.set_shader_parameter("mask", load("res://assets/maze/bimo_mask.png"))
	Outfits.put_on(alt, Outfits.hat())
	tube = Sprite2D.new(); tube.texture = load("res://assets/maze/tube.png"); tube.scale = Vector2.ONE * 0.34; tube.visible = false; add_child(tube)
	if premium():
		var skin: String = Save.data.skin; back = Sprite2D.new(); back.texture = load("res://assets/maze/climb_%s.png" % skin); back.hframes = 8; back.offset.y = -116; back.scale = Vector2.ONE * 0.53; back.visible = false; add_child(back)
		Outfits.put_on(back, Outfits.hat() if Outfits.PREMIUM[skin].hat else "")
func premium() -> bool: return Outfits.owns(Save.data.skin)
func shake() -> void: if ladder < 0: level.shoot()

func _physics_process(delta: float) -> void:
	if level.tucked: velocity = Vector2.ZERO; prev_pos = position; return
	drop = maxf(0.0, drop - delta); collision_mask = 1 if drop > 0.0 else 5
	if mode == "play" and level.down <= 0.0:
		if ladder >= 0: climb(delta); animate(delta); return
		var up := Input.is_action_pressed("go_up"); var dn := Input.is_action_pressed("go_down")
		if up or dn:
			for i in level.map.ladders.size():
				var l: Dictionary = level.map.ladders[i]
				if absf(l.x - position.x) < 30.0 and ((up and position.y > l.high + 6.0 and position.y <= l.low + 4.0 and velocity.y > -250.0) or (dn and is_on_floor() and absf(position.y - l.high) < 5.0)): grab(i); return
			if Input.is_action_just_pressed("go_down") and is_on_floor(): drop = 0.2
	super._physics_process(delta)
func grab(i: int) -> void: ladder = i; velocity = Vector2.ZERO; buffer = 0.0; coyote = 0.0; cut = false; Sfx.play("land")
func in_floor() -> bool: var l: Dictionary = level.map.ladders[ladder]; return level.map.rows and position.y > l.high and position.y < l.high + 140.0      # thick floors: nobody lets go inside one
func climb(delta: float) -> void:
	prev_y = position.y; prev_pos = position; var l: Dictionary = level.map.ladders[ladder]; var v := Input.get_axis("go_up", "go_down"); var side := Input.get_axis("left", "right")
	position.x = move_toward(position.x, l.x, 240.0 * delta); position.y += signf(v) * CLIMB * delta if absf(v) > 0.3 else 0.0; climbed += prev_y - position.y
	if Input.is_action_just_pressed("jump") and not Input.is_action_pressed("go_up") and not in_floor(): ladder = -1; velocity.x = side * RUN; if side != 0.0: facing = signf(side)
	if ladder < 0: jump(); return
	if position.y <= l.high: position.y = l.high; ladder = -1
	elif position.y >= l.low: position.y = l.low; ladder = -1
	elif absf(side) > 0.6 and absf(v) < 0.3 and not in_floor(): ladder = -1; facing = signf(side)
	was_floor = true; fall_speed = 0.0

func animate(delta: float) -> void:
	super.animate(delta); var f := -1; var flip := facing < 0.0
	if ladder >= 0: f = CLIMBING[posmod(floori(climbed / 10.0), 8)]; flip = false
	elif level.pose > 0.0: f = 15 if level.pose > 0.2 else 14
	elif level.happy > 0.0: f = 19
	elif mode == "play" and is_on_floor() and absf(velocity.x) < 20.0 and level.shocked(): f = 16
	tube.visible = false
	if f >= 0 and premium():
		if ladder >= 0:
			back.frame = CLIMBING.find(f); var at: Array = BACK_HEADS[back.frame]
			for s in back.get_children(): s.position = back.offset + Vector2(at[0] - 136, at[1] - 128 + 5); s.rotation = deg_to_rad(at[2])
		elif f in [14, 15]: sprite.frame = 11; tube.visible = true; tube.position = Vector2(39 * facing, -52); tube.rotation = PI / 2 * facing
		Outfits.fit(sprite); f = -1
	alt.visible = f >= 0; sprite.visible = f < 0; alt.modulate = sprite.modulate
	if back != null: back.visible = ladder >= 0; back.modulate = sprite.modulate; sprite.visible = sprite.visible and not back.visible
	if f >= 0:
		alt.frame = f; alt.flip_h = flip; alt.offset.x = FEET.get(f, 0.0) * (-1.0 if flip else 1.0); var at: Array = HEADS.get(f, [136, 76, 0])
		if alt.material != null: alt.material.set_shader_parameter("head", Vector2(at[0], at[1]))
		var side := -1.0 if flip else 1.0
		for s in alt.get_children(): s.position = alt.offset + Vector2((at[0] - 136) * side, at[1] - 128 + 5); s.rotation = deg_to_rad(at[2]) * side; s.flip_h = flip
