class_name Player extends CharacterBody2D
## Bimo. Origin = the soles of his feet. Tuned for a friendly jump: small grace time after an edge (COYOTE), a jump
## pressed a little early still counts (BUFFER), and a short press gives a small hop.
const TEX := preload("res://assets/chars/bimo.png")
const RUN := 340.0
const SAMBAL_RUN := 500.0
const ACCEL := 2300.0
const AIR_ACCEL := 1700.0
const FRICTION := 2700.0
const JUMP := 890.0            # 3.2 tiles
const SPRING_JUMP := 1130.0    # 5.2 tiles
const MUSHROOM := 1270.0       # 6.6 tiles
const RISE_G := 1900.0
const FALL_G := 2600.0
const COYOTE := 0.10
const BUFFER := 0.13
const POWER_TIME := 9.0
const SAFE_TIME := 1.6
const SHAKE_COOLDOWN := 5.0
const HALF_W := 20.0
const TALL := 92.0
var level: Node
var deep := 860.0              # below this he fell into a pit
var facing := 1.0
var hearts := 3
var coyote := 0.0
var buffer := 0.0
var safe := 0.0                # seconds of protection after a hit
var stagger := 0.0             # no control right after a hit
var power := ""                # "", "sambal" or "spring"
var power_time := 0.0
var shake_wait := 0.0
var shake_show := 0.0
var land_show := 0.0
var mode := "play"             # play / ko / win / gem
var mode_time := 0.0
var cut := false               # this jump may still be shortened
var prev_y := 0.0
var bounced := 0.0             # just thrown up by a mushroom or an enemy: a jump press may not replace that by a normal jump
var prev_pos := Vector2.ZERO
var was_floor := true
var fall_speed := 0.0
var phase := 0.0
var idle_time := 0.0
var safe_spot := Vector2.ZERO
var stand := 0.0
var sprite: Sprite2D
var trail_clock := 0.0

func _ready() -> void:
	collision_layer = 2; collision_mask = 1
	floor_snap_length = 10.0; floor_constant_speed = true
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(HALF_W * 2, TALL)
	shape.shape = box; shape.position.y = -TALL / 2
	add_child(shape)
	sprite = Sprite2D.new()
	sprite.texture = TEX; sprite.hframes = 8; sprite.vframes = 3
	sprite.scale = Vector2.ONE * 0.53
	sprite.offset = Vector2(6, -120)
	add_child(sprite)
	Outfits.dress(sprite, Outfits.current(), Save.data.hat)
	safe_spot = position; prev_y = position.y; prev_pos = position

func box() -> Rect2: return Rect2(position.x - HALF_W, position.y - TALL, HALF_W * 2, TALL)
func alive() -> bool: return mode == "play"

func _physics_process(delta: float) -> void:
	prev_y = position.y; prev_pos = position
	mode_time += delta
	safe = maxf(0, safe - delta); stagger = maxf(0, stagger - delta)
	shake_wait = maxf(0, shake_wait - delta); shake_show = maxf(0, shake_show - delta); land_show = maxf(0, land_show - delta)
	if shake_wait > 0.0 and shake_wait - delta <= 0.0: Sfx.play("ready")
	if power_time > 0.0:
		power_time -= delta
		if power_time <= 0.0: power = ""
	var side := 0.0
	if mode == "play" and stagger <= 0.0:
		side = Input.get_axis("left", "right")
		if Input.is_action_just_pressed("jump"): buffer = BUFFER
		if Input.is_action_just_pressed("special"): shake()
	else: buffer = 0.0
	var top := SAMBAL_RUN if power == "sambal" else RUN
	if side != 0.0:
		facing = signf(side)
		var a := ACCEL if is_on_floor() else AIR_ACCEL
		if signf(velocity.x) != signf(side): a *= 1.7
		velocity.x = move_toward(velocity.x, side * top, a * delta)
	elif stagger <= 0.0: velocity.x = move_toward(velocity.x, 0, (FRICTION if is_on_floor() else AIR_ACCEL) * delta)
	bounced = maxf(0, bounced - delta)
	coyote = 0.0 if bounced > 0.0 else (COYOTE if is_on_floor() else maxf(0, coyote - delta))
	buffer = maxf(0, buffer - delta)
	if buffer > 0.0 and coyote > 0.0: jump()
	if cut and velocity.y < -260.0 and not Input.is_action_pressed("jump"):
		velocity.y *= 0.5; cut = false
	velocity.y = minf(velocity.y + (RISE_G if velocity.y < 0 else FALL_G) * delta, 1150.0)
	if not is_on_floor(): fall_speed = velocity.y
	move_and_slide()
	if is_on_floor():
		cut = false
		if not was_floor and fall_speed > 250.0:
			land_show = 0.09; Sfx.play("land"); level.fx.dust(position, 5)
		stand += delta
		if stand > 0.25 and level.safe_ground(position): safe_spot = position
	else: stand = 0.0
	was_floor = is_on_floor()
	position.x = clampf(position.x, 24, level.width - 24)
	if mode == "play" and position.y > deep: level.fell()
	animate(delta)

func jump() -> void:
	buffer = 0.0; coyote = 0.0; cut = true
	velocity.y = -(SPRING_JUMP if power == "spring" else JUMP)
	Sfx.play("big_jump" if power == "spring" else "jump")
	level.fx.dust(position, 4)

func bounce(speed: float) -> void:
	velocity.y = -speed; cut = false; coyote = 0.0; bounced = 0.15

func shake() -> void:
	if shake_wait > 0.0: return
	shake_wait = SHAKE_COOLDOWN; shake_show = 0.55
	Sfx.play("angklung"); Save.count("music")
	level.shockwave(position + Vector2(0, -TALL / 2))

func hurt(from_x: float) -> void:
	if safe > 0.0 or mode != "play": return
	hearts -= 1; level.hearts_lost += 1
	safe = SAFE_TIME; stagger = 0.32
	velocity = Vector2(260.0 * (1.0 if position.x >= from_x else -1.0), -430)
	cut = false
	level.shake_camera(7)
	level.fx.burst(position + Vector2(0, -50), Color("ff5a48"), 9)
	if hearts <= 0: level.lost_life()
	else: Sfx.play("hurt")
	level.hud_dirty()

func give_power(kind: String) -> void:
	power = kind; power_time = POWER_TIME

func set_mode(m: String) -> void:
	mode = m; mode_time = 0.0
	if m != "play": power = ""; power_time = 0.0; velocity.x = 0

func place(at: Vector2) -> void:
	position = at; prev_pos = at; velocity = Vector2.ZERO; prev_y = at.y; fall_speed = 0.0
	reset_physics_interpolation()

func animate(delta: float) -> void:
	var f := 0
	var sq := Vector2.ONE
	var fast := absf(velocity.x)
	idle_time = idle_time + delta if is_on_floor() and fast < 20.0 else 0.0
	if mode == "ko": f = 9 if is_on_floor() or mode_time > 0.6 else 8
	elif mode == "win": f = 10 if not is_on_floor() else (14 if mode_time > 2.0 else 15)
	elif mode == "gem": f = 13
	elif stagger > 0.0: f = 8
	elif shake_show > 0.0: f = 11 if fmod(shake_show, 0.16) > 0.08 else 12
	elif not is_on_floor():
		if velocity.y < -180.0: f = 4; sq = Vector2(0.95, 1.06)
		elif velocity.y < 220.0: f = 5
		else: f = 6; sq = Vector2(0.97, 1.04)
	elif land_show > 0.0 and fast < 200.0: f = 7; sq = Vector2(1.06, 0.95)
	elif fast > 25.0:
		phase = fmod(phase + fast * delta / 44.0, 8.0)     # one drawing every 44 px: the feet match the ground
		f = 16 + int(phase)
	else:
		phase = 0.0
		if idle_time > 4.5 and fmod(idle_time, 6.0) > 4.5: f = 2
		elif fmod(idle_time, 2.7) > 2.57: f = 1
		var b := sin(idle_time * 3.4) * 0.012
		sq = Vector2(1.0 - b, 1.0 + b)
	sprite.frame = f
	sprite.flip_h = facing < 0
	sprite.offset.x = 6.0 * facing
	Outfits.fit(sprite)
	sprite.scale = sprite.scale.lerp(sq * 0.53, minf(1.0, delta * 22.0))
	sprite.modulate.a = 0.35 if safe > 0.0 and mode == "play" and fmod(safe, 0.18) > 0.09 else 1.0
	if power != "":
		var tint := Color(1.25, 0.86, 0.78) if power == "sambal" else Color(0.86, 1.2, 0.84)
		var end_blink := power_time < 2.0 and fmod(power_time, 0.3) > 0.15
		sprite.self_modulate = Color.WHITE if end_blink else tint
		trail_clock -= delta
		if trail_clock <= 0.0 and (fast > 60.0 or not is_on_floor()):
			trail_clock = 0.045
			if power == "sambal": level.fx.flame(position + Vector2(-facing * 18, -14))
			else: level.fx.leaf(position + Vector2(0, -8))
	else: sprite.self_modulate = Color.WHITE
