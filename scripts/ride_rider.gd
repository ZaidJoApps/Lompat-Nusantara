class_name RideRider
## How the sled moves. Pure numbers, no nodes, so a test can run it thousands of times.
const GRAVITY := 1950.0
const JUMP := 790.0
const SLOWEST := 340.0
const FASTEST := 980.0
const FLIP := 7.6                    # radians per second
var track: RideTrack
var pos := Vector2.ZERO              # where the sled touches the ground
var vel := Vector2.ZERO
var angle := 0.0                     # as drawn; 0 = flat
var turned := 0.0                    # how far the running flip got (0..TAU)
var flipping := false
var flips := 0                       # in this jump
var ground := true
var duck := false
var boost := 0.0
var coyote := 0.0
var buffer := 0.0
var held := 0.0
var air := 0.0
# what happened in the last step
var jumped := false
var landed := 0.0                    # speed into the ground
var smooth := false
var tumbled := false
var fell := false

func _init(t: RideTrack, x := 120.0) -> void:
	track = t; pos = Vector2(x, t.height(x)); vel = Vector2(260, 0); angle = atan(t.slope(x))

func step(delta: float, press: bool, hold: bool, low: bool) -> void:
	jumped = false; landed = 0.0; smooth = false; tumbled = false; fell = false
	duck = low; boost = maxf(0, boost - delta)
	buffer = 0.13 if press else maxf(0, buffer - delta); coyote = maxf(0, coyote - delta); held = held + delta if hold else 0.0
	if ground:
		coyote = 0.1; air = 0.0
		var s := track.slope(pos.x); var a := atan(s); var v := vel.length()
		v += (sin(a) * (1250.0 if duck and s > 0 else 950.0) + (430.0 + (330.0 if boost > 0.0 else 0.0) - v) * 0.95) * delta
		v = clampf(v, SLOWEST, FASTEST)
		vel = Vector2(cos(a), sin(a)) * v
		angle = lerp_angle(angle, a, minf(1.0, delta * 16.0))
	else:
		air += delta
		vel.y += GRAVITY * (1.75 if duck else 1.0) * delta
		if hold and held > 0.17 and not flipping and air > 0.1 and time_left() > 0.62: flipping = true
		if flipping:
			turned += FLIP * delta * (1.25 if not hold or time_left() < 0.3 else 1.0); angle -= FLIP * delta * (1.25 if not hold or time_left() < 0.3 else 1.0)
			if turned >= TAU: flips += 1; turned -= TAU; if not hold or time_left() < 0.75: angle += turned; turned = 0.0; flipping = false
		else: angle = lerp_angle(angle, clampf(atan2(vel.y, vel.x) * 0.6, -0.5, 0.6), minf(1.0, delta * 5.0))
	if buffer > 0.0 and coyote > 0.0:
		buffer = 0.0; coyote = 0.0; ground = false; jumped = true; vel.y = minf(vel.y * 0.55, 0.0) - JUMP; air = 0.0; held = 0.0 if not hold else delta
	pos += vel * delta
	var y := track.height(pos.x); var hole := track.in_gap(pos.x)
	if ground:
		if hole or y > pos.y + 5.0 + GRAVITY * delta * delta: ground = false      # the hill drops away faster than the sled falls
		else: pos.y = y
	elif not hole and pos.y >= y and pos.y < y + 75.0 and air > 0.02:
		var a := atan(track.slope(pos.x)); var into := vel.rotated(-a)
		if into.y >= 0.0:
			ground = true; landed = maxf(1.0, into.y); pos.y = y; smooth = into.y < 330.0
			if flipping:                                             # not all the way round
				tumbled = turned < 4.3 and turned > 1.1
				if not tumbled and turned >= 4.3: flips += 1
			turned = 0.0; flipping = false; angle = a
			vel = Vector2(cos(a), sin(a)) * clampf(into.x + (70.0 if smooth else 0.0), SLOWEST, FASTEST)
	if pos.y > y + 330.0: fell = true

func bounce(up: float) -> void: ground = false; coyote = 0.0; vel.y = -up; air = 0.0; pos.y -= 2.0
## Seconds until the sled touches the hill again.
func time_left() -> float:
	var p := pos; var v := vel; var t := 0.0
	while t < 2.5:
		v.y += GRAVITY * 0.04; p += v * 0.04; t += 0.04
		if v.y > 0 and p.y >= track.height(p.x): return t
	return t
