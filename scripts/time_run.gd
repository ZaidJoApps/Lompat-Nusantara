extends "res://scripts/level.gd"
## Time Attack: a finished level against the clock. Same level, same coins and treasures (paid like any second run); a
## treasure takes 3 seconds off, there is no game over: losing all hearts costs time on the way back to the last flag.
var time := 0.0
var going := false                       # the clock starts with the first step
var medal := 0
var record := false
func allowed() -> bool: return TimeAttack.open(world, number)
func refused() -> void: Game.show_times()
func id() -> String: return world + str(number)
func new_hud() -> CanvasLayer: return preload("res://scripts/time_hud.gd").new()
func _physics_process(delta: float) -> void:
	super(delta)
	if over: return
	if not going and (player.velocity.length() > 5.0 and clock > 0.3): going = true
	if going: time += delta
func take(it: Dictionary) -> void:
	super(it)
	if it.kind == "chest": time = maxf(0.0, time - TimeAttack.CHEST); fx.text(it.pos + Vector2(0, -90), Loc.t("t_minus"))
func add_coins(n: int) -> void: coins += n; Daily.note("coins", n); hud_dirty()       # no extra lives: nobody counts them here
func lost_life() -> void: lives = 9; super()
func win(with_gem := false) -> void:
	if over: return
	record = time < Save.data.times.get(id(), INF)
	medal = TimeAttack.medal(id(), time); var extra := Save.timed(id(), time)
	super(with_gem); earned += extra
