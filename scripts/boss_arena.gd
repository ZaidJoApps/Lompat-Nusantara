extends "res://scripts/level.gd"
## One boss fight without the way to him. Rush: 3 hearts for all bosses, each round is faster, +1 heart after each boss.
## Duel: one boss, three stars (beaten, no heart lost, fast). No lives, no flags, no continue.
var kind := "durian"
var rush := false
var number_of_round := 1
var hearts := 3
var time := 0.0
var beaten := 0                         # rush: bosses so far
var stars := 0                          # duel: 1 beaten, 2 unhurt, 4 fast

func _ready() -> void:
	if not Arena.open(kind):
		set_physics_process(false); set_process(false); over = true
		if is_instance_valid(Game.host): Game.show_challenges.call_deferred()
		return
	world = Arena.BOSSES[kind].world; number = Arena.BOSSES[kind].level; lives = 1
	super()
	cam.limit_left = int(boss.left) - 100; cam.limit_right = mini(int(boss.right) + 100, int(width))      # the arena fills the screen
	player.hearts = hearts; player.facing = 1.0; hud_dirty()
func data() -> Dictionary:
	var q: Dictionary = super().duplicate()
	for k in ["enemies", "coins", "chests", "powers", "checks", "signs", "drops", "crates"]: q[k] = []
	q.start = [q.arena[0] + 1.5, q.arena[2]]; return q
func new_hud() -> CanvasLayer: return preload("res://scripts/arena_hud.gd").new()
func boss_hits(n: int) -> int: return 3 if rush else n
func build_boss() -> void:
	super(); boss.position.x = boss.left + 980.0                          # in sight from the start
	if rush: boss.tempo = Arena.tempo(number_of_round)
func drop_heart() -> void: if not rush: super()

func _physics_process(delta: float) -> void:
	super(delta)
	if over: return
	player.position.x = clampf(player.position.x, boss.left + 30, boss.right - 30)
	if boss.state == "sleep" and clock > 1.2: start_boss()
	elif boss.state not in ["sleep", "beaten"] and player.alive(): time += delta

func boss_beaten() -> void:
	Sfx.song(""); Sfx.play("win"); player.safe = 99.0
	for q in shots: clear_shot(q)
	shots.clear()
	for e in enemies: if is_instance_valid(e) and e.one_way: e.queue_free()
	for i in 4: fx.burst(boss.position + Vector2(randf_range(-80, 80), randf_range(-190, -40)), Color("ffe27a"), 14)
	Daily.note("boss")
	if rush:
		beaten = number_of_round; earned += Save.rush_round(beaten); hearts = mini(3, player.hearts + 1)
		fx.text(player.position + Vector2(0, -130), Loc.t("c_heart")); player.hearts = hearts
	else:
		stars = 1 + (2 if hearts_lost == 0 else 0) + (4 if time <= Arena.BOSSES[kind].fast else 0); earned = Save.duel(kind, stars, time); player.set_mode("win"); player.velocity.y = -620
	hud_dirty()
	await get_tree().create_timer(1.6, false).timeout
	if over: return
	over = true
	if rush: Game.play_rush(number_of_round + 1, {"hearts": hearts, "time": time, "earned": earned})
	else: new_goals = Goals.check(); hud.show_result()

func lost_life() -> void:
	if player.mode != "play": return
	player.set_mode("ko"); Sfx.play("ko"); hud_dirty()
	await get_tree().create_timer(1.3, false).timeout
	if over: return
	over = true; Sfx.song(""); Sfx.play("win" if rush and beaten > 0 else "lose"); new_goals = Goals.check(); hud.show_result()
func again() -> void:
	if rush: Game.play_rush()
	else: Game.play_duel(kind)
